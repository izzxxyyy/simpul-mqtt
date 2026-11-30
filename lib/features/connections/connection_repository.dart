import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/database_provider.dart';
import '../../core/mqtt/mqtt5_types.dart';
import '../../core/secure/secret_store.dart';
import 'connection_config.dart';

/// CRUD for saved connections. Non-secret fields go to the database;
/// password and client key go to [SecretStore].
class ConnectionRepository {
  ConnectionRepository(this._db, this._secrets);

  final AppDatabase _db;
  final SecretStore _secrets;

  static String passwordKey(int id) => 'conn:$id:password';
  static String clientKeyKey(int id) => 'conn:$id:client_key';

  /// All connections, without secrets, in display order.
  Stream<List<ConnectionConfig>> watchAll() {
    final query = _db.select(_db.connections)
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder), (t) => OrderingTerm(expression: t.id)]);
    return query.watch().map((rows) => rows.map(_fromRow).toList());
  }

  Future<List<ConnectionConfig>> getAll() => watchAll().first;

  /// One connection, including its secrets. `null` if it no longer exists.
  Future<ConnectionConfig?> get(int id) async {
    final row = await (_db.select(_db.connections)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    return _fromRow(row).copyWith(
      password: _ref(await _secrets.read(passwordKey(id))),
      clientKey: _ref(await _secrets.read(clientKeyKey(id))),
    );
  }

  /// Saves a new connection and returns its id.
  Future<int> create(ConnectionConfig config) async {
    final maxOrder = await _maxSortOrder();
    final id = await _db.into(_db.connections).insert(
          _toCompanion(config).copyWith(sortOrder: Value(maxOrder + 1)),
        );
    await _writeSecrets(id, config);
    return id;
  }

  Future<void> update(ConnectionConfig config) async {
    final id = config.id!;
    await (_db.update(_db.connections)..where((t) => t.id.equals(id))).write(
      _toCompanion(config).copyWith(updatedAt: Value(DateTime.now())),
    );
    await _writeSecrets(id, config);
  }

  /// Deletes the connection; its subscriptions go with it (cascade).
  Future<void> delete(int id) async {
    await (_db.delete(_db.connections)..where((t) => t.id.equals(id))).go();
    await _secrets.delete(passwordKey(id));
    await _secrets.delete(clientKeyKey(id));
  }

  /// Copies a connection (secrets and subscriptions included) under a free
  /// name and a new client ID. Returns the new id.
  Future<int> duplicate(int id, {required String Function(String) copyName}) async {
    final source = await get(id);
    if (source == null) throw StateError('Connection $id not found');
    final names = (await getAll()).map((c) => c.name.toLowerCase()).toSet();
    var name = copyName(source.name);
    for (var n = 2; names.contains(name.toLowerCase()); n++) {
      name = '${copyName(source.name)} $n';
    }
    final newId = await create(source.copyWith(
      id: () => null,
      name: name,
      clientId: ConnectionConfig.generateClientId(),
    ));
    final subs = await (_db.select(_db.subscriptions)..where((t) => t.connectionId.equals(id))).get();
    await _db.batch((b) => b.insertAll(_db.subscriptions, [
          for (final r in subs) r.toCompanion(false).copyWith(id: const Value.absent(), connectionId: Value(newId)),
        ]));
    return newId;
  }

  Future<int> _maxSortOrder() async {
    final max = _db.connections.sortOrder.max();
    final row = await (_db.selectOnly(_db.connections)..addColumns([max])).getSingle();
    return row.read(max) ?? 0;
  }

  Future<void> _writeSecrets(int id, ConnectionConfig c) async {
    await _setOrDelete(passwordKey(id), c.password);
    await _setOrDelete(clientKeyKey(id), c.clientKey);
  }

  Future<void> _setOrDelete(String key, String? value) =>
      value == null || value.isEmpty ? _secrets.delete(key) : _secrets.write(key, value);

  static String? Function() _ref(String? v) => () => v;

  static ConnectionConfig _fromRow(ConnectionRow r) => ConnectionConfig(
        id: r.id,
        name: r.name,
        protocol: MqttProtocol.values.byName(r.protocol),
        host: r.host,
        port: r.port,
        path: r.path,
        clientId: r.clientId,
        username: r.username,
        mqttVersion: MqttVersion.values.byName(r.mqttVersion),
        cleanSession: r.cleanSession,
        keepAlive: r.keepAlive,
        connectTimeout: r.connectTimeout,
        autoReconnect: r.autoReconnect,
        reconnectInterval: r.reconnectInterval,
        caCert: r.caCert,
        clientCert: r.clientCert,
        allowInvalidCert: r.allowInvalidCert,
        willTopic: r.willTopic,
        willPayload: r.willPayload,
        willQos: r.willQos,
        willRetain: r.willRetain,
        mqtt5: Mqtt5ConnectOptions.decode(r.mqtt5Options),
      );

  static ConnectionsCompanion _toCompanion(ConnectionConfig c) =>
      ConnectionsCompanion.insert(
        name: c.name.trim(),
        protocol: c.protocol.name,
        host: c.host.trim(),
        port: c.port,
        path: Value(c.path),
        clientId: c.clientId.trim(),
        username: Value(c.username == null || c.username!.isEmpty ? null : c.username),
        mqttVersion: Value(c.mqttVersion.name),
        cleanSession: Value(c.cleanSession),
        keepAlive: Value(c.keepAlive),
        connectTimeout: Value(c.connectTimeout),
        autoReconnect: Value(c.autoReconnect),
        reconnectInterval: Value(c.reconnectInterval),
        caCert: Value(c.caCert),
        clientCert: Value(c.clientCert),
        allowInvalidCert: Value(c.allowInvalidCert),
        willTopic: Value(c.hasWill ? c.willTopic!.trim() : null),
        willPayload: Value(c.hasWill ? c.willPayload : null),
        willQos: Value(c.willQos),
        willRetain: Value(c.willRetain),
        mqtt5Options: Value(Mqtt5ConnectOptions.encode(c.mqtt5)),
      );
}

final connectionRepositoryProvider = Provider<ConnectionRepository>(
  (ref) => ConnectionRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(secretStoreProvider),
  ),
);

final connectionsProvider = StreamProvider<List<ConnectionConfig>>(
  (ref) => ref.watch(connectionRepositoryProvider).watchAll(),
);
