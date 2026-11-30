import '../messages/topic_match.dart';
import 'connection_config.dart';

enum ConnectionField {
  name,
  host,
  port,
  path,
  clientId,
  keepAlive,
  connectTimeout,
  reconnectInterval,
  willTopic,
  sessionExpiry,
  receiveMaximum,
  maximumPacketSize,
  topicAliasMaximum,
  willDelay,
  willExpiry,
}

/// Inclusive ranges of the MQTT 5 numeric fields.
const mqtt5Ranges = <ConnectionField, (int, int)>{
  ConnectionField.sessionExpiry: (0, 0xFFFFFFFF),
  ConnectionField.receiveMaximum: (1, 65535),
  ConnectionField.maximumPacketSize: (1, 268435455),
  ConnectionField.topicAliasMaximum: (0, 65535),
  ConnectionField.willDelay: (0, 0xFFFFFFFF),
  ConnectionField.willExpiry: (0, 0xFFFFFFFF),
};

enum FieldError {
  required,
  duplicate,
  invalidHost,
  outOfRange,
  invalidPath,
  invalidWillTopic,
}

/// Validates a connection before saving. Returns an empty map when valid.
///
/// [existingNames] are the names of the *other* saved connections
/// (compared case-insensitively).
Map<ConnectionField, FieldError> validateConnection(
  ConnectionConfig c, {
  Iterable<String> existingNames = const [],
}) {
  final errors = <ConnectionField, FieldError>{};

  final name = c.name.trim();
  if (name.isEmpty) {
    errors[ConnectionField.name] = FieldError.required;
  } else if (existingNames.any((n) => n.trim().toLowerCase() == name.toLowerCase())) {
    errors[ConnectionField.name] = FieldError.duplicate;
  }

  final host = c.host.trim();
  if (host.isEmpty) {
    errors[ConnectionField.host] = FieldError.required;
  } else if (!isValidHost(host)) {
    errors[ConnectionField.host] = FieldError.invalidHost;
  }

  if (c.port < 1 || c.port > 65535) {
    errors[ConnectionField.port] = FieldError.outOfRange;
  }

  if (c.protocol.isWebSocket && !c.path.startsWith('/')) {
    errors[ConnectionField.path] = FieldError.invalidPath;
  }

  if (c.hasWill && validatePublishTopic(c.willTopic!.trim()) != null) {
    errors[ConnectionField.willTopic] = FieldError.invalidWillTopic;
  }

  if (c.clientId.trim().isEmpty) {
    errors[ConnectionField.clientId] = FieldError.required;
  }

  if (c.keepAlive < 0 || c.keepAlive > 65535) {
    errors[ConnectionField.keepAlive] = FieldError.outOfRange;
  }
  if (c.connectTimeout < 1 || c.connectTimeout > 300) {
    errors[ConnectionField.connectTimeout] = FieldError.outOfRange;
  }
  if (c.reconnectInterval < 1 || c.reconnectInterval > 3600) {
    errors[ConnectionField.reconnectInterval] = FieldError.outOfRange;
  }

  if (c.mqttVersion == MqttVersion.v5) {
    final o = c.mqtt5;
    final values = <ConnectionField, int?>{
      ConnectionField.sessionExpiry: o.sessionExpiryInterval,
      ConnectionField.receiveMaximum: o.receiveMaximum,
      ConnectionField.maximumPacketSize: o.maximumPacketSize,
      ConnectionField.topicAliasMaximum: o.topicAliasMaximum,
      if (c.hasWill) ConnectionField.willDelay: o.willDelayInterval,
      if (c.hasWill) ConnectionField.willExpiry: o.willMessageExpiry,
    };
    values.forEach((field, v) {
      final (min, max) = mqtt5Ranges[field]!;
      if (v != null && (v < min || v > max)) errors[field] = FieldError.outOfRange;
    });
  }
  return errors;
}

/// A hostname or IP address, without scheme, port or path.
bool isValidHost(String host) {
  if (host.contains('://') || host.contains('/') || host.contains(RegExp(r'\s'))) {
    return false;
  }
  // Bracketed IPv6 literal.
  if (host.startsWith('[')) return RegExp(r'^\[[0-9A-Fa-f:.]+\]$').hasMatch(host);
  if (host.contains(':')) {
    // Bare IPv6 literal (no port allowed here).
    return RegExp(r'^[0-9A-Fa-f:.]+$').hasMatch(host) && host.split(':').length > 2;
  }
  return RegExp(r'^[A-Za-z0-9]([A-Za-z0-9\-_]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9\-_]*[A-Za-z0-9])?)*$')
      .hasMatch(host);
}

/// MQTT 3.1.1 only guarantees client IDs up to 23 characters.
bool isLongClientId(String clientId) => clientId.length > 23;
