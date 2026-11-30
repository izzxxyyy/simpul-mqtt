import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/db/database_provider.dart';
import 'package:mqtt_client_app/core/files/file_access.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';
import 'package:mqtt_client_app/features/session/session_controller.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_config.dart';

/// Scripted gateway: each connect() takes the next queued outcome
/// (null = success, an exception = failure). Empty queue = success.
class FakeGateway implements MqttGateway {
  FakeGateway(this.hub);

  final FakeGatewayHub hub;
  final _lost = StreamController<MqttConnectException>.broadcast();
  bool connected = false;
  bool disconnectCalled = false;
  ConnectionConfig? config;

  @override
  Stream<MqttConnectException> get connectionLost => _lost.stream;

  /// CONNACK info this fake reports after connect (set by tests).
  ConnackInfo? connackInfo;

  @override
  ConnackInfo? get connack => connected ? connackInfo ?? hub.connack : null;

  /// The MQTT version the session asked for.
  MqttVersion? version;

  @override
  Future<void> connect(ConnectionConfig config) async {
    this.config = config;
    hub.connectCalls.add(config);
    final gate = hub.gate;
    if (gate != null) await gate.future;
    final outcome = hub.outcomes.isEmpty ? null : hub.outcomes.removeFirst();
    if (outcome != null) throw outcome;
    connected = true;
  }

  final _inbound = StreamController<MqttInbound>.broadcast();

  @override
  Stream<MqttInbound> get messages => _inbound.stream;

  /// Messages this client published, in order.
  final List<MqttInbound> published = [];

  @override
  Future<void> publish(String topic, Uint8List payload,
      {required int qos, required bool retain, MessageProperties? properties}) async {
    if (!connected) throw const MqttPublishException('Not connected');
    published.add(MqttInbound(topic: topic, payload: payload, qos: qos, retain: retain, properties: properties));
  }

  /// Simulates the broker delivering a message.
  void deliver(String topic, String payload,
          {int qos = 0, bool retain = false, MessageProperties? properties}) =>
      _inbound.add(MqttInbound(
          topic: topic,
          payload: Uint8List.fromList(payload.codeUnits),
          qos: qos,
          retain: retain,
          properties: properties));

  /// (topic, qos) per SUBSCRIBE, in order.
  final List<(String, int)> subscribeCalls = [];

  /// Options per SUBSCRIBE, in order.
  final List<SubscribeOptions> subscribeOptions = [];
  final List<String> unsubscribeCalls = [];

  /// Topics currently granted.
  final Set<String> subscribed = {};

  @override
  Future<void> subscribe(String topic, int qos, {SubscribeOptions options = const SubscribeOptions()}) async {
    subscribeCalls.add((topic, qos));
    subscribeOptions.add(options);
    final gate = hub.subscribeGate;
    if (gate != null) await gate.future;
    if (hub.rejectTopics.contains(topic)) throw MqttSubscribeException(topic);
    subscribed.add(topic);
  }

  @override
  Future<void> unsubscribe(String topic) async {
    unsubscribeCalls.add(topic);
    subscribed.remove(topic);
  }

  @override
  Future<void> disconnect() async {
    disconnectCalled = true;
    connected = false;
  }

  /// Simulates the broker dropping the connection.
  void dropConnection([MqttConnectException reason = const MqttConnectException(ConnectionErrorKind.lostConnection)]) {
    connected = false;
    _lost.add(reason);
  }
}

class FakeGatewayHub {
  final Queue<MqttConnectException?> outcomes = Queue();
  final List<FakeGateway> created = [];
  final List<ConnectionConfig> connectCalls = [];

  /// When set, connect() waits for it — lets tests act mid-connect.
  Completer<void>? gate;

  /// When set, subscribe() waits for it.
  Completer<void>? subscribeGate;

  /// Topics the fake broker refuses (SUBACK 0x80).
  final Set<String> rejectTopics = {};

  FakeGateway get last => created.last;

  /// CONNACK info every new fake reports (MQTT 5 tests).
  ConnackInfo? connack;

  MqttGateway create(MqttVersion version) {
    final g = FakeGateway(this)..version = version;
    created.add(g);
    return g;
  }
}

/// Records saves and returns queued files for open().
class FakeFileAccess implements FileAccess {
  final List<({String fileName, Uint8List bytes, String mimeType})> saved = [];
  final Queue<Uint8List?> toOpen = Queue();

  @override
  Future<String?> save({required String fileName, required Uint8List bytes, required String mimeType}) async {
    saved.add((fileName: fileName, bytes: bytes, mimeType: mimeType));
    return '/tmp/$fileName';
  }

  @override
  Future<Uint8List?> open() async => toOpen.isEmpty ? null : toOpen.removeFirst();
}

AppDatabase memoryDb() => AppDatabase(NativeDatabase.memory());

/// Overrides for an isolated app: in-memory DB and secrets, fake MQTT,
/// and near-instant reconnect delays.
List<Override> testOverrides({
  required AppDatabase db,
  required FakeGatewayHub hub,
  SecretStore? secrets,
  FileAccess? files,
}) =>
    [
      fileAccessProvider.overrideWithValue(files ?? FakeFileAccess()),
      appDatabaseProvider.overrideWithValue(db),
      secretStoreProvider.overrideWithValue(secrets ?? InMemorySecretStore()),
      mqttGatewayFactoryProvider.overrideWithValue(hub.create),
      reconnectDelayProvider.overrideWithValue((_, _) => const Duration(milliseconds: 10)),
    ];

ConnectionConfig sampleConnection({
  String name = 'Local',
  String host = 'localhost',
  bool autoReconnect = true,
  String? password,
}) =>
    ConnectionConfig(
      name: name,
      host: host,
      clientId: 'test_client',
      autoReconnect: autoReconnect,
      password: password,
    );

SubscriptionConfig sampleSubscription(
  int connectionId, {
  String topic = 'sensors/+/temp',
  int qos = 0,
  bool enabled = true,
  String? alias,
}) =>
    SubscriptionConfig(
      connectionId: connectionId,
      topic: topic,
      qos: qos,
      color: subscriptionPalette.first,
      enabled: enabled,
      alias: alias,
    );
