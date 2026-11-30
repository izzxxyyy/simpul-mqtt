import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:mqtt5_client/mqtt5_client.dart';
import 'package:mqtt5_client/mqtt5_server_client.dart';
import 'package:typed_data/typed_data.dart' show Uint8Buffer;

import '../../features/connections/connection_config.dart';
import 'mqtt_client_gateway.dart' show MqttClientGateway;
import 'mqtt_gateway.dart';

/// [MqttGateway] backed by `package:mqtt5_client` (MQTT 5).
///
/// Reconnecting is handled by the session layer (with back-off), so the
/// library's own auto-reconnect stays off.
class Mqtt5ClientGateway implements MqttGateway {
  MqttServerClient? _client;
  final _lost = StreamController<MqttConnectException>.broadcast();
  bool _closing = false;
  final _pendingSubs = <String, Completer<void>>{};
  final _pendingUnsubs = <String, Completer<void>>{};
  final _messages = StreamController<MqttInbound>.broadcast();
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updatesSub;
  ConnackInfo? _connack;

  /// How long to wait for a SUBACK.
  static const subscribeTimeout = Duration(seconds: 10);

  @override
  Stream<MqttInbound> get messages => _messages.stream;

  @override
  Stream<MqttConnectException> get connectionLost => _lost.stream;

  @override
  ConnackInfo? get connack => _connack;

  @override
  Future<void> connect(ConnectionConfig config) async {
    final client = buildClient(config);
    _client = client;
    _closing = false;
    _connack = null;

    client.onDisconnected = () {
      final status = client.connectionStatus;
      final origin = status?.disconnectionOrigin;
      _failPending('Connection lost');
      final dropped = origin == MqttDisconnectionOrigin.unsolicited || origin == MqttDisconnectionOrigin.brokerSolicited;
      if (!_closing && dropped) {
        _lost.add(_lostError(status));
      }
    };

    client.onSubscribed = (sub) => _pendingSubs.remove(sub.topic.rawTopic)?.complete();
    client.onSubscribeFail = (sub) {
      final code = _subscribeCode(sub.reasonCode) ?? 0x80;
      final topic = sub.topic.rawTopic ?? '';
      _pendingSubs.remove(topic)?.completeError(
            MqttSubscribeException(topic, 'Refused by the broker (0x${code.toRadixString(16)})', code),
          );
    };
    client.onUnsubscribed = (sub) => _pendingUnsubs.remove(sub.topic.rawTopic)?.complete();

    try {
      await client.connect(
        _blankToNull(config.username),
        _blankToNull(config.password),
      );
    } catch (e) {
      final status = client.connectionStatus;
      _closing = true;
      client.disconnect();
      throw _mapConnectFailure(e, status);
    }

    final status = client.connectionStatus;
    if (status?.state != MqttConnectionState.connected) {
      _closing = true;
      client.disconnect();
      throw _mapConnectFailure(null, status);
    }
    try {
      _connack = _connackFrom(status!.connectAckMessage);
    } catch (_) {
      _connack = const ConnackInfo();
    }
    _updatesSub = client.updates?.listen(_onUpdates);
  }

