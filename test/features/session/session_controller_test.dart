import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/session/session_controller.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeGatewayHub hub;
  late ProviderContainer container;
  late List<ConnectionStatus> history;

  SessionController session() => container.read(sessionControllerProvider.notifier);
  SessionState state() => container.read(sessionControllerProvider);
  Future<int> save({String name = 'Local', bool autoReconnect = true, String? password}) =>
      container.read(connectionRepositoryProvider).create(
          sampleConnection(name: name, autoReconnect: autoReconnect, password: password));

  /// Waits until the session reaches [status] (or fails after 2 s).
  Future<void> until(ConnectionStatus status) async {
    final deadline = DateTime.now().add(const Duration(seconds: 2));
    while (state().status != status) {
      if (DateTime.now().isAfter(deadline)) {
        fail('Timed out waiting for $status; still ${state().status}');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  setUp(() {
    db = memoryDb();
    hub = FakeGatewayHub();
    container = ProviderContainer(overrides: testOverrides(db: db, hub: hub));
    history = [];
    container.listen(sessionControllerProvider, (_, next) => history.add(next.status));
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('connect succeeds and passes the stored password to the gateway', () async {
    final id = await save(password: 'pw');
    await session().connect(id);
    expect(state().status, ConnectionStatus.connected);
    expect(state().connectionId, id);
    expect(hub.connectCalls.single.password, 'pw');
  });

  test('a failed connect reports the error kind', () async {
    final id = await save();
    hub.outcomes.add(const MqttConnectException(ConnectionErrorKind.authFailed));
    await session().connect(id);
    expect(state().status, ConnectionStatus.error);
    expect(state().error!.kind, ConnectionErrorKind.authFailed);
  });

  test('disconnect closes the gateway', () async {
    final id = await save();
    await session().connect(id);
    await session().disconnect();
    expect(state().status, ConnectionStatus.disconnected);
    expect(hub.last.disconnectCalled, isTrue);
  });

  test('only one connection is active: connecting to B closes A', () async {
    final a = await save(name: 'A');
    final b = await save(name: 'B');
    await session().connect(a);
    final gatewayA = hub.last;
    await session().connect(b);
    expect(gatewayA.disconnectCalled, isTrue);
    expect(state().connectionId, b);
    expect(state().status, ConnectionStatus.connected);
  });

  test('a dropped connection reconnects automatically', () async {
    final id = await save();
    await session().connect(id);
    history.clear();
    hub.last.dropConnection();
    await until(ConnectionStatus.reconnecting);
    expect(state().error!.kind, ConnectionErrorKind.lostConnection);
    await until(ConnectionStatus.connected);
    expect(history, [ConnectionStatus.reconnecting, ConnectionStatus.connected]);
    expect(hub.created, hasLength(2));
  });

  test('reconnect keeps retrying and counts attempts', () async {
    final id = await save();
    await session().connect(id);
    hub.outcomes.addAll(const [
      MqttConnectException(ConnectionErrorKind.connectionRefused),
      MqttConnectException(ConnectionErrorKind.connectionRefused),
    ]);
    hub.last.dropConnection();
    await until(ConnectionStatus.reconnecting);
    await until(ConnectionStatus.connected);
    expect(hub.created, hasLength(4)); // initial + 2 failures + success
    expect(state().attempt, 0);
  });

  test('without auto reconnect a drop ends in an error', () async {
    final id = await save(autoReconnect: false);
    await session().connect(id);
    hub.last.dropConnection();
    await until(ConnectionStatus.error);
    expect(state().error!.kind, ConnectionErrorKind.lostConnection);
  });

  test('disconnect while reconnecting stops the retries', () async {
    final id = await save();
    await session().connect(id);
    hub.last.dropConnection();
    await until(ConnectionStatus.reconnecting);
    await session().disconnect();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(state().status, ConnectionStatus.disconnected);
    expect(hub.created, hasLength(1));
  });

  test('cancelling mid-connect drops the late result', () async {
    final id = await save();
    hub.gate = Completer<void>();
    final pending = session().connect(id);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(state().status, ConnectionStatus.connecting);
    await session().disconnect();
    hub.gate!.complete();
    await pending;
    expect(state().status, ConnectionStatus.disconnected);
    expect(hub.last.disconnectCalled, isTrue);
  });

  test('forget() on the active connection resets the session', () async {
    final id = await save();
    await session().connect(id);
    await session().forget(id);
    expect(state().connectionId, isNull);
    expect(state().status, ConnectionStatus.disconnected);
  });

  test('back-off doubles from the interval and caps at 60 s', () {
    expect([for (var i = 0; i < 6; i++) reconnectDelay(5, i).inSeconds], [5, 10, 20, 40, 60, 60]);
    expect(reconnectDelay(90, 0).inSeconds, 60);
  });
}
