// Talks to a real MQTT 5 broker. Skipped unless MQTT_TEST_BROKER is set, e.g.
//   MQTT_TEST_BROKER=test.mosquitto.org flutter test test/integration/real_broker_v5_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt5_client_gateway.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';

void main() {
  final host = Platform.environment['MQTT_TEST_BROKER'];
  final skip = host == null ? 'Set MQTT_TEST_BROKER to run against a real broker' : false;
  final base = 'mqttclientapp-test-v5/${Random().nextInt(1 << 32).toRadixString(16)}';

  ConnectionConfig config(MqttProtocol protocol, int port) => ConnectionConfig(
        name: 'it5',
        host: host!,
        protocol: protocol,
        port: port,
        path: '/mqtt',
        clientId: ConnectionConfig.generateClientId(),
        mqttVersion: MqttVersion.v5,
      );

  Future<void> exercise(MqttProtocol protocol, int port) async {
    final gw = Mqtt5ClientGateway();
    await gw.connect(config(protocol, port));
    try {
      expect(gw.connack, isNotNull);

      final topic = '$base/${protocol.name}';
      await gw.subscribe(
        '$base/#',
        1,
        options: const SubscribeOptions(
          subscriptionIdentifier: 42,
          userProperties: [UserProperty('sub-prop', 'x')],
        ),
      );

      final got = gw.messages.firstWhere((m) => m.topic == topic).timeout(const Duration(seconds: 10));
      await gw.publish(
        topic,
        utf8.encode('{"hello":1}'),
        qos: 1,
        retain: false,
        properties: MessageProperties(
          payloadFormatIndicator: true,
          messageExpiryInterval: 60,
          contentType: 'application/json',
          responseTopic: '$base/reply',
          correlationData: Uint8List.fromList(utf8.encode('corr-123')),
          userProperties: const [UserProperty('k', 'v1'), UserProperty('k', 'v2')],
        ),
      );
      final m = await got;
      expect(utf8.decode(m.payload), '{"hello":1}');
      expect(m.qos, 1);
      final p = m.properties;
      expect(p, isNotNull);
      expect(p!.contentType, 'application/json');
      expect(p.responseTopic, '$base/reply');
      expect(utf8.decode(p.correlationData!), 'corr-123');
      expect(p.userProperties, const [UserProperty('k', 'v1'), UserProperty('k', 'v2')]);
      expect(p.payloadFormatIndicator, isTrue);
      expect(p.subscriptionIdentifiers, [42]);

      await gw.unsubscribe('$base/#');
    } finally {
      await gw.disconnect();
    }
  }

  test('TCP: connect, subscribe with id, publish with properties, receive', () => exercise(MqttProtocol.mqtt, 1883),
      skip: skip, timeout: const Timeout(Duration(seconds: 40)));

  test('WebSocket: connect, subscribe with id, publish with properties, receive',
      () => exercise(MqttProtocol.ws, 8080),
      skip: skip, timeout: const Timeout(Duration(seconds: 40)));

  test('noLocal: our own publish is not delivered back', () async {
    final gw = Mqtt5ClientGateway();
    await gw.connect(config(MqttProtocol.mqtt, 1883));
    try {
      final topic = '$base/nolocal';
      await gw.subscribe(topic, 1, options: const SubscribeOptions(noLocal: true));
      final received = <MqttInbound>[];
      final sub = gw.messages.listen(received.add);
      await gw.publish(topic, utf8.encode('mine'), qos: 1, retain: false);
      await Future<void>.delayed(const Duration(seconds: 2));
      await sub.cancel();
      expect(received, isEmpty);
      await gw.unsubscribe(topic);
    } finally {
      await gw.disconnect();
    }
  }, skip: skip, timeout: const Timeout(Duration(seconds: 40)));

  test('re-subscribing an active topic works', () async {
    final gw = Mqtt5ClientGateway();
    await gw.connect(config(MqttProtocol.mqtt, 1883));
    try {
      final topic = '$base/again';
      await gw.subscribe(topic, 0);
      await gw.subscribe(topic, 1, options: const SubscribeOptions(subscriptionIdentifier: 5));
      final got = gw.messages.firstWhere((m) => m.topic == topic).timeout(const Duration(seconds: 10));
      await gw.publish(topic, utf8.encode('x'), qos: 0, retain: false);
      expect((await got).properties?.subscriptionIdentifiers, [5]);
    } finally {
      await gw.disconnect();
    }
  }, skip: skip, timeout: const Timeout(Duration(seconds: 40)));

  test('a bad host is reported as host not found', () async {
    final gw = Mqtt5ClientGateway();
    await expectLater(
      gw.connect(const ConnectionConfig(name: 'x', host: 'no-such-host.invalid', clientId: 'x', mqttVersion: MqttVersion.v5)),
      throwsA(isA<MqttConnectException>().having((e) => e.kind, 'kind', ConnectionErrorKind.hostNotFound)),
    );
  }, skip: skip, timeout: const Timeout(Duration(seconds: 30)));
}
