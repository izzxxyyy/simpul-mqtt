import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../subscriptions/subscription_config.dart';
import '../../core/mqtt/mqtt5_types.dart';
import 'connection_config.dart';

const _formatId = 'mqtt-client-app/connections';
const _version = 1;

@immutable
class ConnectionBundle {
  const ConnectionBundle(this.connection, this.subscriptions);
  final ConnectionConfig connection;
  final List<SubscriptionConfig> subscriptions;
}

class ConnectionImportException implements Exception {
  const ConnectionImportException(this.message);
  final String message;
  @override
  String toString() => 'ConnectionImportException: $message';
}

String _hexColor(int argb) =>
    '#${(argb & 0xFFFFFFFF).toRadixString(16).toUpperCase().padLeft(8, '0')}';

/// Pretty JSON (2-space). Never includes password or clientKey.
String exportConnections(List<ConnectionBundle> bundles) {
  final conns = <Map<String, Object?>>[];
  for (final b in bundles) {
    final c = b.connection;
    final map = <String, Object?>{
      'name': c.name,
      'protocol': c.protocol.name,
      'host': c.host,
      'port': c.port,
      'path': c.path,
      'clientId': c.clientId,
      'username': c.username,
      'mqttVersion': c.mqttVersion.name,
      'cleanSession': c.cleanSession,
      'keepAlive': c.keepAlive,
      'connectTimeout': c.connectTimeout,
      'autoReconnect': c.autoReconnect,
      'reconnectInterval': c.reconnectInterval,
      'caCert': c.caCert,
      'clientCert': c.clientCert,
      'allowInvalidCert': c.allowInvalidCert,
      'willTopic': c.willTopic,
      'willPayload': c.willPayload,
      'willQos': c.willQos,
      'willRetain': c.willRetain,
      if (c.mqttVersion == MqttVersion.v5) 'mqtt5': c.mqtt5.toJson(),
    }..removeWhere((_, v) => v == null);
    map['subscriptions'] = [
      for (final s in b.subscriptions)
        <String, Object?>{
          'topic': s.topic,
          'qos': s.qos,
          'color': _hexColor(s.color),
          'alias': s.alias,
          'enabled': s.enabled,
          'payloadFormat': s.payloadFormat.name,
          if (!s.options.isDefault) 'mqtt5': s.options.toJson(),
        }..removeWhere((_, v) => v == null),
    ];
    conns.add(map);
  }
  return const JsonEncoder.withIndent('  ').convert({
    'format': _formatId,
    'version': _version,
    'connections': conns,
  });
}

/// Parses a file made by [exportConnections]. Returned connections have
/// `id == null`; subscriptions have `id == null` and `connectionId == 0`.
/// Password and clientKey are always null. Throws [ConnectionImportException].
List<ConnectionBundle> importConnections(String source) {
  final Object? root;
  try {
    root = jsonDecode(source);
  } on FormatException {
    throw const ConnectionImportException('Not a valid JSON file');
  }
  if (root is! Map<String, dynamic>) {
    throw const ConnectionImportException('Not a connections file (expected a JSON object)');
  }
  if (root['format'] != _formatId) {
    throw const ConnectionImportException('Not a connections file (wrong format)');
  }
  final version = root['version'];
  if (version is! int) {
    throw const ConnectionImportException('Missing or invalid "version"');
  }
  if (version > _version) {
    throw ConnectionImportException(
        'File is from a newer version ($version); this app supports up to $_version');
  }
  final conns = root['connections'];
  if (conns is! List) {
    throw const ConnectionImportException('"connections" must be a list');
  }
  return [for (var i = 0; i < conns.length; i++) _parseConnection(conns[i], i)];
}

class _Reader {
  _Reader(this.map, this.where);
  final Map<String, dynamic> map;
  final String where;

  Never _bad(String field, String expected) =>
      throw ConnectionImportException('$where: "$field" must be $expected');

  String reqString(String field) {
    final v = map[field];
    if (v is! String || v.trim().isEmpty) _bad(field, 'a non-empty string');
    return v;
  }

  String? string(String field) {
    final v = map[field];
    if (v == null) return null;
    if (v is! String) _bad(field, 'a string');
    return v;
  }

  bool boolean(String field, bool def) {
    final v = map[field];
    if (v == null) return def;
    if (v is! bool) _bad(field, 'true or false');
    return v;
  }

