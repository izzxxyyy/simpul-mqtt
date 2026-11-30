import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';
import 'package:mqtt_client_app/features/connections/connection_transfer.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_config.dart';

String file(List<Map<String, Object?>> conns, {Object? version = 1, Object? format = 'mqtt-client-app/connections'}) =>
    jsonEncode({'format': format, 'version': version, 'connections': conns});

Map<String, Object?> minimal([Map<String, Object?> extra = const {}]) =>
    {'name': 'a', 'host': 'h', 'protocol': 'mqtt', ...extra};

void expectRejected(String source, Matcher message) {
  expect(
    () => importConnections(source),
    throwsA(isA<ConnectionImportException>().having((e) => e.message, 'message', message)),
  );
}

void main() {
  const full = ConnectionConfig(
    id: 7,
    name: 'Prod',
    protocol: MqttProtocol.wss,
    host: 'broker.example.com',
    port: 9001,
    path: '/ws',
    clientId: 'cid-1',
    username: 'user',
    password: 'secret-pw',
    mqttVersion: MqttVersion.v5,
    cleanSession: false,
    keepAlive: 30,
    connectTimeout: 20,
    autoReconnect: false,
    reconnectInterval: 9,
    caCert: 'CA-PEM',
    clientCert: 'CERT-PEM',
    clientKey: 'KEY-PEM-SECRET',
    allowInvalidCert: true,
    willTopic: 'status/prod',
    willPayload: 'offline',
    willQos: 2,
    willRetain: true,
  );
  const subs = [
    SubscriptionConfig(
        id: 3,
        connectionId: 7,
        topic: 'a/#',
        qos: 1,
        color: 0xFF3B82F6,
        alias: 'All A',
        enabled: false,
        payloadFormat: PayloadFormat.json),
    SubscriptionConfig(connectionId: 7, topic: 'b', color: 0x0010B981),
  ];

  group('exportConnections', () {
    test('never includes secrets, even as keys', () {
      final out = exportConnections([const ConnectionBundle(full, subs)]);
      expect(out, isNot(contains('secret-pw')));
      expect(out, isNot(contains('KEY-PEM-SECRET')));
      expect(out, isNot(contains('password')));
      expect(out, isNot(contains('clientKey')));
      expect(out, contains('\n  "format": "mqtt-client-app/connections"'));
    });

    test('omits null keys and uppercases colours', () {
      final out = exportConnections([
        ConnectionBundle(
            const ConnectionConfig(name: 'n', host: 'h', clientId: 'c'),
            const [SubscriptionConfig(connectionId: 1, topic: 't', color: 0xFFabcdef)])
      ]);
      final c = (jsonDecode(out)['connections'] as List).single as Map;
      expect(c.containsKey('username'), isFalse);
      expect(c.containsKey('willTopic'), isFalse);
      final s = (c['subscriptions'] as List).single as Map;
      expect(s['color'], '#FFABCDEF');
      expect(s.containsKey('alias'), isFalse);
    });
  });

  group('round trip', () {
    test('preserves every non-secret field', () {
      final back = importConnections(exportConnections([const ConnectionBundle(full, subs)]));
      expect(back, hasLength(1));
      expect(back.single.connection,
          full.copyWith(id: () => null, password: () => null, clientKey: () => null));
      expect(back.single.connection.password, isNull);
      expect(back.single.connection.clientKey, isNull);
      expect(back.single.subscriptions, [
        subs[0].copyWith(id: () => null, connectionId: 0),
        subs[1].copyWith(id: () => null, connectionId: 0),
      ]);
    });

    test('empty list', () {
      expect(importConnections(exportConnections([])), isEmpty);
    });
  });

  group('import defaults', () {
    test('minimal connection', () {
      final b = importConnections(file([minimal()])).single;
      final c = b.connection;
      expect(c.id, isNull);
      expect(c.port, 1883);
      expect(c.path, '/mqtt');
      expect(c.clientId, startsWith('mqttclient_'));
      expect(c.mqttVersion, MqttVersion.v311);
      expect(c.cleanSession, isTrue);
      expect(c.keepAlive, 60);
      expect(c.connectTimeout, 10);
      expect(c.autoReconnect, isTrue);
      expect(c.reconnectInterval, 5);
      expect(c.allowInvalidCert, isFalse);
      expect(c.willTopic, isNull);
      expect(c.willQos, 0);
      expect(c.willRetain, isFalse);
      expect(b.subscriptions, isEmpty);
    });

    test('port defaults per protocol; empty clientId regenerated', () {
      final c = importConnections(file([minimal({'protocol': 'wss', 'clientId': ''})])).single.connection;
      expect(c.port, 8084);
      expect(c.clientId, startsWith('mqttclient_'));
    });

    test('subscription defaults, #RRGGBB, unknown keys, secrets ignored', () {
      final b = importConnections(file([
        minimal({
          'password': 'pw',
          'clientKey': 'k',
          'extra': 1,
          'subscriptions': [
            {'topic': 't', 'color': '#10b981', 'zzz': true}
          ],
        })
      ])).single;
      expect(b.connection.password, isNull);
      expect(b.connection.clientKey, isNull);
      final s = b.subscriptions.single;
      expect(s.id, isNull);
      expect(s.connectionId, 0);
      expect(s.color, 0xFF10B981);
      expect(s.qos, 0);
      expect(s.enabled, isTrue);
      expect(s.alias, isNull);
      expect(s.payloadFormat, PayloadFormat.auto);
    });
  });

  group('import rejections', () {
    test('not JSON / not an object / wrong format', () {
      expectRejected('nope{', contains('JSON'));
      expectRejected('[]', contains('object'));
      expectRejected(file([], format: 'other'), contains('format'));
      expectRejected('{"version":1,"connections":[]}', contains('format'));
    });

    test('newer version', () {
      expectRejected(file([], version: 2), contains('newer version'));
    });

    test('connections must be a list', () {
      expectRejected('{"format":"mqtt-client-app/connections","version":1,"connections":{}}',
          contains('connections'));
      expectRejected('{"format":"mqtt-client-app/connections","version":1}', contains('connections'));
    });

    test('required fields', () {
      expectRejected(file([{'host': 'h', 'protocol': 'mqtt'}]), allOf(contains('#1'), contains('"name"')));
      expectRejected(file([minimal({'host': ''})]), contains('"host"'));
      expectRejected(file([minimal({'name': 5})]), contains('"name"'));
      final noProto = {'name': 'a', 'host': 'h'};
      expectRejected(file([noProto]), contains('"protocol"'));
    });

    test('wrong types and values name connection and field', () {
      expectRejected(file([minimal({'port': '1883'})]), allOf(contains('("a")'), contains('"port"')));
      expectRejected(file([minimal({'protocol': 'http'})]), contains('"protocol"'));
      expectRejected(file([minimal({'mqttVersion': 'v9'})]), contains('"mqttVersion"'));
      expectRejected(file([minimal({'willQos': 3})]), contains('"willQos"'));
      expectRejected(file([minimal({'cleanSession': 'yes'})]), contains('"cleanSession"'));
      expectRejected(file([minimal({'keepAlive': 1.5})]), contains('"keepAlive"'));
      expectRejected(file([minimal(), minimal({'username': 3})]), allOf(contains('#2'), contains('"username"')));
    });

    test('subscription problems', () {
      Map<String, Object?> withSub(Map<String, Object?> s) => minimal({'subscriptions': [s]});
      expectRejected(file([withSub({'topic': 't', 'qos': 3})]), allOf(contains('subscription #1'), contains('"qos"')));
      expectRejected(file([withSub({'topic': 't', 'color': 'red'})]), contains('"color"'));
      expectRejected(file([withSub({'topic': 't', 'color': '#12345'})]), contains('"color"'));
      expectRejected(file([withSub({'topic': 't', 'color': 5})]), contains('"color"'));
      expectRejected(file([withSub({'topic': 't', 'payloadFormat': 'xml'})]), contains('"payloadFormat"'));
      expectRejected(file([withSub({'qos': 1})]), contains('"topic"'));
      expectRejected(file([minimal({'subscriptions': 'x'})]), contains('"subscriptions"'));
    });

    test('toString', () {
      expect(const ConnectionImportException('x').toString(), 'ConnectionImportException: x');
    });
  });
}
