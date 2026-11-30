import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';
import 'package:mqtt_client_app/features/connections/connection_labels.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/connections/connection_transfer.dart';
import 'package:mqtt_client_app/features/connections/connection_validator.dart';
import 'package:mqtt_client_app/features/messages/message_log.dart';
import 'package:mqtt_client_app/features/messages/message_repository.dart';
import 'package:mqtt_client_app/features/session/session_controller.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_config.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_repository.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_sync.dart';
import 'package:mqtt_client_app/l10n/app_localizations_en.dart';

import '../helpers/fakes.dart';

const _v5Options = Mqtt5ConnectOptions(
  sessionExpiryInterval: null, // never expires
  receiveMaximum: 20,
  maximumPacketSize: 1024,
  topicAliasMaximum: 10,
  requestResponseInformation: true,
  requestProblemInformation: false,
  userProperties: [UserProperty('app', 'test'), UserProperty('app', 'twice')],
  willPayloadFormatIndicator: true,
  willDelayInterval: 5,
  willMessageExpiry: 60,
  willContentType: 'text/plain',
  willResponseTopic: 'reply/here',
  willCorrelationData: 'corr-1',
  willUserProperties: [UserProperty('k', 'v')],
);

ConnectionConfig _v5Connection() => sampleConnection().copyWith(mqttVersion: MqttVersion.v5, mqtt5: _v5Options);

