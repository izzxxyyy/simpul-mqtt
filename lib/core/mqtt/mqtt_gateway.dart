import 'dart:typed_data';

import '../../features/connections/connection_config.dart';
import 'mqtt5_types.dart';

export 'mqtt5_types.dart';

/// Why a connection attempt failed or a live connection dropped.
enum ConnectionErrorKind {
  authFailed,
  notAuthorized,
  identifierRejected,
  protocolRejected,
  brokerUnavailable,
  hostNotFound,
  connectionRefused,
  timeout,
  tlsCertificate,
  tls,
  invalidCertificateFile,
  lostConnection,
  unknown,
}

class MqttConnectException implements Exception {
  const MqttConnectException(this.kind, [this.detail, this.reasonCode, this.reasonString]);

  final ConnectionErrorKind kind;

  /// MQTT 5 reason code from CONNACK or DISCONNECT, when the broker sent one.
  final int? reasonCode;

  /// MQTT 5 reason string, when the broker sent one.
  final String? reasonString;

  /// Raw message from the underlying library, for logs and tooltips.
  final String? detail;

  @override
  String toString() => 'MqttConnectException($kind${detail == null ? '' : ': $detail'})';
}

/// The broker refused a subscription (SUBACK 0x80), or it never answered.
class MqttSubscribeException implements Exception {
  const MqttSubscribeException(this.topic, [this.detail, this.reasonCode]);

  final String topic;
  final String? detail;

  /// SUBACK reason code (0x80 on 3.1.1; 0x80+ on MQTT 5), when known.
  final int? reasonCode;

  @override
  String toString() => 'MqttSubscribeException($topic${detail == null ? '' : ': $detail'})';
}

/// A PUBLISH received from the broker.
class MqttInbound {
  const MqttInbound({
    required this.topic,
    required this.payload,
    required this.qos,
    required this.retain,
    this.properties,
  });

  final String topic;
  final Uint8List payload;
  final int qos;
  final bool retain;

  /// MQTT 5 only.
  final MessageProperties? properties;
}

/// Publishing failed before the message left (not connected, bad topic,
/// no packet ids left).
class MqttPublishException implements Exception {
  const MqttPublishException([this.detail, this.reasonCode]);

  final String? detail;

  /// MQTT 5 PUBACK/PUBREC reason code, when the broker refused it.
  final int? reasonCode;

  @override
  String toString() => 'MqttPublishException(${detail ?? ''})';
}

/// The one place the app talks to an MQTT client library. One instance per
/// connection attempt.
abstract interface class MqttGateway {
  /// Completes when the broker accepts the connection.
  /// Throws [MqttConnectException] otherwise.
  Future<void> connect(ConnectionConfig config);

  /// Closes the connection. Safe to call when not connected.
  Future<void> disconnect();

  /// Completes when the broker grants the subscription.
  /// Throws [MqttSubscribeException] when it refuses or doesn't answer.
  /// [options] are used on MQTT 5 and ignored on 3.1.1.
  Future<void> subscribe(String topic, int qos, {SubscribeOptions options = const SubscribeOptions()});

  /// Sends UNSUBSCRIBE; does not wait for the broker.
  Future<void> unsubscribe(String topic);

  /// Sends a PUBLISH. Throws [MqttPublishException] if it can't be sent.
  /// [properties] are used on MQTT 5 and ignored on 3.1.1.
  Future<void> publish(
    String topic,
    Uint8List payload, {
    required int qos,
    required bool retain,
    MessageProperties? properties,
  });

  /// CONNACK details after a successful [connect] (MQTT 5); `null` on 3.1.1.
  ConnackInfo? get connack;

  /// Messages from the broker while connected.
  Stream<MqttInbound> get messages;

  /// Fires once when an established connection drops without [disconnect].
  /// The error carries the broker's DISCONNECT reason on MQTT 5.
  Stream<MqttConnectException> get connectionLost;
}

/// Makes a gateway for a protocol version.
typedef MqttGatewayFactory = MqttGateway Function(MqttVersion version);
