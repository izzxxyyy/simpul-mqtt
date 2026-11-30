import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Key–value store for app-wide settings (theme, language, limits).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Saved broker connections. Password and client key are kept in secure
/// storage (`conn:<id>:password`, `conn:<id>:client_key`), never here.
@DataClassName('ConnectionRow')
class Connections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get protocol => text()();
  TextColumn get host => text()();
  IntColumn get port => integer()();
  TextColumn get path => text().withDefault(const Constant('/mqtt'))();
  TextColumn get clientId => text()();
  TextColumn get username => text().nullable()();
  TextColumn get mqttVersion => text().withDefault(const Constant('v311'))();
  BoolColumn get cleanSession => boolean().withDefault(const Constant(true))();
  IntColumn get keepAlive => integer().withDefault(const Constant(60))();
  IntColumn get connectTimeout => integer().withDefault(const Constant(10))();
  BoolColumn get autoReconnect => boolean().withDefault(const Constant(true))();
  IntColumn get reconnectInterval => integer().withDefault(const Constant(5))();
  TextColumn get caCert => text().nullable()();
  TextColumn get clientCert => text().nullable()();
  BoolColumn get allowInvalidCert =>
      boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  // Last Will (schema 5). Empty topic = no will.
  TextColumn get willTopic => text().nullable()();
  TextColumn get willPayload => text().nullable()();
  IntColumn get willQos => integer().withDefault(const Constant(0))();
  BoolColumn get willRetain => boolean().withDefault(const Constant(false))();

  /// MQTT 5 CONNECT/will properties as JSON (schema 6).
  TextColumn get mqtt5Options => text().nullable()();
}

/// Topic filters per connection. Deleting a connection deletes these too.
@DataClassName('SubscriptionRow')
class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get connectionId =>
      integer().references(Connections, #id, onDelete: KeyAction.cascade)();
  TextColumn get topic => text()();
  IntColumn get qos => integer().withDefault(const Constant(0))();

  /// ARGB colour.
  IntColumn get color => integer()();
  TextColumn get alias => text().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get payloadFormat => text().withDefault(const Constant('auto'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// MQTT 5 subscribe options as JSON; null = defaults (schema 6).
  TextColumn get mqtt5Options => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {connectionId, topic},
      ];
}

/// Message history per connection, oldest first by [id]. Trimmed to the
/// history limit; deleted with its connection.
@DataClassName('MessageRow')
@TableIndex(name: 'messages_by_connection', columns: {#connectionId, #id})
class Messages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get connectionId =>
      integer().references(Connections, #id, onDelete: KeyAction.cascade)();
  TextColumn get topic => text()();
  BlobColumn get payload => blob()();
  IntColumn get qos => integer().withDefault(const Constant(0))();
  BoolColumn get retain => boolean().withDefault(const Constant(false))();
  BoolColumn get outgoing => boolean().withDefault(const Constant(false))();

  /// Milliseconds since epoch (Drift's DateTime column keeps only seconds).
  IntColumn get timestamp => integer()();

  /// MQTT 5 PUBLISH properties as JSON; null when there were none (schema 6).
  TextColumn get properties => text().nullable()();
}

@DriftDatabase(tables: [Settings, Connections, Subscriptions, Messages])
class AppDatabase extends _$AppDatabase {
  /// Pass an [executor] in tests (e.g. `NativeDatabase.memory()`).
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'mqtt_client'));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(connections);
          if (from < 3) await m.createTable(subscriptions);
          if (from < 4) {
            await m.createTable(messages);
            await m.createIndex(messagesByConnection);
          }
          if (from >= 2 && from < 5) {
            await m.addColumn(connections, connections.willTopic);
            await m.addColumn(connections, connections.willPayload);
            await m.addColumn(connections, connections.willQos);
            await m.addColumn(connections, connections.willRetain);
          }
          if (from >= 2 && from < 6) await m.addColumn(connections, connections.mqtt5Options);
          if (from >= 3 && from < 6) await m.addColumn(subscriptions, subscriptions.mqtt5Options);
          if (from >= 4 && from < 6) await m.addColumn(messages, messages.properties);
        },
        // SQLite leaves foreign keys off unless asked; the cascade needs them.
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}
