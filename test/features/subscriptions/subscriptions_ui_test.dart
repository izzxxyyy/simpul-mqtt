import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mqtt_client_app/app/app.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_repository.dart';
import 'package:mqtt_client_app/core/widgets/panel_parts.dart';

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

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(1280, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: testOverrides(db: db, hub: hub, secrets: secrets),
      child: const MqttClientApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<int> seedConnection(WidgetTester tester, [String name = 'Local']) async =>
      (await tester.runAsync(() => ConnectionRepository(db, secrets).create(sampleConnection(name: name))))!;

  Future<void> seedSub(WidgetTester tester, int conn, String topic, {String? alias}) =>
      tester.runAsync(() => SubscriptionRepository(db).create(sampleSubscription(conn, topic: topic, alias: alias)));

  Future<List<String>> savedTopics(WidgetTester tester, int conn) async =>
      (await tester.runAsync(() => SubscriptionRepository(db).getFor(conn)))!.map((s) => s.topic).toList();

  void appTest(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pumpAndSettle();
  }

  Future<void> selectConnection(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  appTest('add a subscription through the dialog', (tester) async {
    final conn = await seedConnection(tester);
    await pumpApp(tester);
    await selectConnection(tester, 'Local');
    expect(find.text('No subscriptions yet. Add a topic to start receiving messages.'), findsOneWidget);

    await tester.tap(find.byTooltip('New subscription'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fieldTopic')), 'home/+/temp');
    await tester.tap(find.text('1 · At least once'));
    await tester.enterText(find.byKey(const Key('fieldAlias')), 'Temperatures');
    await tester.tap(find.byKey(const Key('saveSubscription')));
    await settle(tester);

    expect(find.text('Temperatures'), findsOneWidget);
    expect(find.text('home/+/temp'), findsOneWidget);
    expect(find.text('QoS 1'), findsOneWidget);
    expect(await savedTopics(tester, conn), ['home/+/temp']);
  });

  appTest('invalid and duplicate topics are refused', (tester) async {
    final conn = await seedConnection(tester);
    await seedSub(tester, conn, 'taken');
    await pumpApp(tester);
    await selectConnection(tester, 'Local');

    await tester.tap(find.byTooltip('New subscription'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fieldTopic')), 'a/#/b');
    await tester.tap(find.byKey(const Key('saveSubscription')));
    await settle(tester);
    expect(find.text('“+” and “#” must fill a whole level, and “#” must be last'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('fieldTopic')), 'taken');
    await tester.tap(find.byKey(const Key('saveSubscription')));
    await settle(tester);
    expect(find.text('This connection already subscribes to this topic'), findsOneWidget);
    expect(await savedTopics(tester, conn), ['taken']);
  });

  appTest('online: a refused subscription shows an error, switching off unsubscribes', (tester) async {
    final conn = await seedConnection(tester);
    await seedSub(tester, conn, 'ok/topic');
    await seedSub(tester, conn, 'forbidden');
    hub.rejectTopics.add('forbidden');
    await pumpApp(tester);
    await selectConnection(tester, 'Local');
    expect(find.text('Changes are sent to the broker when you connect.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);
    expect(find.byTooltip('Rejected by the broker'), findsOneWidget);
    expect(hub.last.subscribed, {'ok/topic'});

    final okCard = find.ancestor(of: find.text('ok/topic'), matching: find.byType(SelectableCard));
    await tester.tap(find.descendant(of: okCard, matching: find.byTooltip('More actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pause'));
    await settle(tester);
    expect(hub.last.unsubscribeCalls, ['ok/topic']);
  });

  appTest('delete asks first', (tester) async {
    final conn = await seedConnection(tester);
    await seedSub(tester, conn, 'bye');
    await pumpApp(tester);
    await selectConnection(tester, 'Local');

    await tester.tap(find.byTooltip('More actions').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete subscription?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
    expect(await savedTopics(tester, conn), isEmpty);
  });

  appTest('on a phone the connection page shows its subscriptions as chips', (tester) async {
    final conn = await seedConnection(tester, 'Pocket');
    await seedSub(tester, conn, 'phone/topic');
    await pumpApp(tester, size: const Size(390, 844));
    await tester.tap(find.text('Pocket'));
    await tester.pumpAndSettle();
    expect(find.text('phone/topic'), findsOneWidget);
    expect(find.text('All · 0'), findsOneWidget);

    // Long-press opens the subscription's menu.
    await tester.longPress(find.text('phone/topic'));
    await tester.pumpAndSettle();
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });
}
