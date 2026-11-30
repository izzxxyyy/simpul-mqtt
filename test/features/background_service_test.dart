import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/features/background/background_service.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/session/session_controller.dart';

import '../helpers/fakes.dart';

class _FakeKeeper implements BackgroundKeeper {
  final List<String> log = [];

  /// When set, the next show() waits for it (like the permission prompt).
  Completer<void>? gate;

  @override
  Future<void> show({required String title, required String text, required String channelName}) async {
    final g = gate;
    gate = null;
    if (g != null) await g.future;
    log.add('show $title');
  }

  @override
  Future<void> stop() async => log.add('stop');
}

void main() {
  late AppDatabase db;
  late FakeGatewayHub hub;
  late ProviderContainer container;
  late _FakeKeeper keeper;

  Future<void> until(bool Function() check) async {
    final deadline = DateTime.now().add(const Duration(seconds: 2));
    while (!check()) {
      if (DateTime.now().isAfter(deadline)) fail('timed out; log: ${keeper.log}');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  setUp(() {
    db = memoryDb();
    hub = FakeGatewayHub();
    keeper = _FakeKeeper();
    container = ProviderContainer(overrides: [
      ...testOverrides(db: db, hub: hub),
      backgroundKeeperProvider.overrideWithValue(keeper),
    ]);
    container.listen(backgroundServiceProvider, (_, _) {});
    container.listen(connectionsProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('notification follows the session: connecting, connected, reconnecting, gone', () async {
    final id = await container.read(connectionRepositoryProvider).create(sampleConnection(name: 'Home'));
    await container.read(connectionsProvider.future);
    final session = container.read(sessionControllerProvider.notifier);

    await session.connect(id);
    await until(() => keeper.log.contains('show Connected to Home'));
    expect(keeper.log.first, 'show Connecting to Home…');

    hub.last.dropConnection(const MqttConnectException(ConnectionErrorKind.lostConnection));
    await until(() => keeper.log.contains('show Reconnecting to Home…'));

    await session.disconnect();
    await until(() => keeper.log.last == 'stop');
  });

  test('a slow first show (permission prompt) does not leave a stale title', () async {
    final id = await container.read(connectionRepositoryProvider).create(sampleConnection(name: 'Home'));
    await container.read(connectionsProvider.future);
    final prompt = keeper.gate = Completer<void>();
    await container.read(sessionControllerProvider.notifier).connect(id);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(keeper.log, isEmpty); // still waiting on the prompt
    prompt.complete();
    await until(() => keeper.log.length == 2);
    expect(keeper.log, ['show Connecting to Home…', 'show Connected to Home']);
  });

  test('a failed connect stops the notification', () async {
    final id = await container.read(connectionRepositoryProvider).create(sampleConnection());
    await container.read(connectionsProvider.future);
    hub.outcomes.add(const MqttConnectException(ConnectionErrorKind.authFailed));
    await container.read(sessionControllerProvider.notifier).connect(id);
    await until(() => keeper.log.isNotEmpty && keeper.log.last == 'stop');
  });
}
