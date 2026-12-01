import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mqtt_client_app/app/app.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/messages/message_log.dart';
import 'package:mqtt_client_app/features/messages/messages_panel.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_repository.dart';

import '../helpers/fakes.dart';

/// Last Will, search, direction filter, export, payload history and
/// connection import/export (M5a).
void main() {
  late AppDatabase db;
  late FakeGatewayHub hub;
  late InMemorySecretStore secrets;
  late FakeFileAccess files;

  setUp(() {
    db = memoryDb();
    hub = FakeGatewayHub();
    secrets = InMemorySecretStore();
    files = FakeFileAccess();
  });
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: testOverrides(db: db, hub: hub, secrets: secrets, files: files),
      child: const MqttClientApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<int> seed(WidgetTester tester, {List<String> topics = const [], String password = 'pw'}) async =>
      (await tester.runAsync(() async {
        final id = await ConnectionRepository(db, secrets).create(sampleConnection(password: password));
        for (final t in topics) {
          await SubscriptionRepository(db).create(sampleSubscription(id, topic: t));
        }
        return id;
      }))!;

  void appTest(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  }

  /// A few rounds: actions here chain several database calls.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(MessageLog.flushInterval * 2);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await tester.pumpAndSettle();
  }

  Future<void> connectWithTraffic(WidgetTester tester) async {
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);
    hub.last.deliver('sensors/kitchen', '{"temp":21}');
    hub.last.deliver('sensors/garage', 'door open');
    await tester.enterText(find.byKey(const Key('publishTopic')), 'cmd/fan');
    await tester.enterText(find.byKey(const Key('publishPayload')), '"on"');
    await tester.tap(find.byKey(const Key('publishSend')));
    await settle(tester);
    expect(find.text('3 messages'), findsOneWidget);
  }

  appTest('search matches topic or payload, case-insensitively', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await connectWithTraffic(tester);

    await tester.enterText(find.byKey(const Key('messageSearch')), 'DOOR');
    await tester.pumpAndSettle();
    expect(find.text('1 message'), findsOneWidget);
    expect(find.text('sensors/garage'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('messageSearch')), 'nothing-like-this');
    await tester.pumpAndSettle();
    expect(find.text('No messages match.'), findsOneWidget);
  });

  appTest('direction filter shows received or sent only', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await connectWithTraffic(tester);

    await tester.tap(find.byKey(const ValueKey(MessageDirection.outgoing)));
    await tester.pumpAndSettle();
    expect(find.text('1 message'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey(MessageDirection.incoming)));
    await tester.pumpAndSettle();
    expect(find.text('2 messages'), findsOneWidget);
  });

  appTest('export saves what the view shows', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await connectWithTraffic(tester);

    await tester.tap(find.byKey(const ValueKey(MessageDirection.incoming)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Export messages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export as CSV'));
    await settle(tester);

    final saved = files.saved.single;
    expect(saved.fileName, endsWith('.csv'));
    final csv = utf8.decode(saved.bytes);
    expect(csv, contains('sensors/garage'));
    expect(csv, isNot(contains('cmd/fan')));
    expect(find.textContaining('Saved to /tmp/'), findsOneWidget);
  });

  appTest('a sent payload can be picked again', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await connectWithTraffic(tester);

    await tester.enterText(find.byKey(const Key('publishTopic')), '');
    await tester.enterText(find.byKey(const Key('publishPayload')), '');
    await tester.tap(find.byKey(const Key('publishHistory')));
    await settle(tester);
    await tester.tap(find.text('cmd/fan').last);
    await tester.pumpAndSettle();

    final topic = tester.widget<TextField>(find.byKey(const Key('publishTopic')));
    final payload = tester.widget<TextField>(find.byKey(const Key('publishPayload')));
    expect(topic.controller!.text, 'cmd/fan');
    expect(payload.controller!.text, '"on"');
  });

  appTest('connections export without secrets and import back under a free name', (tester) async {
    await seed(tester, topics: ['a/#', 'b/+'], password: 'top-secret');
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Import and export'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export connections…'));
    await settle(tester);
    final exported = utf8.decode(files.saved.single.bytes);
    expect(exported, contains('"Local"'));
    expect(exported, isNot(contains('top-secret')));
    expect(find.textContaining('Passwords and client keys are not included'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let that snack bar go
    await tester.pumpAndSettle();

    files.toOpen.add(files.saved.single.bytes);
    await tester.tap(find.byTooltip('Import and export'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import connections…'));
    await settle(tester);

    expect(find.text('Imported 1 connection'), findsOneWidget);
    expect(find.text('Local (copy)'), findsOneWidget);
    final all = (await tester.runAsync(() => ConnectionRepository(db, secrets).getAll()))!;
    final copy = all.firstWhere((c) => c.name == 'Local (copy)');
    final subs = (await tester.runAsync(() => SubscriptionRepository(db).getFor(copy.id!)))!;
    expect(subs.map((s) => s.topic), ['a/#', 'b/+']);
    expect((await tester.runAsync(() => ConnectionRepository(db, secrets).get(copy.id!)))!.password, isNull);
  });

  appTest('a broken import file shows why', (tester) async {
    await pumpApp(tester);
    files.toOpen.add(utf8.encode('{"format":"something-else"}'));
    await tester.tap(find.byTooltip('Import and export'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import connections…'));
    await settle(tester);
    expect(find.textContaining('Could not import:'), findsOneWidget);
  });

  appTest('Last Will is saved from the form', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('New connection'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fieldName')), 'With will');
    await tester.enterText(find.byKey(const Key('fieldHost')), 'broker.local');
    await tester.ensureVisible(find.byKey(const Key('willBox')));
    await tester.tap(find.textContaining('LAST WILL'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('fieldWillTopic')));
    await tester.enterText(find.byKey(const Key('fieldWillTopic')), 'status/me');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fieldWillPayload')), 'offline');
    await tester.tap(find.byKey(const Key('saveConnection')));
    await settle(tester);

    final saved = (await tester.runAsync(() => ConnectionRepository(db, secrets).getAll()))!.single;
    expect(saved.willTopic, 'status/me');
    expect(saved.willPayload, 'offline');
  });
}
