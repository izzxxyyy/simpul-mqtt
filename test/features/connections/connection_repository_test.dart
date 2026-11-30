import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_config.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late InMemorySecretStore secrets;
  late ConnectionRepository repo;

  setUp(() {
    db = memoryDb();
    secrets = InMemorySecretStore();
    repo = ConnectionRepository(db, secrets);
  });
  tearDown(() => db.close());

  const full = ConnectionConfig(
    name: 'Prod',
    protocol: MqttProtocol.wss,
    host: 'broker.example.com',
    port: 8084,
    path: '/ws',
    clientId: 'abc',
    username: 'alice',
    password: 's3cret',
    cleanSession: false,
    keepAlive: 30,
    connectTimeout: 7,
    autoReconnect: false,
    reconnectInterval: 9,
    caCert: '-----BEGIN CERTIFICATE-----ca',
    clientCert: '-----BEGIN CERTIFICATE-----cl',
    clientKey: '-----BEGIN PRIVATE KEY-----k',
    allowInvalidCert: true,
    willTopic: 'clients/abc/status',
    willPayload: 'offline',
    willQos: 1,
    willRetain: true,
  );

  test('round-trips every field, secrets included', () async {
    final id = await repo.create(full);
    expect(await repo.get(id), full.copyWith(id: () => id));
  });

  test('password and client key are kept out of the database', () async {
    final id = await repo.create(full);
    expect(secrets.values[ConnectionRepository.passwordKey(id)], 's3cret');
    expect(secrets.values[ConnectionRepository.clientKeyKey(id)], startsWith('-----BEGIN PRIVATE'));

    final listed = (await repo.getAll()).single;
    expect(listed.password, isNull);
    expect(listed.clientKey, isNull);
    final dump = (await db.select(db.connections).get()).single.toString();
    expect(dump, isNot(contains('s3cret')));
    expect(dump, isNot(contains('PRIVATE KEY')));
  });

  test('clearing the password removes the stored secret', () async {
    final id = await repo.create(full);
    await repo.update((await repo.get(id))!.copyWith(password: () => null));
    expect(secrets.values.containsKey(ConnectionRepository.passwordKey(id)), isFalse);
    expect((await repo.get(id))!.password, isNull);
  });

  test('delete removes the row and its secrets', () async {
    final id = await repo.create(full);
    await repo.delete(id);
    expect(await repo.get(id), isNull);
    expect(secrets.values, isEmpty);
  });

  test('list keeps creation order', () async {
    await repo.create(full.copyWith(name: 'B'));
    await repo.create(full.copyWith(name: 'A'));
    expect((await repo.getAll()).map((c) => c.name), ['B', 'A']);
  });

  test('duplicate copies settings and secrets under a free name', () async {
    final id = await repo.create(full);
    String copy(String n) => '$n (copy)';
    final id2 = await repo.duplicate(id, copyName: copy);
    final id3 = await repo.duplicate(id, copyName: copy);

    final dup = (await repo.get(id2))!;
    expect(dup.name, 'Prod (copy)');
    expect(dup.password, 's3cret');
    expect(dup.host, full.host);
    expect(dup.clientId, isNot(full.clientId));
    expect((await repo.get(id3))!.name, 'Prod (copy) 2');
  });
}