  int integer(String field, int def, {int min = 0, int? max}) {
    final v = map[field];
    if (v == null) return def;
    if (v is! int || v < min || (max != null && v > max)) {
      _bad(field, max == null ? 'an integer >= $min' : 'an integer from $min to $max');
    }
    return v;
  }

  T enumValue<T extends Enum>(String field, List<T> values, T? def) {
    final v = map[field];
    if (v == null && def != null) return def;
    if (v is String) {
      for (final e in values) {
        if (e.name == v) return e;
      }
    }
    _bad(field, 'one of ${values.map((e) => e.name).join(', ')}');
  }
}

ConnectionBundle _parseConnection(Object? raw, int index) {
  if (raw is! Map<String, dynamic>) {
    throw ConnectionImportException('Connection #${index + 1} must be an object');
  }
  final nameHint = raw['name'];
  final where = nameHint is String && nameHint.isNotEmpty
      ? 'Connection #${index + 1} ("$nameHint")'
      : 'Connection #${index + 1}';
  final r = _Reader(raw, where);

  final name = r.reqString('name');
  final host = r.reqString('host');
  final protocol = r.enumValue('protocol', MqttProtocol.values, null);
  final clientId = r.string('clientId');
  final conn = ConnectionConfig(
    name: name,
    protocol: protocol,
    host: host,
    port: r.integer('port', protocol.defaultPort, min: 1, max: 65535),
    path: r.string('path') ?? '/mqtt',
    clientId: (clientId == null || clientId.isEmpty)
        ? ConnectionConfig.generateClientId()
        : clientId,
    username: r.string('username'),
    mqttVersion: r.enumValue('mqttVersion', MqttVersion.values, MqttVersion.v311),
    cleanSession: r.boolean('cleanSession', true),
    keepAlive: r.integer('keepAlive', 60),
    connectTimeout: r.integer('connectTimeout', 10),
    autoReconnect: r.boolean('autoReconnect', true),
    reconnectInterval: r.integer('reconnectInterval', 5),
    caCert: r.string('caCert'),
    clientCert: r.string('clientCert'),
    allowInvalidCert: r.boolean('allowInvalidCert', false),
    willTopic: r.string('willTopic'),
    willPayload: r.string('willPayload'),
    willQos: r.integer('willQos', 0, max: 2),
    willRetain: r.boolean('willRetain', false),
    mqtt5: _mqtt5(raw['mqtt5'], where, Mqtt5ConnectOptions.fromJson) ?? const Mqtt5ConnectOptions(),
  );

  final subsRaw = raw['subscriptions'];
  if (subsRaw != null && subsRaw is! List) {
    throw ConnectionImportException('$where: "subscriptions" must be a list');
  }
  final subs = <SubscriptionConfig>[];
  final list = (subsRaw as List?) ?? const [];
  for (var j = 0; j < list.length; j++) {
    subs.add(_parseSubscription(list[j], j, where));
  }
  return ConnectionBundle(conn, subs);
}

final _colorRe = RegExp(r'^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$');

SubscriptionConfig _parseSubscription(Object? raw, int index, String connWhere) {
  final where = '$connWhere, subscription #${index + 1}';
  if (raw is! Map<String, dynamic>) {
    throw ConnectionImportException('$where must be an object');
  }
  final r = _Reader(raw, where);
  final topic = r.reqString('topic');

  var color = subscriptionPalette.first;
  final c = raw['color'];
  if (c != null) {
    final m = c is String ? _colorRe.firstMatch(c) : null;
    if (m == null) r._bad('color', 'a string like #AARRGGBB or #RRGGBB');
    final hex = m.group(1)!;
    color = int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
  }
  return SubscriptionConfig(
    connectionId: 0,
    topic: topic,
    qos: r.integer('qos', 0, max: 2),
    color: color,
    alias: r.string('alias'),
    enabled: r.boolean('enabled', true),
    payloadFormat:
        r.enumValue('payloadFormat', PayloadFormat.values, PayloadFormat.auto),
    options: _mqtt5(raw['mqtt5'], where, SubscribeOptions.fromJson) ?? const SubscribeOptions(),
  );
}

/// Optional "mqtt5" object; unknown keys are ignored by the parsers.
T? _mqtt5<T>(Object? raw, String where, T Function(Map<String, Object?>) parse) {
  if (raw == null) return null;
  if (raw is! Map<String, dynamic>) throw ConnectionImportException('$where: "mqtt5" must be an object');
  try {
    return parse(raw);
  } catch (_) {
    throw ConnectionImportException('$where: "mqtt5" is not valid');
  }
}
