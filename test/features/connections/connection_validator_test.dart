import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';
import 'package:mqtt_client_app/features/connections/connection_validator.dart';

void main() {
  const valid = ConnectionConfig(name: 'Local', host: 'localhost', clientId: 'c1');

  test('a complete config is valid', () {
    expect(validateConnection(valid), isEmpty);
  });

  test('name is required and unique (case-insensitive)', () {
    expect(validateConnection(valid.copyWith(name: '  ')),
        {ConnectionField.name: FieldError.required});
    expect(validateConnection(valid, existingNames: ['LOCAL']),
        {ConnectionField.name: FieldError.duplicate});
  });

  test('host must be a bare hostname or IP', () {
    for (final ok in ['localhost', 'broker.emqx.io', '192.168.1.10', 'my-host_1', '::1', '[fe80::1]']) {
      expect(isValidHost(ok), isTrue, reason: ok);
    }
    for (final bad in ['mqtt://host', 'host/path', 'host name', 'host:1883', '-host', 'host.']) {
      expect(isValidHost(bad), isFalse, reason: bad);
    }
    expect(validateConnection(valid.copyWith(host: '')),
        {ConnectionField.host: FieldError.required});
  });

  test('numeric ranges', () {
    expect(validateConnection(valid.copyWith(port: 0)).keys, [ConnectionField.port]);
    expect(validateConnection(valid.copyWith(port: 65536)).keys, [ConnectionField.port]);
    expect(validateConnection(valid.copyWith(keepAlive: -1)).keys, [ConnectionField.keepAlive]);
    expect(validateConnection(valid.copyWith(connectTimeout: 0)).keys,
        [ConnectionField.connectTimeout]);
    expect(validateConnection(valid.copyWith(reconnectInterval: 0)).keys,
        [ConnectionField.reconnectInterval]);
  });

  test('WebSocket path must start with / (ignored for TCP)', () {
    expect(validateConnection(valid.copyWith(protocol: MqttProtocol.ws, path: 'mqtt')).keys,
        [ConnectionField.path]);
    expect(validateConnection(valid.copyWith(path: 'mqtt')), isEmpty);
  });

  test('client ID is required; long IDs only warn', () {
    expect(validateConnection(valid.copyWith(clientId: '')).keys, [ConnectionField.clientId]);
    expect(isLongClientId('a' * 24), isTrue);
    expect(validateConnection(valid.copyWith(clientId: 'a' * 40)), isEmpty);
  });

  test('Last Will topic: optional, but no wildcards', () {
    expect(validateConnection(valid.copyWith(willTopic: () => '')), isEmpty);
    expect(validateConnection(valid.copyWith(willTopic: () => 'status/c1')), isEmpty);
    expect(validateConnection(valid.copyWith(willTopic: () => 'status/+')),
        {ConnectionField.willTopic: FieldError.invalidWillTopic});
  });

  test('url shows the path only for WebSocket', () {
    expect(valid.url, 'mqtt://localhost:1883');
    expect(valid.copyWith(protocol: MqttProtocol.wss, port: 8084).url,
        'wss://localhost:8084/mqtt');
  });

  test('generated client IDs are short enough and differ', () {
    final a = ConnectionConfig.generateClientId();
    final b = ConnectionConfig.generateClientId();
    expect(a.length, lessThanOrEqualTo(23));
    expect(a, isNot(b));
  });
}