  void _onUpdates(List<MqttReceivedMessage<MqttMessage>> batch) {
    for (final m in batch) {
      final p = m.payload;
      if (p is! MqttPublishMessage) continue;
      final topic = p.variableHeader?.topicName ?? '';
      _messages.add(MqttInbound(
        topic: topic.isEmpty ? m.topic ?? '' : topic,
        payload: Uint8List.fromList(p.payload.message ?? const []),
        qos: p.header?.qos.index ?? 0,
        retain: p.header?.retain ?? false,
        properties: inboundProperties(p),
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
      MqttPublicationTopic(topic); // rejects wildcards and empty topics
      client.publishUserMessage(buildPublishMessage(topic, payload, qos: qos, retain: retain, properties: properties));
    } catch (e) {
      throw MqttPublishException(e.toString());
    }
  }

  @override
  Future<void> subscribe(String topic, int qos, {SubscribeOptions options = const SubscribeOptions()}) async {
    final client = _client;
    if (client == null || client.connectionStatus?.state != MqttConnectionState.connected) {
      throw MqttSubscribeException(topic, 'Not connected');
    }
    // The library silently ignores a SUBSCRIBE for a topic it already tracks
    // (no SUBACK ever comes), so drop the old one first.
    if (client.getSubscriptionTopicStatus(topic) != MqttSubscriptionStatus.doesNotExist) {
      final gone = Completer<void>();
      _pendingUnsubs[topic] = gone;
      try {
        client.unsubscribeStringTopic(topic);
        await gone.future.timeout(subscribeTimeout);
      } on TimeoutException {
        _pendingUnsubs.remove(topic);
      } catch (e) {
        _pendingUnsubs.remove(topic);
        throw MqttSubscribeException(topic, e.toString());
      }
    }
    final done = Completer<void>();
    _pendingSubs[topic] = done;
    final MqttSubscription? sub;
    try {
      sub = client.subscribeWithSubscription(buildSubscription(topic, qos, options));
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
    client.unsubscribeStringTopic(topic);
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
    final unsubs = Map.of(_pendingUnsubs);
    _pendingUnsubs.clear();
    for (final c in unsubs.values) {
      c.completeError(StateError(why));
    }
  }

  // ---------------------------------------------------------------- build

  /// Builds a configured, not-yet-connected client. Visible for tests.
  static MqttServerClient buildClient(ConnectionConfig c) {
    final server = c.protocol.isWebSocket ? '${c.protocol.scheme}://${c.host}${c.path}' : c.host;
    final client = MqttServerClient.withPort(
      server,
      c.clientId,
      c.port,
      maxConnectionAttempts: 1,
    );
    client.logging(on: false);
    client.keepAlivePeriod = c.keepAlive;
    // mqtt5_client has no connectTimeoutPeriod; socketTimeout bounds both the
    // TCP connect and the wait for CONNACK.
    client.socketTimeout = c.connectTimeout * 1000;
    client.autoReconnect = false;
    client.connectionMessage = buildConnectMessage(c);

    if (c.protocol.isWebSocket) {
      client.useWebSocket = true;
      // Offering several subprotocols makes Mosquitto close the handshake.
      client.websocketProtocols = MqttConstants.protocolsSingleDefault;
      if (c.protocol.isSecure && (c.hasTlsFiles || c.allowInvalidCert)) {
        // Only the alternate implementation honours a custom SecurityContext.
        client.useAlternateWebSocketImplementation = true;
      }
    } else if (c.protocol.isSecure) {
      client.secure = true;
    }

    if (c.protocol.isSecure) {
      client.securityContext = MqttClientGateway.buildSecurityContext(c);
      if (c.allowInvalidCert) {
        client.onBadCertificate = (_) => true;
      }
    }
    return client;
  }

  /// The CONNECT packet for [c], with MQTT 5 properties and Last Will.
  /// Visible for tests.
  static MqttConnectMessage buildConnectMessage(ConnectionConfig c) {
    final o = c.mqtt5;
    var message = MqttConnectMessage().withClientIdentifier(c.clientId).keepAliveFor(c.keepAlive);
    // Not startSession(): the library turns a 0 expiry into "never".
    if (c.cleanSession) message = message.startClean();

    final expiry = o.sessionExpiryInterval;
    if (expiry == null) {
      message = message.withSessionExpiryInterval(Mqtt5ConnectOptions.neverExpires);
    } else if (expiry > 0) {
      message = message.withSessionExpiryInterval(expiry);
    }
    final receiveMax = o.receiveMaximum;
    if (receiveMax != null && receiveMax > 0 && receiveMax <= 0xFFFF) {
      message = message.withReceiveMaximum(receiveMax);
    }
    final maxPacket = o.maximumPacketSize;
    if (maxPacket != null && maxPacket > 0) message = message.withMaximumMessageSize(maxPacket);
    final aliasMax = o.topicAliasMaximum;
    if (aliasMax != null && aliasMax >= 0 && aliasMax <= 0xFFFF) message = message.withTopicAliasMaximum(aliasMax);
    if (o.requestResponseInformation) message = message.withRequestResponseInformation(true);
    if (!o.requestProblemInformation) message = message.withRequestProblemInformation(false);
    if (o.userProperties.isNotEmpty) message = message.withUserProperties(_toLibProps(o.userProperties));

    if (c.hasWill) {
      message = message
          .will()
          .withWillTopic(c.willTopic!.trim())
          .withWillPayload(Uint8Buffer()..addAll(utf8.encode(c.willPayload ?? '')))
          .withWillQos(MqttQos.values[c.willQos]);
      if (c.willRetain) message = message.withWillRetain();

      final w = MqttWillProperties();
      if (o.willPayloadFormatIndicator) w.payloadFormatIndicator = true;
      final delay = o.willDelayInterval;
      if (delay != null && delay > 0) w.willDelayInterval = delay;
      final msgExpiry = o.willMessageExpiry;
      if (msgExpiry != null && msgExpiry > 0) w.messageExpiryInterval = msgExpiry;
      if (_nonEmpty(o.willContentType)) w.contentType = o.willContentType;
      if (_nonEmpty(o.willResponseTopic)) w.responseTopic = o.willResponseTopic;
      if (_nonEmpty(o.willCorrelationData)) {
        w.correlationData = Uint8Buffer()..addAll(utf8.encode(o.willCorrelationData!));
      }
      if (o.willUserProperties.isNotEmpty) w.userProperties = _toLibProps(o.willUserProperties);
      message = message.withWillProperties(w);
    }
    return message;
  }

  /// A PUBLISH with MQTT 5 [properties]. Visible for tests.
  static MqttPublishMessage buildPublishMessage(
    String topic,
    Uint8List payload, {
    required int qos,
    required bool retain,
    MessageProperties? properties,
  }) {
    final msg = MqttPublishMessage().toTopic(topic).withQos(MqttQos.values[qos]).publishData(Uint8Buffer()..addAll(payload));
    msg.setRetain(state: retain);
    final p = properties;
    if (p == null) return msg;
    if (p.payloadFormatIndicator != null) msg.withPayloadFormatIndicator(p.payloadFormatIndicator!);
    if (p.messageExpiryInterval != null) msg.withMessageExpiryInterval(p.messageExpiryInterval!);
    if (_nonEmpty(p.contentType)) msg.withContentType(p.contentType!);
    if (_nonEmpty(p.responseTopic)) msg.withResponseTopic(p.responseTopic!);
    if (p.correlationData != null) msg.withResponseCorrelationdata(Uint8Buffer()..addAll(p.correlationData!));
    if (p.userProperties.isNotEmpty) msg.withUserProperties(_toLibProps(p.userProperties));
    if (p.topicAlias != null && p.topicAlias! > 0) msg.withTopicAlias(p.topicAlias!);
    return msg;
  }

  /// A SUBSCRIBE entry with its options. Visible for tests.
  static MqttSubscription buildSubscription(String topic, int qos, SubscribeOptions o) {
    final option = MqttSubscriptionOption()
      ..maximumQos = MqttQos.values[qos]
      ..noLocal = o.noLocal
      // The library defaults this to true; the app's default is false.
      ..retainAsPublished = o.retainAsPublished
      ..retainHandling = MqttRetainHandling.values[o.retainHandling.clamp(0, 2)];
    final sub = MqttSubscription(MqttSubscriptionTopic(topic), option);
    if (o.subscriptionIdentifier != null) sub.subscriptionIdentifier = o.subscriptionIdentifier!;
    if (o.userProperties.isNotEmpty) sub.userProperties = _toLibProps(o.userProperties);
    return sub;
  }

  // -------------------------------------------------------------- reading

  /// MQTT 5 properties of a received PUBLISH, or `null` when it carries none.
  ///
  /// The library fills absent properties with defaults (expiry 65535, topic
  /// alias 255, empty strings), so the property bytes are re-read to learn
  /// which ones were really on the wire. Visible for tests.
  static MessageProperties? inboundProperties(MqttPublishMessage m) {
    final header = m.variableHeader;
    if (header == null) return null;
    final List<MqttIProperty> props;
    try {
      final out = MqttByteBuffer(Uint8Buffer());
      header.writeTo(out);
      final bytes = out.buffer!.toList();
      final topicLen = bytes[0] << 8 | bytes[1];
      final offset = 2 + topicLen + (m.header!.qos == MqttQos.atMostOnce ? 0 : 2);
      final container = MqttPropertyContainer();
      container.readFrom(MqttByteBuffer(Uint8Buffer()..addAll(bytes.sublist(offset))));
      props = container.toList();
    } catch (_) {
      return null;
    }
    bool? format;
    int? expiry;
    String? contentType;
    String? responseTopic;
    Uint8List? correlation;
    int? alias;
    final users = <UserProperty>[];
    final ids = <int>[];
    for (final p in props) {
      final v = p.value;
      switch (p.identifier) {
        case MqttPropertyIdentifier.payloadFormatIndicator:
          format = v == 1;
        case MqttPropertyIdentifier.messageExpiryInterval:
          expiry = v as int;
        case MqttPropertyIdentifier.contentType:
          contentType = v as String;
        case MqttPropertyIdentifier.responseTopic:
          responseTopic = v as String;
        case MqttPropertyIdentifier.correlationdata:
          correlation = Uint8List.fromList((v as Iterable).cast<int>().toList());
        case MqttPropertyIdentifier.topicAlias:
          alias = v as int;
        case MqttPropertyIdentifier.subscriptionIdentifier:
          ids.add(v as int);
        case MqttPropertyIdentifier.userProperty:
          final u = p as MqttUserProperty;
          users.add(UserProperty(u.pairName ?? '', u.pairValue ?? ''));
        default:
          break;
      }
    }
    final result = MessageProperties(
      payloadFormatIndicator: format,
      messageExpiryInterval: expiry,
      contentType: contentType,
      responseTopic: responseTopic,
      correlationData: correlation,
      userProperties: users,
      subscriptionIdentifiers: ids,
      topicAlias: alias,
    );
    return result.isEmpty ? null : result;
  }

  static ConnackInfo _connackFrom(MqttConnectAckMessage m) {
    final keepAlive = m.serverKeepAlive;
    return ConnackInfo(
      responseInformation: _emptyToNull(m.responseInformation),
      assignedClientIdentifier: _emptyToNull(m.assignedClientIdentifier),
      // The library reports 0 when the broker sent none.
      serverKeepAlive: keepAlive == null || keepAlive == 0 ? null : keepAlive,
      reasonString: _emptyToNull(m.reasonString),
      userProperties: [
        for (final u in m.userProperty ?? const <MqttUserProperty>[]) UserProperty(u.pairName ?? '', u.pairValue ?? ''),
      ],
    );
  }

  // --------------------------------------------------------------- errors

  /// Maps a CONNACK reason code (>= 0x80) to a [MqttConnectException] that
  /// keeps [code] and [reasonString].
  static MqttConnectException mapReasonCode(int code, [String? reasonString]) {
    final kind = switch (code) {
      0x86 => ConnectionErrorKind.authFailed,
      0x87 => ConnectionErrorKind.notAuthorized,
      0x85 => ConnectionErrorKind.identifierRejected,
      0x84 => ConnectionErrorKind.protocolRejected,
      0x88 || 0x89 || 0x8A => ConnectionErrorKind.brokerUnavailable,
      _ => ConnectionErrorKind.unknown,
    };
    final hex = '0x${code.toRadixString(16).toUpperCase()}';
    final detail = _nonEmpty(reasonString) ? 'CONNACK $hex: $reasonString' : 'CONNACK $hex';
    return MqttConnectException(kind, detail, code, _emptyToNull(reasonString));
  }

  static MqttConnectException _mapConnectFailure(Object? error, MqttConnectionStatus? status) {
    final code = _connectCode(status?.reasonCode);
    // 0xFF is the library's "not set": no CONNACK was received.
    if (code != null && code >= 0x80 && code != 0xFF) return mapReasonCode(code, status?.reasonString);
    if (error is MqttNoConnectionException) {
      // No CONNACK arrived within the connect timeout.
      return MqttConnectException(ConnectionErrorKind.timeout, error.toString());
    }
    return MqttClientGateway.mapError(error, null);
  }

  static MqttConnectException _lostError(MqttConnectionStatus? status) {
    int? code;
    String? reason;
    if (status?.disconnectionOrigin == MqttDisconnectionOrigin.brokerSolicited) {
      try {
        final m = status!.disconnectMessage;
        code = MqttDisconnectReasonCodeSupport.mqttDisconnectReasonCode.asInt(m.reasonCode);
        reason = _emptyToNull(m.reasonString);
      } catch (_) {
        // No DISCONNECT message was recorded.
      }
    }
    final detail = code == null
        ? 'Connection lost'
        : 'Disconnected by the broker (0x${code.toRadixString(16).toUpperCase()}${reason == null ? '' : ': $reason'})';
    return MqttConnectException(ConnectionErrorKind.lostConnection, detail, code, reason);
  }

  static int? _connectCode(MqttConnectReasonCode? c) =>
      c == null ? null : MqttConnectReasonCodeSupport.mqttConnectReasonCode.asInt(c);

  static int? _subscribeCode(MqttSubscribeReasonCode? c) =>
      c == null ? null : MqttSubscribeReasonCodeSupport.mqttSubscribeReasonCode.asInt(c);

  // -------------------------------------------------------------- helpers

  static List<MqttUserProperty> _toLibProps(List<UserProperty> props) => [
        for (final p in props)
          MqttUserProperty()
            ..pairName = p.name
            ..pairValue = p.value,
      ];

  static bool _nonEmpty(String? v) => v != null && v.isNotEmpty;
  static String? _emptyToNull(String? v) => v == null || v.isEmpty ? null : v;
  static String? _blankToNull(String? v) => v == null || v.isEmpty ? null : v;
}
