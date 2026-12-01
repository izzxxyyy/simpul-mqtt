import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/database_provider.dart';
import '../../core/mqtt/mqtt5_types.dart';
import 'topic_match.dart';

/// A message in the history, received or sent.
@immutable
class StoredMessage {
  const StoredMessage({
    required this.id,
    required this.connectionId,
    required this.topic,
    required this.payload,
    required this.qos,
    required this.retain,
    required this.outgoing,
    required this.time,
    this.properties,
  });

  final int id;
  final int connectionId;
  final String topic;
  final Uint8List payload;
  final int qos;
  final bool retain;
  final bool outgoing;
  final DateTime time;

  /// MQTT 5 properties, if the message had any.
  final MessageProperties? properties;
}

/// A message waiting to be written.
@immutable
class NewMessage {
  const NewMessage({
    required this.connectionId,
    required this.topic,
    required this.payload,
    required this.qos,
    required this.retain,
    required this.outgoing,
    required this.time,
    this.properties,
  });

  final int connectionId;
  final String topic;
  final Uint8List payload;
  final int qos;
  final bool retain;
  final bool outgoing;
  final DateTime time;
  final MessageProperties? properties;
}

/// Which messages a list shows.
@immutable
class MessageQuery {
  const MessageQuery(this.connectionId, [this.filter]);

  final int connectionId;

  /// A subscription's topic filter; `null` = every message of the connection.
  final String? filter;

  @override
  bool operator ==(Object other) =>
      other is MessageQuery && other.connectionId == connectionId && other.filter == filter;

  @override
  int get hashCode => Object.hash(connectionId, filter);
}

class MessageRepository {
  MessageRepository(this._db);

  final AppDatabase _db;

  /// Most messages a list shows; the rest stay in the database.
  static const shownLimit = 2000;

  /// Rows scanned for a filtered list (pre-filtered by the filter's prefix).
  static const _scanLimit = 20000;

  /// Newest [shownLimit] messages for [query], oldest first. Re-emits on
  /// every write to the table.
  Stream<List<StoredMessage>> watch(MessageQuery query) {
    final filter = query.filter;
    final select = _db.select(_db.messages)
      ..where((t) => _matchesPrefix(t, query))
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(filter == null ? shownLimit : _scanLimit);
    return select.watch().map((rows) {
      final out = <StoredMessage>[];
      for (final r in rows) {
        if (filter != null && !topicMatches(filter, r.topic)) continue;
        out.add(_fromRow(r));
        if (out.length == shownLimit) break;
      }
      return out.reversed.toList();
    });
  }

