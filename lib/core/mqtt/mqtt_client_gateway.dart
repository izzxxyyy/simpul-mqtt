import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:typed_data/typed_data.dart' show Uint8Buffer;

import '../../features/connections/connection_config.dart';
import 'mqtt_gateway.dart';

/// [MqttGateway] backed by `package:mqtt_client` (MQTT 3.1.1).
///
/// Reconnecting is handled by the session layer (with back-off), so the
/// library's own auto-reconnect stays off.
class MqttClientGateway implements MqttGateway {
  MqttServerClient? _client;
  final _lost = StreamController<MqttConnectException>.broadcast();
  bool _closing = false;
  final _pendingSubs = <String, Completer<void>>{};
  final _messages = StreamController<MqttInbound>.broadcast();
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updatesSub;

  @override
  Stream<MqttInbound> get messages => _messages.stream;

  /// How long to wait for a SUBACK.
  static const subscribeTimeout = Duration(seconds: 10);

  @override
  Stream<MqttConnectException> get connectionLost => _lost.stream;

  @override
  ConnackInfo? get connack => null;

  @override
  Future<void> connect(ConnectionConfig config) async {
    final client = buildClient(config);
    _client = client;
    _closing = false;

    client.onDisconnected = () {
      final origin = client.connectionStatus?.disconnectionOrigin;
      _failPending('Connection lost');
      if (!_closing && origin == MqttDisconnectionOrigin.unsolicited) {
        _lost.add(const MqttConnectException(ConnectionErrorKind.lostConnection));
      }
    };

    client.onSubscribed = (topic) => _pendingSubs.remove(topic)?.complete();
    client.onSubscribeFail = (topic) => _pendingSubs
        .remove(topic)
        ?.completeError(MqttSubscribeException(topic, 'Refused by the broker', 0x80));

    try {
      await client.connect(
        _blankToNull(config.username),
        _blankToNull(config.password),
      );
    } catch (e) {
      _closing = true;
      client.disconnect();
      throw mapError(e, client.connectionStatus?.returnCode);
    }

    final status = client.connectionStatus;
    if (status?.state != MqttConnectionState.connected) {
      _closing = true;
      client.disconnect();
      throw mapError(null, status?.returnCode);
    }
    _updatesSub = client.updates?.listen(_onUpdates);
  }

  void _onUpdates(List<MqttReceivedMessage<MqttMessage>> batch) {
    for (final m in batch) {
      final p = m.payload;
      if (p is! MqttPublishMessage) continue;
      _messages.add(MqttInbound(
        topic: p.variableHeader?.topicName ?? m.topic,
        payload: Uint8List.fromList(p.payload.message),
        qos: p.header?.qos.index ?? 0,
        retain: p.header?.retain ?? false,
      ));
    }
  }

  @override
  Future<void> publish(
    String topic,
    Uint8List payload, {
    required int qos,
    required bool retain,
    MessageProperties? properties,
  }) async {
    final client = _client;
    if (client == null || client.connectionStatus?.state != MqttConnectionState.connected) {
      throw const MqttPublishException('Not connected');
    }
    try {
      client.publishMessage(topic, MqttQos.values[qos], Uint8Buffer()..addAll(payload), retain: retain);
    } catch (e) {
      throw MqttPublishException(e.toString());
    }
  }

  @override
  Future<void> subscribe(String topic, int qos, {SubscribeOptions options = const SubscribeOptions()}) async {
    final client = _client;
    if (client == null) throw MqttSubscribeException(topic, 'Not connected');
    final done = Completer<void>();
    _pendingSubs[topic] = done;
    final Subscription? sub;
    try {
      sub = client.subscribe(topic, MqttQos.values[qos]);
    } catch (e) {
      _pendingSubs.remove(topic);
      throw MqttSubscribeException(topic, e.toString());
    }
    if (sub == null) {
      _pendingSubs.remove(topic);
      throw MqttSubscribeException(topic, 'Could not send SUBSCRIBE');
    }
    try {
      await done.future.timeout(subscribeTimeout);
    } on TimeoutException {
      _pendingSubs.remove(topic);
      throw MqttSubscribeException(topic, 'No SUBACK');
    }
  }

  @override
  Future<void> unsubscribe(String topic) async {
    final client = _client;
    if (client == null || client.connectionStatus?.state != MqttConnectionState.connected) return;
    client.unsubscribe(topic);
  }

  @override
  Future<void> disconnect() async {
    _closing = true;
    await _updatesSub?.cancel();
    _updatesSub = null;
    _client?.disconnect();
    _client = null;
    _failPending('Disconnected');
  }

  void _failPending(String why) {
    final pending = Map.of(_pendingSubs);
    _pendingSubs.clear();
    pending.forEach((topic, c) => c.completeError(MqttSubscribeException(topic, why)));
  }