void main() {
  group('JSON of MQTT 5 types', () {
    test('connect options round-trip; null session expiry stays null', () {
      final back = Mqtt5ConnectOptions.decode(Mqtt5ConnectOptions.encode(_v5Options));
      expect(back, _v5Options);
      expect(back.sessionExpiryInterval, isNull);
      expect(Mqtt5ConnectOptions.decode(null).sessionExpiryInterval, 0);
    });

    test('default subscribe options store nothing', () {
      expect(SubscribeOptions.encode(const SubscribeOptions()), isNull);
      const o = SubscribeOptions(
          subscriptionIdentifier: 7, noLocal: true, retainHandling: 2, userProperties: [UserProperty('a', 'b')]);
      expect(SubscribeOptions.decode(SubscribeOptions.encode(o)), o);
    });

    test('message properties keep binary correlation data', () {
      final p = MessageProperties(
        contentType: 'application/json',
        correlationData: Uint8List.fromList([0, 255, 1]),
        userProperties: const [UserProperty('x', 'y')],
        subscriptionIdentifiers: const [3, 4],
      );
      final back = MessageProperties.decode(MessageProperties.encode(p))!;
      expect(back.contentType, 'application/json');
      expect(back.correlationData, [0, 255, 1]);
      expect(back.userProperties, const [UserProperty('x', 'y')]);
      expect(back.subscriptionIdentifiers, [3, 4]);
      expect(MessageProperties.encode(const MessageProperties()), isNull);
    });
  });

  test('MQTT 5 ranges are checked only on v5 connections', () {
    final bad = _v5Connection().copyWith(mqtt5: _v5Options.copyWith(receiveMaximum: () => 0, topicAliasMaximum: () => 70000));
    expect(validateConnection(bad).keys, containsAll([ConnectionField.receiveMaximum, ConnectionField.topicAliasMaximum]));
    expect(validateConnection(bad.copyWith(mqttVersion: MqttVersion.v311)), isEmpty);
    expect(validateConnection(_v5Connection()), isEmpty);
  });

  test('errors show the MQTT 5 reason code and string', () {
    final l10n = AppLocalizationsEn();
    expect(
      l10n.connectionErrorText(
          const MqttConnectException(ConnectionErrorKind.authFailed, null, 0x86, 'Bad user name or password')),
      '${l10n.errAuthFailed} (0x86: Bad user name or password)',
    );
    expect(l10n.connectionErrorText(const MqttConnectException(ConnectionErrorKind.timeout)), l10n.errTimeout);
  });

  test('connection export/import keeps MQTT 5 options', () {
    final conn = _v5Connection();
    final sub = sampleSubscription(0).copyWith(options: const SubscribeOptions(subscriptionIdentifier: 9, noLocal: true));
    final back = importConnections(exportConnections([ConnectionBundle(conn, [sub])])).single;
    expect(back.connection.mqttVersion, MqttVersion.v5);
    expect(back.connection.mqtt5, _v5Options);
    expect(back.subscriptions.single.options, sub.options);
  });

  group('with a database', () {
    late AppDatabase db;
    late FakeGatewayHub hub;
    late ProviderContainer container;

    setUp(() {
      db = memoryDb();
      hub = FakeGatewayHub();
      container = ProviderContainer(overrides: testOverrides(db: db, hub: hub));
      container.listen(subscriptionSyncProvider, (_, _) {});
      container.listen(messageLogProvider, (_, _) {});
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> until(bool Function() check, String what) async {
      final deadline = DateTime.now().add(const Duration(seconds: 2));
      while (!check()) {
        if (DateTime.now().isAfter(deadline)) fail('Timed out waiting for $what');
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    test('MQTT 5 options are stored with the connection and subscription', () async {
      final id = await container.read(connectionRepositoryProvider).create(_v5Connection());
      final c = (await container.read(connectionRepositoryProvider).get(id))!;
      expect(c.mqttVersion, MqttVersion.v5);
      expect(c.mqtt5, _v5Options);

      const opts = SubscribeOptions(subscriptionIdentifier: 3, retainAsPublished: true);
      await container.read(subscriptionRepositoryProvider).create(sampleSubscription(id).copyWith(options: opts));
      expect((await container.read(subscriptionRepositoryProvider).getFor(id)).single.options, opts);
    });

    test('a v5 connection gets a v5 gateway, CONNACK info and broker drop reasons', () async {
      hub.connack = const ConnackInfo(responseInformation: 'resp/abc');
      final id = await container.read(connectionRepositoryProvider).create(
          _v5Connection().copyWith(autoReconnect: false));
      await container.read(sessionControllerProvider.notifier).connect(id);
      expect(hub.last.version, MqttVersion.v5);
      expect(container.read(sessionControllerProvider).connack?.responseInformation, 'resp/abc');

      hub.last.dropConnection(const MqttConnectException(ConnectionErrorKind.lostConnection, null, 0x8E, 'Session taken over'));
      await until(() => container.read(sessionControllerProvider).status == ConnectionStatus.error, 'error');
      expect(container.read(sessionControllerProvider).error!.reasonCode, 0x8E);
    });

    test('subscribe options are sent, and changing them subscribes again', () async {
      final id = await container.read(connectionRepositoryProvider).create(_v5Connection());
      final subs = container.read(subscriptionRepositoryProvider);
      final sid = await subs.create(sampleSubscription(id, topic: 'a/#')
          .copyWith(options: const SubscribeOptions(noLocal: true)));
      await container.read(sessionControllerProvider.notifier).connect(id);
      await until(() => container.read(subscriptionSyncProvider)[sid] == SubscriptionStatus.subscribed, 'subscribed');
      final gw = hub.last;
      expect(gw.subscribeOptions.single.noLocal, isTrue);

      final current = (await subs.getFor(id)).single;
      await subs.update(current.copyWith(options: const SubscribeOptions(noLocal: true, retainHandling: 2)));
      await until(() => gw.subscribeOptions.length == 2, 'resubscribed');
      expect(gw.unsubscribeCalls, ['a/#']);
      expect(gw.subscribeOptions.last.retainHandling, 2);
    });

    test('message properties are stored for received and sent messages', () async {
      final id = await container.read(connectionRepositoryProvider).create(_v5Connection());
      await container.read(sessionControllerProvider.notifier).connect(id);
      hub.last.deliver('in', 'x', properties: const MessageProperties(contentType: 'text/plain'));
      await container.read(messageLogProvider.notifier).publish(
            connectionId: id,
            topic: 'out',
            payload: 'y',
            format: PayloadFormat.text,
            qos: 0,
            retain: false,
            properties: const MessageProperties(responseTopic: 'reply'),
          );
      expect(hub.last.published.single.properties!.responseTopic, 'reply');
      await Future<void>.delayed(Duration.zero);
      await container.read(messageLogProvider.notifier).flush();
      final stored = await container.read(messageRepositoryProvider).watch(MessageQuery(id)).first;
      expect(stored.map((m) => (m.topic, m.properties?.contentType, m.properties?.responseTopic)), [
        ('in', 'text/plain', null),
        ('out', null, 'reply'),
      ]);
      expect(utf8.decode(stored.first.payload), 'x');
    });
  });
}
