import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/messages/message_repository.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late ConnectionRepository connections;
  late MessageRepository repo;
  late int conn;

  NewMessage msg(String topic, [String payload = 'x', int? connection]) => NewMessage(
        connectionId: connection ?? conn,
        topic: topic,
        payload: utf8.encode(payload),
        qos: 1,
        retain: false,
        outgoing: false,
        time: DateTime.fromMillisecondsSinceEpoch(1700000000123),
      );

  Future<List<String>> topics([String? filter]) async =>
      (await repo.watch(MessageQuery(conn, filter)).first).map((m) => m.topic).toList();

  setUp(() async {
    db = memoryDb();
    connections = ConnectionRepository(db, InMemorySecretStore());
    repo = MessageRepository(db);
    conn = await connections.create(sampleConnection());
  });
  tearDown(() => db.close());

  test('stores and reads back messages oldest first, keeping milliseconds', () async {
    await repo.insertAll([msg('a', 'one'), msg('b', 'two')], limit: 100);
    final list = await repo.watch(MessageQuery(conn)).first;
    expect(list.map((m) => m.topic), ['a', 'b']);
    expect(utf8.decode(list.first.payload), 'one');
    expect(list.first.qos, 1);
    expect(list.first.time.millisecondsSinceEpoch, 1700000000123);
  });

  test('history is trimmed to the limit, oldest first', () async {
    await repo.insertAll([for (var i = 0; i < 5; i++) msg('t/$i')], limit: 3);
    await repo.insertAll([msg('t/5')], limit: 3);
    expect(await topics(), ['t/3', 't/4', 't/5']);
  });

  test('the limit is per connection', () async {
    final other = await connections.create(sampleConnection(name: 'Other'));
    await repo.insertAll([msg('mine'), msg('theirs', 'x', other), msg('theirs2', 'x', other)], limit: 1);
    expect(await topics(), ['mine']);
  });

  test('a subscription filter shows only matching topics', () async {
    await repo.insertAll([
      msg('home'),
      msg('home/kitchen/temp'),
      msg('home/garden/temp'),
      msg('home/kitchen/humidity'),
      msg('office/temp'),
      msg(r'$SYS/uptime'),
    ], limit: 100);
    expect(await topics('home/+/temp'), ['home/kitchen/temp', 'home/garden/temp']);
    expect(await topics('home/#'), ['home', 'home/kitchen/temp', 'home/garden/temp', 'home/kitchen/humidity']);
    expect(await topics('#'), hasLength(5)); // not $SYS
    expect(await topics('+/temp'), ['office/temp']);
    expect(await topics('office/temp'), ['office/temp']);
  });

  test('clear removes everything, or only what the filter matches', () async {
    await repo.insertAll([msg('a/1'), msg('a/2'), msg('b/1')], limit: 100);
    await repo.clear(MessageQuery(conn, 'a/+'));
    expect(await topics(), ['b/1']);
    await repo.clear(MessageQuery(conn));
    expect(await topics(), isEmpty);
  });

  test('deleting the connection deletes its messages', () async {
    await repo.insertAll([msg('a')], limit: 100);
    await connections.delete(conn);
    expect(await topics(), isEmpty);
  });

  test('topic counts feed the subscription badges', () async {
    await repo.insertAll([msg('home/a/temp'), msg('home/a/temp'), msg('home/b/temp'), msg('other')], limit: 100);
    final counts = await repo.watchTopicCounts(conn).first;
    expect(counts, {'home/a/temp': 2, 'home/b/temp': 1, 'other': 1});
    expect(countMatching(counts, null), 4);
    expect(countMatching(counts, 'home/+/temp'), 3);
    expect(countMatching(counts, 'home/#'), 3);
    expect(countMatching(counts, 'nothing'), 0);
  });
}
