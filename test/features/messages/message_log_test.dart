import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/messages/message_log.dart';
import 'package:mqtt_client_app/features/messages/message_repository.dart';
import 'package:mqtt_client_app/features/session/session_controller.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_config.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeGatewayHub hub;
  late ProviderContainer container;
  late int conn;

  MessageLog log() => container.read(messageLogProvider.notifier);
  Future<List<StoredMessage>> stored() async {
    await log().flush();
    return container.read(messageRepositoryProvider).watch(MessageQuery(conn)).first;
  }

  Future<void> publish(String topic, String payload,
          {PayloadFormat format = PayloadFormat.text, int qos = 0, bool retain = false, int? connection}) =>
      log().publish(
        connectionId: connection ?? conn,
        topic: topic,
        payload: payload,
        format: format,
        qos: qos,
        retain: retain,
      );

  setUp(() async {
    db = memoryDb();
    hub = FakeGatewayHub();
    container = ProviderContainer(overrides: testOverrides(db: db, hub: hub));
    container.listen(messageLogProvider, (_, _) {}); // keep alive, as the app does
    conn = await container.read(connectionRepositoryProvider).create(sampleConnection());
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('incoming messages are recorded', () async {
    await container.read(sessionControllerProvider.notifier).connect(conn);
    hub.last.deliver('sensors/1', '21.5', qos: 1, retain: true);
    hub.last.deliver('sensors/2', '19.0');
    await Future<void>.delayed(Duration.zero);
    final list = await stored();
    expect(list.map((m) => (m.topic, utf8.decode(m.payload), m.qos, m.retain, m.outgoing)), [
      ('sensors/1', '21.5', 1, true, false),
      ('sensors/2', '19.0', 0, false, false),
    ]);
  });

  test('messages are written in batches, not one by one', () async {
    await container.read(sessionControllerProvider.notifier).connect(conn);
    for (var i = 0; i < 50; i++) {
      hub.last.deliver('t', '$i');
    }
    await Future<void>.delayed(Duration.zero);
    // Nothing written yet: the batch waits for the flush interval.
    expect(await container.read(messageRepositoryProvider).watch(MessageQuery(conn)).first, isEmpty);
    await Future<void>.delayed(MessageLog.flushInterval * 2);
    expect(await container.read(messageRepositoryProvider).watch(MessageQuery(conn)).first, hasLength(50));
  });

  test('publish sends to the broker and records an outgoing message', () async {
    await container.read(sessionControllerProvider.notifier).connect(conn);
    await publish('cmd/light', '{"on":true}', format: PayloadFormat.json, qos: 1, retain: true);
    final sent = hub.last.published.single;
    expect((sent.topic, utf8.decode(sent.payload), sent.qos, sent.retain), ('cmd/light', '{"on":true}', 1, true));
    final list = await stored();
    expect(list.single.outgoing, isTrue);
    expect(list.single.topic, 'cmd/light');
  });

  test('hex payloads are encoded before sending', () async {
    await container.read(sessionControllerProvider.notifier).connect(conn);
    await publish('bin', '48 69', format: PayloadFormat.hex);
    expect(hub.last.published.single.payload, [0x48, 0x69]);
  });

  test('publish refuses: offline, wildcard topic, bad hex', () async {
    await expectLater(publish('a', 'x'), throwsA(isA<PublishException>()
        .having((e) => e.error, 'error', PublishError.notConnected)));

    await container.read(sessionControllerProvider.notifier).connect(conn);
    await expectLater(publish('a/+', 'x'), throwsA(isA<PublishException>()
        .having((e) => e.error, 'error', PublishError.topic)));
    await expectLater(publish('a', 'zz', format: PayloadFormat.hex), throwsA(isA<PublishException>()
        .having((e) => e.error, 'error', PublishError.payload)));
    expect(hub.last.published, isEmpty);
    expect(await stored(), isEmpty);
  });

  test('messages after a disconnect are not recorded', () async {
    await container.read(sessionControllerProvider.notifier).connect(conn);
    final gw = hub.last;
    await container.read(sessionControllerProvider.notifier).disconnect();
    gw.deliver('late', 'x');
    await Future<void>.delayed(MessageLog.flushInterval * 2);
    expect(await stored(), isEmpty);
  });

  test('clear waits for pending writes, then deletes', () async {
    await container.read(sessionControllerProvider.notifier).connect(conn);
    hub.last.deliver('a', '1');
    await Future<void>.delayed(Duration.zero);
    await log().clear(MessageQuery(conn));
    expect(await stored(), isEmpty);
  });
}