  /// Builds a configured, not-yet-connected client. Visible for tests.
  static MqttServerClient buildClient(ConnectionConfig c) {
    final server = c.protocol.isWebSocket
        ? '${c.protocol.scheme}://${c.host}${c.path}'
        : c.host;
    final client = MqttServerClient.withPort(
      server,
      c.clientId,
      c.port,
      maxConnectionAttempts: 1,
    );
    client.logging(on: false);
    client.setProtocolV311();
    client.keepAlivePeriod = c.keepAlive;
    client.connectTimeoutPeriod = c.connectTimeout * 1000;
    client.autoReconnect = false;

    var message = MqttConnectMessage().withClientIdentifier(c.clientId);
    if (c.cleanSession) message = message.startClean();
    if (c.hasWill) {
      message = message
          .withWillTopic(c.willTopic!.trim())
          .withWillMessage(c.willPayload ?? '')
          .withWillQos(MqttQos.values[c.willQos]);
      if (c.willRetain) message = message.withWillRetain();
    }
    client.connectionMessage = message;

    if (c.protocol.isWebSocket) {
      client.useWebSocket = true;
      // MQTT 3.1.1 registers only "mqtt"; offering the library's default list
      // (mqtt, mqttv3.1, mqttv3.11) makes Mosquitto close the handshake.
      client.websocketProtocols = MqttClientConstants.protocolsSingleDefault;
      if (c.protocol.isSecure && (c.hasTlsFiles || c.allowInvalidCert)) {
        // Only the alternate implementation honours a custom SecurityContext.
        client.useAlternateWebSocketImplementation = true;
      }
    } else if (c.protocol.isSecure) {
      client.secure = true;
    }

    if (c.protocol.isSecure) {
      client.securityContext = buildSecurityContext(c);
      if (c.allowInvalidCert) {
        client.onBadCertificate = (_) => true;
      }
    }
    return client;
  }

  /// Trusts the system roots plus any CA the user supplied, and presents a
  /// client certificate when one is configured.
  static SecurityContext buildSecurityContext(ConnectionConfig c) {
    final caCert = c.caCert;
    final clientCert = c.clientCert;
    final clientKey = c.clientKey;
    if (caCert == null && clientCert == null) {
      return SecurityContext.defaultContext;
    }
    try {
      final ctx = SecurityContext(withTrustedRoots: true);
      if (caCert != null) ctx.setTrustedCertificatesBytes(utf8.encode(caCert));
      if (clientCert != null) ctx.useCertificateChainBytes(utf8.encode(clientCert));
      if (clientKey != null) ctx.usePrivateKeyBytes(utf8.encode(clientKey));
      return ctx;
    } on TlsException catch (e) {
      throw MqttConnectException(ConnectionErrorKind.invalidCertificateFile, e.message);
    }
  }

  /// Turns library exceptions and CONNACK codes into [MqttConnectException].
  static MqttConnectException mapError(Object? error, MqttConnectReturnCode? code) {
    if (error is MqttConnectException) return error;
    switch (code) {
      case MqttConnectReturnCode.badUsernameOrPassword:
        return const MqttConnectException(ConnectionErrorKind.authFailed);
      case MqttConnectReturnCode.notAuthorized:
        return const MqttConnectException(ConnectionErrorKind.notAuthorized);
      case MqttConnectReturnCode.identifierRejected:
        return const MqttConnectException(ConnectionErrorKind.identifierRejected);
      case MqttConnectReturnCode.unacceptedProtocolVersion:
        return const MqttConnectException(ConnectionErrorKind.protocolRejected);
      case MqttConnectReturnCode.brokerUnavailable:
        return const MqttConnectException(ConnectionErrorKind.brokerUnavailable);
      default:
        break;
    }
    final detail = error?.toString();
    if (error is HandshakeException) {
      final msg = error.toString().toUpperCase();
      final certProblem = msg.contains('CERTIFICATE') || msg.contains('CERT_');
      return MqttConnectException(
        certProblem ? ConnectionErrorKind.tlsCertificate : ConnectionErrorKind.tls,
        detail,
      );
    }
    if (error is TlsException) {
      return MqttConnectException(ConnectionErrorKind.tls, detail);
    }
    if (error is SocketException) {
      final msg = error.message.toLowerCase() + (error.osError?.message.toLowerCase() ?? '');
      if (msg.contains('host lookup') || msg.contains('nodename') || msg.contains('not known')) {
        return MqttConnectException(ConnectionErrorKind.hostNotFound, detail);
      }
      if (msg.contains('refused')) {
        return MqttConnectException(ConnectionErrorKind.connectionRefused, detail);
      }
      if (msg.contains('timed out')) {
        return MqttConnectException(ConnectionErrorKind.timeout, detail);
      }
    }
    if (error is TimeoutException) {
      return MqttConnectException(ConnectionErrorKind.timeout, detail);
    }
    if (error is NoConnectionException) {
      final msg = error.toString().toLowerCase();
      if (msg.contains('timed out') || msg.contains('timeout') || msg.contains('failed to connect')) {
        return MqttConnectException(ConnectionErrorKind.timeout, detail);
      }
    }
    return MqttConnectException(ConnectionErrorKind.unknown, detail);
  }

  static String? _blankToNull(String? v) => v == null || v.isEmpty ? null : v;
}
