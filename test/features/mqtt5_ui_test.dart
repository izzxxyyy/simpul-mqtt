import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mqtt_client_app/app/app.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/messages/message_log.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_repository.dart';

import '../helpers/fakes.dart';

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

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: testOverrides(db: db, hub: hub, secrets: secrets),
      child: const MqttClientApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<int> seedV5(WidgetTester tester) async => (await tester.runAsync(() => ConnectionRepository(db, secrets)
      .create(sampleConnection().copyWith(mqttVersion: MqttVersion.v5))))!;

  void appTest(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(MessageLog.flushInterval * 2);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await tester.pumpAndSettle();
  }

  Future<void> connect(WidgetTester tester) async {
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);
  }

  appTest('choosing 5.0 shows the MQTT 5 fields and saves them', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('New connection'));
    await tester.pumpAndSettle();
    expect(find.text('MQTT 5 PROPERTIES'), findsNothing);

    await tester.enterText(find.byKey(const Key('fieldName')), 'Five');
    await tester.enterText(find.byKey(const Key('fieldHost')), 'broker.local');
    await tester.tap(find.text('5.0'));
    await tester.pumpAndSettle();
    expect(find.text('MQTT 5 PROPERTIES'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('fieldSessionExpiry')), ''); // never expires
    await tester.scrollUntilVisible(find.byKey(const Key('connPropAdd')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('connPropAdd')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connPropName0')), 'region');
    await tester.enterText(find.byKey(const Key('connPropValue0')), 'eu');
    await tester.tap(find.byKey(const Key('saveConnection')));
    await settle(tester);

    final saved = (await tester.runAsync(() => ConnectionRepository(db, secrets).getAll()))!.single;
    expect(saved.mqttVersion, MqttVersion.v5);
    expect(saved.mqtt5.sessionExpiryInterval, isNull);
    expect(saved.mqtt5.userProperties, const [UserProperty('region', 'eu')]);
  });

  appTest('subscription dialog offers MQTT 5 options only on v5 connections', (tester) async {
    final id = await seedV5(tester);
    await pumpApp(tester);
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New subscription'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fieldTopic')), 'v5/#');
    await tester.enterText(find.byKey(const Key('fieldSubscriptionId')), '42');
    await tester.tap(find.byKey(const Key('fieldNoLocal')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveSubscription')));
    await settle(tester);

    final sub = (await tester.runAsync(() => SubscriptionRepository(db).getFor(id)))!.single;
    expect(sub.options.subscriptionIdentifier, 42);
    expect(sub.options.noLocal, isTrue);
  });

  appTest('Meta sends MQTT 5 publish properties', (tester) async {
    await seedV5(tester);
    await pumpApp(tester);
    await connect(tester);

    await tester.tap(find.byKey(const Key('publishMeta')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('metaContentType')), 'application/json');
    await tester.enterText(find.byKey(const Key('metaResponseTopic')), 'reply/me');
    await tester.enterText(find.byKey(const Key('publishTopic')), 'cmd');
    await tester.enterText(find.byKey(const Key('publishPayload')), '{}');
    await tester.tap(find.byKey(const Key('publishSend')));
    await settle(tester);

    final props = hub.last.published.single.properties!;
    expect(props.contentType, 'application/json');
    expect(props.responseTopic, 'reply/me');
  });

  appTest('received properties open in the details dialog', (tester) async {
    await seedV5(tester);
    await pumpApp(tester);
    await connect(tester);
    hub.last.deliver('sensor', '1',
        properties: const MessageProperties(userProperties: [UserProperty('unit', 'celsius')], subscriptionIdentifiers: [7]));
    await settle(tester);

    await tester.tap(find.byTooltip('Message details'));
    await tester.pumpAndSettle();
    expect(find.text('celsius'), findsOneWidget);
    expect(find.text('User properties: unit'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });

  appTest('CONNACK response information shows in the header', (tester) async {
    hub.connack = const ConnackInfo(responseInformation: 'responses/abc');
    await seedV5(tester);
    await pumpApp(tester);
    await connect(tester);
    expect(find.byKey(const Key('responseInfoChip')), findsOneWidget);
    expect(find.text('responses/abc'), findsOneWidget);
  });

  appTest('3.1.1 connections hide MQTT 5 controls', (tester) async {
    await tester.runAsync(() => ConnectionRepository(db, secrets).create(sampleConnection()));
    await pumpApp(tester);
    await connect(tester);
    expect(find.byKey(const Key('publishMeta')), findsNothing);
    await tester.tap(find.byTooltip('New subscription'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fieldSubscriptionId')), findsNothing);
  });
}
