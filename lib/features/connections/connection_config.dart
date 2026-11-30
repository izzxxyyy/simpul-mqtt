import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/mqtt/mqtt5_types.dart';

enum MqttProtocol {
  mqtt(scheme: 'mqtt', defaultPort: 1883, isWebSocket: false, isSecure: false),
  mqtts(scheme: 'mqtts', defaultPort: 8883, isWebSocket: false, isSecure: true),
  ws(scheme: 'ws', defaultPort: 8083, isWebSocket: true, isSecure: false),
  wss(scheme: 'wss', defaultPort: 8084, isWebSocket: true, isSecure: true);

  const MqttProtocol({
    required this.scheme,
    required this.defaultPort,
    required this.isWebSocket,
    required this.isSecure,
  });

  final String scheme;
  final int defaultPort;
  final bool isWebSocket;
  final bool isSecure;
}

enum MqttVersion { v311, v5 }

/// A saved broker connection. Secrets ([password], [clientKey]) live in
/// secure storage, not in the database; they are filled in only when the
/// repository is asked for them.
@immutable
class ConnectionConfig {
  const ConnectionConfig({
    this.id,
    required this.name,
    this.protocol = MqttProtocol.mqtt,
    required this.host,
    this.port = 1883,
    this.path = '/mqtt',
    required this.clientId,
    this.username,
    this.password,
    this.mqttVersion = MqttVersion.v311,
    this.cleanSession = true,
    this.keepAlive = 60,
    this.connectTimeout = 10,
    this.autoReconnect = true,
    this.reconnectInterval = 5,
    this.caCert,
    this.clientCert,
    this.clientKey,
    this.allowInvalidCert = false,
    this.willTopic,
    this.willPayload,
    this.willQos = 0,
    this.willRetain = false,
    this.mqtt5 = const Mqtt5ConnectOptions(),
  });

  /// `null` until saved.
  final int? id;
  final String name;
  final MqttProtocol protocol;
  final String host;
  final int port;

  /// WebSocket path; ignored for TCP protocols.
  final String path;
  final String clientId;
  final String? username;
  final String? password;
  final MqttVersion mqttVersion;
  final bool cleanSession;

  /// Seconds.
  final int keepAlive;

  /// Seconds.
  final int connectTimeout;
  final bool autoReconnect;

  /// Seconds before the first reconnect attempt; later attempts back off.
  final int reconnectInterval;

  /// PEM text.
  final String? caCert;

  /// PEM text.
  final String? clientCert;

  /// PEM text; secret.
  final String? clientKey;
  final bool allowInvalidCert;

  /// Last Will: sent by the broker if this client drops without DISCONNECT.
  /// Off when [willTopic] is empty.
  final String? willTopic;

  /// UTF-8 text.
  final String? willPayload;
  final int willQos;
  final bool willRetain;

  /// CONNECT and Last Will properties; used only when [mqttVersion] is v5.
  final Mqtt5ConnectOptions mqtt5;

  bool get hasWill => willTopic != null && willTopic!.trim().isNotEmpty;

  String get url =>
      '${protocol.scheme}://$host:$port${protocol.isWebSocket ? path : ''}';

  bool get hasTlsFiles => caCert != null || clientCert != null;

  static String generateClientId([Random? random]) {
    final r = random ?? Random.secure();
    final hex = List.generate(8, (_) => r.nextInt(16).toRadixString(16)).join();
    return 'mqttclient_$hex';
  }

  ConnectionConfig copyWith({
    int? Function()? id,
    String? name,
    MqttProtocol? protocol,
    String? host,
    int? port,
    String? path,
    String? clientId,
    String? Function()? username,
    String? Function()? password,
    MqttVersion? mqttVersion,
    bool? cleanSession,
    int? keepAlive,
    int? connectTimeout,
    bool? autoReconnect,
    int? reconnectInterval,
    String? Function()? caCert,
    String? Function()? clientCert,
    String? Function()? clientKey,
    bool? allowInvalidCert,
    String? Function()? willTopic,
    String? Function()? willPayload,
    int? willQos,
    bool? willRetain,
    Mqtt5ConnectOptions? mqtt5,
  }) {
    return ConnectionConfig(
      id: id != null ? id() : this.id,
      name: name ?? this.name,
      protocol: protocol ?? this.protocol,
      host: host ?? this.host,
      port: port ?? this.port,
      path: path ?? this.path,
      clientId: clientId ?? this.clientId,
      username: username != null ? username() : this.username,
      password: password != null ? password() : this.password,
      mqttVersion: mqttVersion ?? this.mqttVersion,
      cleanSession: cleanSession ?? this.cleanSession,
      keepAlive: keepAlive ?? this.keepAlive,
      connectTimeout: connectTimeout ?? this.connectTimeout,
      autoReconnect: autoReconnect ?? this.autoReconnect,
      reconnectInterval: reconnectInterval ?? this.reconnectInterval,
      caCert: caCert != null ? caCert() : this.caCert,
      clientCert: clientCert != null ? clientCert() : this.clientCert,
      clientKey: clientKey != null ? clientKey() : this.clientKey,
      allowInvalidCert: allowInvalidCert ?? this.allowInvalidCert,
      willTopic: willTopic != null ? willTopic() : this.willTopic,
      willPayload: willPayload != null ? willPayload() : this.willPayload,
      willQos: willQos ?? this.willQos,
      willRetain: willRetain ?? this.willRetain,
      mqtt5: mqtt5 ?? this.mqtt5,
    );
  }

  List<Object?> get _props => [
        id, name, protocol, host, port, path, clientId, username, password,
        mqttVersion, cleanSession, keepAlive, connectTimeout, autoReconnect,
        reconnectInterval, caCert, clientCert, clientKey, allowInvalidCert,
        willTopic, willPayload, willQos, willRetain, mqtt5,
      ];

  @override
  bool operator ==(Object other) =>
      other is ConnectionConfig && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}