  /// Every message of [query], oldest first, uncapped (for export).
  Future<List<StoredMessage>> fetchAll(MessageQuery query) async {
    final filter = query.filter;
    final rows = await (_db.select(_db.messages)
          ..where((t) => _matchesPrefix(t, query))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return [
      for (final r in rows)
        if (filter == null || topicMatches(filter, r.topic)) _fromRow(r),
    ];
  }

  /// Latest distinct (topic, payload) pairs sent on [connectionId], newest
  /// first, for picking a payload again.
  Future<List<StoredMessage>> recentOutgoing(int connectionId, {int max = 20}) async {
    final rows = await (_db.select(_db.messages)
          ..where((t) => t.connectionId.equals(connectionId) & t.outgoing.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.id)])
          ..limit(500))
        .get();
    final seen = <String>{};
    final out = <StoredMessage>[];
    for (final r in rows) {
      if (!seen.add('${r.topic}\u0000${base64Encode(r.payload)}')) continue;
      out.add(_fromRow(r));
      if (out.length == max) break;
    }
    return out;
  }

  /// Message count per topic of [connectionId]; subscription badges sum
  /// the topics their filter matches.
  Stream<Map<String, int>> watchTopicCounts(int connectionId) {
    final count = _db.messages.id.count();
    final q = _db.selectOnly(_db.messages)
      ..addColumns([_db.messages.topic, count])
      ..where(_db.messages.connectionId.equals(connectionId))
      ..groupBy([_db.messages.topic]);
    return q.watch().map((rows) => {
          for (final r in rows) r.read(_db.messages.topic)!: r.read(count) ?? 0,
        });
  }

  /// How many messages [query] covers in the database (not capped).
  Stream<int> watchCount(int connectionId) {
    final count = _db.messages.id.count();
    final q = _db.selectOnly(_db.messages)
      ..addColumns([count])
      ..where(_db.messages.connectionId.equals(connectionId));
    return q.watchSingle().map((r) => r.read(count) ?? 0);
  }

  /// Writes [messages] and trims each touched connection to [limit].
  Future<void> insertAll(List<NewMessage> messages, {required int limit}) async {
    if (messages.isEmpty) return;
    await _db.transaction(() async {
      await _db.batch((b) => b.insertAll(_db.messages, [
            for (final m in messages)
              MessagesCompanion.insert(
                connectionId: m.connectionId,
                topic: m.topic,
                payload: m.payload,
                qos: Value(m.qos),
                retain: Value(m.retain),
                outgoing: Value(m.outgoing),
                timestamp: m.time.millisecondsSinceEpoch,
                properties: Value(MessageProperties.encode(m.properties)),
              ),
          ]));
      for (final id in messages.map((m) => m.connectionId).toSet()) {
        await _trim(id, limit);
      }
    });
  }

  /// Deletes the messages of [query]: all of the connection, or only those
  /// matching the filter.
  Future<void> clear(MessageQuery query) async {
    final filter = query.filter;
    if (filter == null) {
      await (_db.delete(_db.messages)..where((t) => t.connectionId.equals(query.connectionId))).go();
      return;
    }
    final rows = await (_db.selectOnly(_db.messages)
          ..addColumns([_db.messages.id, _db.messages.topic])
          ..where(_matchesPrefix(_db.messages, query)))
        .get();
    final ids = [
      for (final r in rows)
        if (topicMatches(filter, r.read(_db.messages.topic)!)) r.read(_db.messages.id)!,
    ];
    await _db.transaction(() async {
      for (var i = 0; i < ids.length; i += 500) {
        final chunk = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
        await (_db.delete(_db.messages)..where((t) => t.id.isIn(chunk))).go();
      }
    });
  }

  /// Keeps the newest [limit] messages of [connectionId].
  Future<void> _trim(int connectionId, int limit) => _db.customStatement(
        'DELETE FROM messages WHERE connection_id = ? AND id <= ('
        'SELECT id FROM messages WHERE connection_id = ? ORDER BY id DESC LIMIT 1 OFFSET ?)',
        [connectionId, connectionId, limit],
      );

  /// Connection match plus a cheap prefix test; wildcards are checked in Dart.
  Expression<bool> _matchesPrefix($MessagesTable t, MessageQuery query) {
    final byConnection = t.connectionId.equals(query.connectionId);
    var prefix = query.filter == null ? '' : filterPrefix(query.filter!);
    // 'a/#' also matches 'a' itself, so drop the trailing separator.
    if (prefix.endsWith('/')) prefix = prefix.substring(0, prefix.length - 1);
    if (prefix.isEmpty) return byConnection;
    // substr counts characters (code points) in SQLite.
    return byConnection & t.topic.substr(1, prefix.runes.length).equals(prefix);
  }

  static StoredMessage _fromRow(MessageRow r) => StoredMessage(
        id: r.id,
        connectionId: r.connectionId,
        topic: r.topic,
        payload: r.payload,
        qos: r.qos,
        retain: r.retain,
        outgoing: r.outgoing,
        time: DateTime.fromMillisecondsSinceEpoch(r.timestamp),
        properties: MessageProperties.decode(r.properties),
      );
}

final messageRepositoryProvider = Provider<MessageRepository>(
  (ref) => MessageRepository(ref.watch(appDatabaseProvider)),
);

final messagesProvider = StreamProvider.family<List<StoredMessage>, MessageQuery>(
  (ref, query) => ref.watch(messageRepositoryProvider).watch(query),
);

final messageCountProvider = StreamProvider.family<int, int>(
  (ref, connectionId) => ref.watch(messageRepositoryProvider).watchCount(connectionId),
);

final topicCountsProvider = StreamProvider.family<Map<String, int>, int>(
  (ref, connectionId) => ref.watch(messageRepositoryProvider).watchTopicCounts(connectionId),
);

/// Messages of [counts] whose topic matches [filter] (`null` = all).
int countMatching(Map<String, int> counts, String? filter) {
  var total = 0;
  counts.forEach((topic, n) {
    if (filter == null || topicMatches(filter, topic)) total += n;
  });
  return total;
}
