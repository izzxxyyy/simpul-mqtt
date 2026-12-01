import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mqtt_client_app/app/app.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/messages/message_log.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_repository.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeGatewayHub hub;
  late InMemorySecretStore secrets;

  setUp(() {
    db = memoryDb();
    hub = FakeGatewayHub();
    secrets = InMemorySecretStore();
  });
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(1400, 900)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: testOverrides(db: db, hub: hub, secrets: secrets),
      child: const MqttClientApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<int> seed(WidgetTester tester, {List<String> topics = const []}) async {
    return (await tester.runAsync(() async {
      final id = await ConnectionRepository(db, secrets).create(sampleConnection());
      for (final t in topics) {
        await SubscriptionRepository(db).create(sampleSubscription(id, topic: t));
      }
      return id;
    }))!;
  }

  void appTest(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  }

  /// Lets the fake broker, the batched writer and Drift catch up.
  Future<void> settle(WidgetTester tester) async {
    // The flush timer lives in the test's fake clock: advance it, then give
    // Drift real time to write and re-query.
    await tester.pump(MessageLog.flushInterval * 2);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> connect(WidgetTester tester) async {
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);
  }

  appTest('received messages appear; the JSON button pretty-prints', (tester) async {
    await seed(tester, topics: ['home/#']);
    await pumpApp(tester);
    await connect(tester);

    hub.last.deliver('home/kitchen', '{"t":21}', retain: true);
    await settle(tester);

    expect(find.text('home/kitchen'), findsOneWidget);
    expect(find.text('{"t":21}'), findsOneWidget); // as received
    await tester.tap(find.byKey(const Key('prettyToggle')));
    await tester.pumpAndSettle();
    expect(find.text('{\n  "t": 21\n}'), findsOneWidget);
    await tester.tap(find.byKey(const Key('prettyToggle')));
    await tester.pumpAndSettle();
    expect(find.text('{"t":21}'), findsOneWidget);
    expect(find.textContaining('Retained'), findsOneWidget);
    expect(find.text('1 message'), findsOneWidget);
  });

  appTest('selecting a subscription filters the list and fills the publish topic', (tester) async {
    await seed(tester, topics: ['a/+', 'b/exact']);
    await pumpApp(tester);
    await connect(tester);
    hub.last.deliver('a/1', 'one');
    hub.last.deliver('b/exact', 'two');
    await settle(tester);
    expect(find.text('2 messages'), findsOneWidget);

    await tester.tap(find.text('b/exact').first);
    await settle(tester);
    expect(find.text('1 message'), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
    expect(find.text('one'), findsNothing);
    final topicField = tester.widget<TextField>(find.byKey(const Key('publishTopic')));
    expect(topicField.controller!.text, 'b/exact');

    await tester.tap(find.text('All messages'));
    await settle(tester);
    expect(find.text('2 messages'), findsOneWidget);
  });

  appTest('publish from the bar sends and shows the outgoing message', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await connect(tester);

    await tester.enterText(find.byKey(const Key('publishTopic')), 'cmd/light');
    await tester.enterText(find.byKey(const Key('publishPayload')), '{"on": true}');
    await tester.tap(find.byKey(const Key('publishSend')));
    await settle(tester);

    expect(hub.last.published.single.topic, 'cmd/light');
    expect(find.text('1 message'), findsOneWidget);
    // Shown in the card (and still in the payload field).
    expect(find.text('{"on": true}'), findsNWidgets(2));
    expect(find.byKey(const Key('prettyToggle')), findsOneWidget);
  });

  appTest('publish warns about invalid JSON and refuses wildcards', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await connect(tester);

    await tester.enterText(find.byKey(const Key('publishPayload')), '{oops');
    await tester.pump();
    expect(find.text('Not valid JSON. It will be sent as typed.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('publishTopic')), 'a/#');
    await tester.tap(find.byKey(const Key('publishSend')));
    await settle(tester);
    expect(find.text("Topics you publish to can't contain + or #"), findsOneWidget);
    expect(hub.last.published, isEmpty);
  });

  appTest('send is disabled while offline', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    final send = tester.widget<FilledButton>(find.byKey(const Key('publishSend')));
    expect(send.onPressed, isNull);
  });

  appTest('clear asks, then empties the list', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await connect(tester);
    hub.last.deliver('x', '1');
    await settle(tester);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Clear messages?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await settle(tester);
    expect(find.text('No messages yet.'), findsOneWidget);
  });

  appTest('on a phone, tapping a subscription opens its messages', (tester) async {
    await seed(tester, topics: ['p/#']);
    await pumpApp(tester, size: const Size(390, 844));
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('p/#'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('messageSearch')), findsOneWidget);
    expect(find.byKey(const Key('publishPayload')), findsOneWidget);
  });

  appTest('the payload { } button formats JSON and folds it back', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('publishPayload')), 'hello');
    await tester.pump();
    expect(find.byKey(const Key('payloadPretty')), findsNothing); // not JSON

    await tester.enterText(find.byKey(const Key('publishPayload')), '{"state":"OFF","n":[1]}');
    await tester.pump();
    await tester.tap(find.byKey(const Key('payloadPretty')));
    await tester.pump();
    String payload() => tester.widget<TextField>(find.byKey(const Key('publishPayload'))).controller!.text;
    expect(payload(), '{\n  "state": "OFF",\n  "n": [\n    1\n  ]\n}');
    await tester.tap(find.byKey(const Key('payloadPretty')));
    await tester.pump();
    expect(payload(), '{"state":"OFF","n":[1]}');
  });
}
