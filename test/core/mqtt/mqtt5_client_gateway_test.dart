import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt5_client/mqtt5_client.dart' as v5;
import 'package:mqtt_client_app/core/mqtt/mqtt5_client_gateway.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';
import 'package:typed_data/typed_data.dart' show Uint8Buffer;

void main() {
  const base = ConnectionConfig(
    name: 'n',
    host: 'broker.local',
    clientId: 'cid',
    keepAlive: 30,
    connectTimeout: 7,
    mqttVersion: MqttVersion.v5,
  );

  group('buildClient', () {
    test('plain TCP', () {
      final c = Mqtt5ClientGateway.buildClient(base);
      expect(c.server, 'broker.local');
      expect(c.port, 1883);
      expect(c.secure, isFalse);
      expect(c.useWebSocket, isFalse);
      expect(c.keepAlivePeriod, 30);
      expect(c.socketTimeout, 7000);
      expect(c.autoReconnect, isFalse);
      expect(c.connectionMessage!.variableHeader!.keepAlive, 30);
      expect(c.connectionMessage!.payload.clientIdentifier, 'cid');
    });

    test('mqtts uses TLS', () {
      final c = Mqtt5ClientGateway.buildClient(base.copyWith(protocol: MqttProtocol.mqtts, port: 8883));
      expect(c.secure, isTrue);
      expect(c.useWebSocket, isFalse);
    });

    test('ws builds a URL with the path and offers only the "mqtt" subprotocol', () {
      final c = Mqtt5ClientGateway.buildClient(base.copyWith(protocol: MqttProtocol.ws, port: 8083, path: '/mqtt'));
      expect(c.server, 'ws://broker.local/mqtt');
      expect(c.useWebSocket, isTrue);
      expect(c.secure, isFalse);
      // ignore: invalid_use_of_protected_member
      expect(c.websocketProtocolString, ['mqtt']);
    });

    test('wss with self-signed allowed switches to the TLS-aware WebSocket', () {
      final plain = Mqtt5ClientGateway.buildClient(base.copyWith(protocol: MqttProtocol.wss));
      expect(plain.server, 'wss://broker.local/mqtt');
      expect(plain.useAlternateWebSocketImplementation, isFalse);

      final relaxed =
          Mqtt5ClientGateway.buildClient(base.copyWith(protocol: MqttProtocol.wss, allowInvalidCert: true));
      expect(relaxed.useAlternateWebSocketImplementation, isTrue);
      expect(relaxed.onBadCertificate, isNotNull);
    });

    test('a broken certificate file is reported before connecting', () {
      expect(
        () => Mqtt5ClientGateway.buildClient(base.copyWith(
          protocol: MqttProtocol.mqtts,
          caCert: () => '-----BEGIN CERTIFICATE-----\nnot base64\n-----END CERTIFICATE-----',
        )),
        throwsA(isA<MqttConnectException>().having((e) => e.kind, 'kind', ConnectionErrorKind.invalidCertificateFile)),
      );
    });
  });

  group('CONNECT message', () {
    test('Clean Start follows cleanSession', () {
      expect(Mqtt5ClientGateway.buildConnectMessage(base).variableHeader!.connectFlags.cleanStart, isTrue);
      expect(Mqtt5ClientGateway.buildConnectMessage(base.copyWith(cleanSession: false)).variableHeader!.connectFlags.cleanStart,
          isFalse);
    });

    test('session expiry: null = never, 0 = omitted, n = n', () {
      int expiry(Mqtt5ConnectOptions o) =>
          Mqtt5ClientGateway.buildConnectMessage(base.copyWith(mqtt5: o)).variableHeader!.sessionExpiryInterval;
      expect(expiry(const Mqtt5ConnectOptions(sessionExpiryInterval: null)), 0xFFFFFFFF);
      expect(expiry(const Mqtt5ConnectOptions(sessionExpiryInterval: 0)), 0);
      expect(expiry(const Mqtt5ConnectOptions(sessionExpiryInterval: 3600)), 3600);
    });

    test('carries the v5 properties', () {
      final m = Mqtt5ClientGateway.buildConnectMessage(base.copyWith(
        mqtt5: const Mqtt5ConnectOptions(
          receiveMaximum: 20,
          maximumPacketSize: 4096,
          topicAliasMaximum: 5,
          requestResponseInformation: true,
          requestProblemInformation: false,
          userProperties: [UserProperty('a', '1'), UserProperty('a', '2')],
        ),
      ));
      final h = m.variableHeader!;
      expect(h.receiveMaximum, 20);
      expect(h.maximumPacketSize, 4096);
      expect(h.topicAliasMaximum, 5);
      expect(h.requestResponseInformation, isTrue);
      expect(h.requestProblemInformation, isFalse);
      expect(h.userProperty.map((p) => '${p.pairName}=${p.pairValue}'), ['a=1', 'a=2']);
    });

    test('defaults add no optional properties', () {
      final h = Mqtt5ClientGateway.buildConnectMessage(base).variableHeader!;
      expect(h.receiveMaximum, 0);
      expect(h.maximumPacketSize, 0);
      expect(h.requestResponseInformation, isFalse);
      expect(h.requestProblemInformation, isTrue);
      expect(h.userProperty, isEmpty);
    });

    test('no Last Will without a topic', () {
      expect(Mqtt5ClientGateway.buildConnectMessage(base).variableHeader!.connectFlags.willFlag, isFalse);
    });

    test('Last Will with its properties', () {
      final m = Mqtt5ClientGateway.buildConnectMessage(base.copyWith(
        willTopic: () => 'status/cid',
        willPayload: () => 'offline',
        willQos: 1,
        willRetain: true,
        mqtt5: const Mqtt5ConnectOptions(
          willPayloadFormatIndicator: true,
          willDelayInterval: 30,
          willMessageExpiry: 60,
          willContentType: 'text/plain',
          willResponseTopic: 'reply/cid',
          willCorrelationData: 'corr-1',
          willUserProperties: [UserProperty('why', 'bye')],
        ),
      ));
      final f = m.variableHeader!.connectFlags;
      expect(f.willFlag, isTrue);
      expect(f.willQos, v5.MqttQos.atLeastOnce);
      expect(f.willRetain, isTrue);
      expect(m.payload.willTopic, 'status/cid');
      expect(utf8.decode(m.payload.willPayload), 'offline');
      final w = m.payload.willProperties;
      expect(w.payloadFormatIndicator, isTrue);
      expect(w.willDelayInterval, 30);
      expect(w.messageExpiryInterval, 60);
      expect(w.contentType, 'text/plain');
      expect(w.responseTopic, 'reply/cid');
      expect(utf8.decode(w.correlationData!), 'corr-1');
      expect(w.userProperties.map((p) => '${p.pairName}=${p.pairValue}'), ['why=bye']);
      // The whole packet must serialise.
      final out = v5.MqttByteBuffer(Uint8Buffer());
      m.writeTo(out);
      expect(out.length, greaterThan(20));
    });
  });

  group('SUBSCRIBE', () {
    test('options map onto the subscription', () {
      final s = Mqtt5ClientGateway.buildSubscription(
        'a/#',
        2,
        const SubscribeOptions(
          subscriptionIdentifier: 7,
          noLocal: true,
          retainAsPublished: false,
          retainHandling: 2,
          userProperties: [UserProperty('k', 'v')],
        ),
      );
      expect(s.topic.rawTopic, 'a/#');
      expect(s.option!.maximumQos, v5.MqttQos.exactlyOnce);
      expect(s.option!.noLocal, isTrue);
      expect(s.option!.retainAsPublished, isFalse);
      expect(s.option!.retainHandling, v5.MqttRetainHandling.doNotSendRetained);
      expect(s.subscriptionIdentifier, 7);
      expect(s.userProperties.single.pairName, 'k');
      // QoS 2, noLocal, retain handling 2.
      expect(s.option!.serialize(), 0x02 | 0x04 | 0x20);
    });

    test('defaults', () {
      final s = Mqtt5ClientGateway.buildSubscription('a', 0, const SubscribeOptions());
      expect(s.option!.serialize(), 0);
      expect(s.subscriptionIdentifier, 0);
    });
  });

  group('PUBLISH properties round trip', () {
    MqttInboundProps? roundTrip(MessageProperties? p, {int qos = 1}) {
      final msg = Mqtt5ClientGateway.buildPublishMessage('t/x', Uint8List.fromList([1, 2, 3]),
          qos: qos, retain: false, properties: p);
      msg.withMessageIdentifier(9);
      final out = v5.MqttByteBuffer(Uint8Buffer());
      msg.writeTo(out);
      out.seek(0);
      final back = v5.MqttMessage.createFrom(out) as v5.MqttPublishMessage;
      return MqttInboundProps(back, Mqtt5ClientGateway.inboundProperties(back));
    }

    test('everything survives', () {
      final r = roundTrip(MessageProperties(
        payloadFormatIndicator: true,
        messageExpiryInterval: 120,
        contentType: 'application/json',
        responseTopic: 'reply/1',
        correlationData: Uint8List.fromList([0, 1, 2, 255]),
        userProperties: const [UserProperty('a', '1'), UserProperty('a', '2')],
        topicAlias: 3,
      ))!;
      expect(r.msg.payload.message, [1, 2, 3]);
      final p = r.props!;
      expect(p.payloadFormatIndicator, isTrue);
      expect(p.messageExpiryInterval, 120);
      expect(p.contentType, 'application/json');
      expect(p.responseTopic, 'reply/1');
      expect(p.correlationData, [0, 1, 2, 255]);
      expect(p.userProperties, const [UserProperty('a', '1'), UserProperty('a', '2')]);
      expect(p.topicAlias, 3);
    });

    test('no properties gives null, even for QoS 0', () {
      expect(roundTrip(null)!.props, isNull);
      expect(roundTrip(const MessageProperties(), qos: 0)!.props, isNull);
    });

    test('only what was sent comes back (no library defaults)', () {
      final p = roundTrip(const MessageProperties(contentType: 'text/plain'), qos: 0)!.props!;
      expect(p.contentType, 'text/plain');
      expect(p.messageExpiryInterval, isNull);
      expect(p.topicAlias, isNull);
      expect(p.responseTopic, isNull);
      expect(p.payloadFormatIndicator, isNull);
      expect(p.userProperties, isEmpty);
    });
  });

  group('mapReasonCode', () {
    ConnectionErrorKind kind(int code) => Mqtt5ClientGateway.mapReasonCode(code).kind;

    test('CONNACK reason codes', () {
      expect(kind(0x86), ConnectionErrorKind.authFailed);
      expect(kind(0x87), ConnectionErrorKind.notAuthorized);
      expect(kind(0x85), ConnectionErrorKind.identifierRejected);
      expect(kind(0x84), ConnectionErrorKind.protocolRejected);
      expect(kind(0x88), ConnectionErrorKind.brokerUnavailable);
      expect(kind(0x89), ConnectionErrorKind.brokerUnavailable);
      expect(kind(0x8A), ConnectionErrorKind.brokerUnavailable);
      expect(kind(0x80), ConnectionErrorKind.unknown);
      expect(kind(0x9F), ConnectionErrorKind.unknown);
    });

    test('keeps the code and the reason string', () {
      final e = Mqtt5ClientGateway.mapReasonCode(0x86, 'bad credentials');
      expect(e.reasonCode, 0x86);
      expect(e.reasonString, 'bad credentials');
      expect(e.detail, contains('bad credentials'));
      final u = Mqtt5ClientGateway.mapReasonCode(0x93);
      expect(u.reasonCode, 0x93);
      expect(u.reasonString, isNull);
    });
  });

  group('not connected', () {
    test('publish throws MqttPublishException', () {
      expect(
        Mqtt5ClientGateway().publish('a', Uint8List(0), qos: 0, retain: false),
        throwsA(isA<MqttPublishException>()),
      );
    });

    test('subscribe throws MqttSubscribeException', () {
      expect(Mqtt5ClientGateway().subscribe('a', 0), throwsA(isA<MqttSubscribeException>()));
    });

    test('unsubscribe and disconnect are no-ops; connack is null', () async {
      final gw = Mqtt5ClientGateway();
      await gw.unsubscribe('a');
      await gw.disconnect();
      expect(gw.connack, isNull);
    });

    test('a bad host is a hostNotFound', () async {
      await expectLater(
        Mqtt5ClientGateway().connect(const ConnectionConfig(name: 'x', host: 'no-such-host.invalid', clientId: 'x')),
        throwsA(isA<MqttConnectException>().having((e) => e.kind, 'kind', ConnectionErrorKind.hostNotFound)),
      );
    }, skip: 'needs DNS; covered by the integration test');
  });

  test('network errors map like the 3.1.1 gateway', () async {
    // Connection refused on a closed local port.
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    await server.close();
    await expectLater(
      Mqtt5ClientGateway().connect(ConnectionConfig(name: 'x', host: '127.0.0.1', port: port, clientId: 'x')),
      throwsA(isA<MqttConnectException>().having((e) => e.kind, 'kind', ConnectionErrorKind.connectionRefused)),
    );
  });

  test('a silent broker is a timeout', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final held = <Socket>[];
    server.listen(held.add);
    addTearDown(() async {
      for (final s in held) {
        s.destroy();
      }
      await server.close();
    });
    await expectLater(
      Mqtt5ClientGateway()
          .connect(ConnectionConfig(name: 'x', host: '127.0.0.1', port: server.port, clientId: 'x', connectTimeout: 1)),
      throwsA(isA<MqttConnectException>().having((e) => e.kind, 'kind', ConnectionErrorKind.timeout)),
    );
  });
}

class MqttInboundProps {
  MqttInboundProps(this.msg, this.props);
  final v5.MqttPublishMessage msg;
  final MessageProperties? props;
}
