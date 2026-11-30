import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/database_provider.dart';
import '../../core/mqtt/mqtt5_types.dart';
import 'subscription_config.dart';

/// CRUD for a connection's subscriptions. Rows go when their connection is
/// deleted (foreign-key cascade).
class SubscriptionRepository {
  SubscriptionRepository(this._db);

  final AppDatabase _db;

  Stream<List<SubscriptionConfig>> watchFor(int connectionId) {
    final query = _db.select(_db.subscriptions)
      ..where((t) => t.connectionId.equals(connectionId))
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder), (t) => OrderingTerm(expression: t.id)]);
    return query.watch().map((rows) => rows.map(fromRow).toList());
  }

  Future<List<SubscriptionConfig>> getFor(int connectionId) => watchFor(connectionId).first;

  /// Saves a new subscription at the end of its connection's list.
  Future<int> create(SubscriptionConfig s) async {
    final max = _db.subscriptions.sortOrder.max();
    final row = await (_db.selectOnly(_db.subscriptions)
          ..addColumns([max])
          ..where(_db.subscriptions.connectionId.equals(s.connectionId)))
        .getSingle();
    return _db.into(_db.subscriptions).insert(
          toCompanion(s).copyWith(sortOrder: Value((row.read(max) ?? 0) + 1)),
        );
  }

  Future<void> update(SubscriptionConfig s) =>
      (_db.update(_db.subscriptions)..where((t) => t.id.equals(s.id!))).write(toCompanion(s));

  Future<void> setEnabled(int id, bool enabled) =>
      (_db.update(_db.subscriptions)..where((t) => t.id.equals(id)))
          .write(SubscriptionsCompanion(enabled: Value(enabled)));

  Future<void> delete(int id) =>
      (_db.delete(_db.subscriptions)..where((t) => t.id.equals(id))).go();

  static SubscriptionConfig fromRow(SubscriptionRow r) => SubscriptionConfig(
        id: r.id,
        connectionId: r.connectionId,
        topic: r.topic,
        qos: r.qos,
        color: r.color,
        alias: r.alias,
        enabled: r.enabled,
        payloadFormat: PayloadFormat.values.asNameMap()[r.payloadFormat] ?? PayloadFormat.auto,
        options: SubscribeOptions.decode(r.mqtt5Options),
      );

  static SubscriptionsCompanion toCompanion(SubscriptionConfig s) => SubscriptionsCompanion.insert(
        connectionId: s.connectionId,
        topic: s.topic,
        qos: Value(s.qos),
        color: s.color,
        alias: Value(s.hasAlias ? s.alias!.trim() : null),
        enabled: Value(s.enabled),
        payloadFormat: Value(s.payloadFormat.name),
        mqtt5Options: Value(SubscribeOptions.encode(s.options)),
      );
}

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => SubscriptionRepository(ref.watch(appDatabaseProvider)),
);

final subscriptionsProvider = StreamProvider.family<List<SubscriptionConfig>, int>(
  (ref, connectionId) => ref.watch(subscriptionRepositoryProvider).watchFor(connectionId),
);

/// The subscription whose messages are shown; `null` = all messages.
final selectedSubscriptionIdProvider =
    NotifierProvider<SelectedSubscription, int?>(SelectedSubscription.new);

class SelectedSubscription extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
}
