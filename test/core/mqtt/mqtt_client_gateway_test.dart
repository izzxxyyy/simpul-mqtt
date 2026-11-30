import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_client_gateway.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';

void main() {
  const base = ConnectionConfig(name: 'n', host: 'broker.local', clientId: 'cid', keepAlive: 30, connectTimeout: 7);

  group('buildClient', () {
    test('Last Will goes into CONNECT only when a topic is set', () {
      final none = MqttClientGateway.buildClient(base).connectionMessage!;
      expect(none.variableHeader!.connectFlags.willFlag, isFalse);

      final will = MqttClientGateway.buildClient(base.copyWith(
        willTopic: () => 'status/cid',
        willPayload: () => 'offline',
        willQos: 1,
        willRetain: true,
      )).connectionMessage!;
      expect(will.variableHeader!.connectFlags.willFlag, isTrue);
      expect(will.variableHeader!.connectFlags.willQos, MqttQos.atLeastOnce);
      expect(will.variableHeader!.connectFlags.willRetain, isTrue);
      expect(will.payload.willTopic, 'status/cid');
      expect(will.payload.willMessage, 'offline');
    });

    test('plain TCP', () {
      final c = MqttClientGateway.buildClient(base);
      expect(c.server, 'broker.local');
      expect(c.port, 1883);
      expect(c.secure, isFalse);
      expect(c.useWebSocket, isFalse);
      expect(c.keepAlivePeriod, 30);
      expect(c.connectTimeoutPeriod, 7000);
      expect(c.autoReconnect, isFalse);
    });

    test('mqtts uses TLS', () {
      final c = MqttClientGateway.buildClient(base.copyWith(protocol: MqttProtocol.mqtts, port: 8883));
      expect(c.secure, isTrue);
      expect(c.useWebSocket, isFalse);
    });

    test('ws builds a URL with the path', () {
      final c = MqttClientGateway.buildClient(
          base.copyWith(protocol: MqttProtocol.ws, port: 8083, path: '/mqtt'));
      expect(c.server, 'ws://broker.local/mqtt');
      expect(c.useWebSocket, isTrue);
      expect(c.secure, isFalse);
      // Mosquitto refuses the handshake when offered several subprotocols.
      // ignore: invalid_use_of_protected_member
      expect(c.websocketProtocolString, ['mqtt']);
    });

    test('wss with self-signed allowed switches to the TLS-aware WebSocket', () {
      final plain = MqttClientGateway.buildClient(base.copyWith(protocol: MqttProtocol.wss));
      expect(plain.server, 'wss://broker.local/mqtt');
      expect(plain.useAlternateWebSocketImplementation, isFalse);

      final relaxed = MqttClientGateway.buildClient(
          base.copyWith(protocol: MqttProtocol.wss, allowInvalidCert: true));
      expect(relaxed.useAlternateWebSocketImplementation, isTrue);
      expect(relaxed.onBadCertificate, isNotNull);
    });

    test('a broken certificate file is reported before connecting', () {
      expect(
        () => MqttClientGateway.buildClient(base.copyWith(
          protocol: MqttProtocol.mqtts,
          caCert: () => '-----BEGIN CERTIFICATE-----\nnot base64\n-----END CERTIFICATE-----',
        )),
        throwsA(isA<MqttConnectException>()
            .having((e) => e.kind, 'kind', ConnectionErrorKind.invalidCertificateFile)),
      );
    });
  });

  group('mapError', () {
    ConnectionErrorKind kind(Object? e, [MqttConnectReturnCode? code]) =>
        MqttClientGateway.mapError(e, code).kind;

    test('CONNACK return codes', () {
      expect(kind(null, MqttConnectReturnCode.badUsernameOrPassword), ConnectionErrorKind.authFailed);
      expect(kind(null, MqttConnectReturnCode.notAuthorized), ConnectionErrorKind.notAuthorized);
      expect(kind(null, MqttConnectReturnCode.identifierRejected), ConnectionErrorKind.identifierRejected);
      expect(kind(null, MqttConnectReturnCode.brokerUnavailable), ConnectionErrorKind.brokerUnavailable);
      expect(kind(null, MqttConnectReturnCode.unacceptedProtocolVersion),
          ConnectionErrorKind.protocolRejected);
    });

    test('network errors', () {
      expect(kind(const SocketException('Failed host lookup: nope')), ConnectionErrorKind.hostNotFound);
      expect(kind(const SocketException('Connection refused')), ConnectionErrorKind.connectionRefused);
      expect(kind(TimeoutException('x')), ConnectionErrorKind.timeout);
      expect(kind(const HandshakeException('CERTIFICATE_VERIFY_FAILED')),
          ConnectionErrorKind.tlsCertificate);
      expect(kind(const HandshakeException('WRONG_VERSION_NUMBER')), ConnectionErrorKind.tls);
      expect(kind(StateError('?')), ConnectionErrorKind.unknown);
    });
  });
}
