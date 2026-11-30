// Talks to a real broker. Skipped unless MQTT_TEST_BROKER is set, e.g.
//   MQTT_TEST_BROKER=test.mosquitto.org flutter test test/integration
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_client_gateway.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';

void main() {
  final host = Platform.environment['MQTT_TEST_BROKER'];
  final skip = host == null ? 'Set MQTT_TEST_BROKER to run against a real broker' : false;
  final base = 'mqttclientapp-test/${Random().nextInt(1 << 32).toRadixString(16)}';

  Future<void> roundTrip(MqttProtocol protocol, int port, {String path = '/mqtt'}) async {
    final gw = MqttClientGateway();
    await gw.connect(ConnectionConfig(
      name: 'it',
      host: host!,
      protocol: protocol,
      port: port,
      path: path,
      clientId: ConnectionConfig.generateClientId(),
    ));
    try {
      final topic = '$base/${protocol.name}';
      await gw.subscribe('$base/#', 1);
      final got = gw.messages.firstWhere((m) => m.topic == topic).timeout(const Duration(seconds: 10));
      await gw.publish(topic, utf8.encode('{"hello":1}'), qos: 1, retain: false);
      final m = await got;
      expect(utf8.decode(m.payload), '{"hello":1}');
      expect(m.qos, 1);
      await gw.unsubscribe('$base/#');
    } finally {
      await gw.disconnect();
    }
  }

  test('TCP: connect, subscribe, publish, receive', () => roundTrip(MqttProtocol.mqtt, 1883),
      skip: skip, timeout: const Timeout(Duration(seconds: 30)));

  test('WebSocket: connect, subscribe, publish, receive', () => roundTrip(MqttProtocol.ws, 8080),
      skip: skip, timeout: const Timeout(Duration(seconds: 30)));

  test('a bad host is reported as host not found', () async {
    final gw = MqttClientGateway();
    await expectLater(
      gw.connect(const ConnectionConfig(name: 'x', host: 'no-such-host.invalid', clientId: 'x')),
      throwsA(isA<MqttConnectException>().having((e) => e.kind, 'kind', ConnectionErrorKind.hostNotFound)),
    );
  }, skip: skip, timeout: const Timeout(Duration(seconds: 30)));
}
