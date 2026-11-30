import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_config.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_repository.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late ConnectionRepository connections;
  late SubscriptionRepository subs;

  setUp(() {
    db = memoryDb();
    connections = ConnectionRepository(db, InMemorySecretStore());
    subs = SubscriptionRepository(db);
  });
  tearDown(() => db.close());

  test('create, read back, update, toggle and delete', () async {
    final conn = await connections.create(sampleConnection());
    final id = await subs.create(sampleSubscription(conn, topic: 'a/#', qos: 1, alias: '  Alpha '));

    var list = await subs.getFor(conn);
    expect(list.single.id, id);
    expect(list.single.topic, 'a/#');
    expect(list.single.qos, 1);
    expect(list.single.alias, 'Alpha');
    expect(list.single.payloadFormat, PayloadFormat.auto);

    await subs.update(list.single.copyWith(qos: 2, payloadFormat: PayloadFormat.json, alias: () => null));
    await subs.setEnabled(id, false);
    list = await subs.getFor(conn);
    expect(list.single.qos, 2);
    expect(list.single.payloadFormat, PayloadFormat.json);
    expect(list.single.alias, isNull);
    expect(list.single.enabled, isFalse);

    await subs.delete(id);
    expect(await subs.getFor(conn), isEmpty);
  });

  test('lists keep insertion order per connection', () async {
    final a = await connections.create(sampleConnection(name: 'A'));
    final b = await connections.create(sampleConnection(name: 'B'));
    await subs.create(sampleSubscription(a, topic: 'one'));
    await subs.create(sampleSubscription(b, topic: 'other'));
    await subs.create(sampleSubscription(a, topic: 'two'));
    expect((await subs.getFor(a)).map((s) => s.topic), ['one', 'two']);
    expect((await subs.getFor(b)).map((s) => s.topic), ['other']);
  });

  test('the database refuses the same topic twice in one connection', () async {
    final conn = await connections.create(sampleConnection());
    await subs.create(sampleSubscription(conn, topic: 'dup'));
    expect(subs.create(sampleSubscription(conn, topic: 'dup')), throwsA(anything));
  });

  test('deleting a connection deletes its subscriptions', () async {
    final keep = await connections.create(sampleConnection(name: 'Keep'));
    final gone = await connections.create(sampleConnection(name: 'Gone'));
    await subs.create(sampleSubscription(keep, topic: 'k'));
    await subs.create(sampleSubscription(gone, topic: 'g'));
    await connections.delete(gone);
    expect(await subs.getFor(gone), isEmpty);
    expect((await subs.getFor(keep)).single.topic, 'k');
  });

  test('duplicating a connection copies its subscriptions', () async {
    final src = await connections.create(sampleConnection(name: 'Src'));
    await subs.create(sampleSubscription(src, topic: 'x', qos: 2, alias: 'X'));
    await subs.create(sampleSubscription(src, topic: 'y', enabled: false));
    final copy = await connections.duplicate(src, copyName: (n) => '$n (copy)');
    final copied = await subs.getFor(copy);
    expect(copied.map((s) => (s.topic, s.qos, s.alias, s.enabled)), [
      ('x', 2, 'X', true),
      ('y', 0, null, false),
    ]);
    expect((await subs.getFor(src)), hasLength(2));
  });
}
