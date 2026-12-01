import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mqtt_client_app/app/app.dart';
import 'package:mqtt_client_app/app/router.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/core/mqtt/mqtt_gateway.dart';
import 'package:mqtt_client_app/core/secure/secret_store.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/home/home_page.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeGatewayHub hub;
  late InMemorySecretStore secrets;

  setUp(() {
    db = memoryDb();
    hub = FakeGatewayHub();
    secrets = InMemorySecretStore();
  });
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(1280, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: testOverrides(db: db, hub: hub, secrets: secrets),
      child: const MqttClientApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<int> seed(WidgetTester tester, String name) async =>
      (await tester.runAsync(() =>
          ConnectionRepository(db, secrets).create(sampleConnection(name: name))))!;

  /// Wraps testWidgets: unmounts the app at the end so Drift can close its
  /// query streams (it uses a zero-length timer) before invariants are checked.
  void appTest(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  }

  Future<void> settle(WidgetTester tester) async {
    // Let DB and fake-gateway futures run, then rebuild.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }

  appTest('create a connection through the form', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('New connection'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('fieldName')), 'Home broker');
    await tester.enterText(find.byKey(const Key('fieldHost')), '192.168.1.20');
    await tester.enterText(find.byKey(const Key('fieldPassword')), 'pw123');
    await tester.tap(find.byKey(const Key('saveConnection')));
    await settle(tester);

    expect(find.text('Home broker'), findsWidgets);
    expect(find.text('mqtt://192.168.1.20:1883'), findsWidgets);
    final saved = (await tester.runAsync(() => ConnectionRepository(db, secrets).getAll()))!;
    expect(saved.single.name, 'Home broker');
    expect(secrets.values.values, contains('pw123'));
  });

  appTest('invalid form shows errors and saves nothing', (tester) async {
    await seed(tester, 'Taken');
    await pumpApp(tester);
    await tester.tap(find.byTooltip('New connection'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('fieldName')), 'taken');
    await tester.enterText(find.byKey(const Key('fieldHost')), 'mqtt://host');
    await tester.enterText(find.byKey(const Key('fieldPort')), '70000');
    await tester.tap(find.byKey(const Key('saveConnection')));
    await settle(tester);

    expect(find.text('Another connection already uses this name'), findsOneWidget);
    expect(find.text('Enter a hostname or IP, without scheme or port'), findsOneWidget);
    expect(find.text('Must be between 1 and 65535'), findsOneWidget);
    final saved = (await tester.runAsync(() => ConnectionRepository(db, secrets).getAll()))!;
    expect(saved, hasLength(1));
  });

  appTest('switching protocol updates the default port and shows the path', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('New connection'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fieldPath')), findsNothing);

    await tester.tap(find.byKey(const Key('fieldProtocol')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('wss://').last);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, '8084'), findsOneWidget);
    expect(find.byKey(const Key('fieldPath')), findsOneWidget);
  });

  appTest('select, connect and disconnect', (tester) async {
    await seed(tester, 'Local');
    await pumpApp(tester);
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);
    expect(find.text('Connected'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Disconnect'));
    await settle(tester);
    expect(find.text('Disconnected'), findsOneWidget);
    expect(hub.last.disconnectCalled, isTrue);
  });

  appTest('a failed connect shows a readable error', (tester) async {
    await seed(tester, 'Local');
    hub.outcomes.add(const MqttConnectException(ConnectionErrorKind.authFailed));
    await pumpApp(tester);
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('Authentication failed: wrong username or password.'), findsOneWidget);
  });

  appTest('connecting to another connection asks first', (tester) async {
    await seed(tester, 'Alpha');
    await seed(tester, 'Beta');
    await pumpApp(tester);

    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);

    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Switch connection?'), findsOneWidget);

    await tester.tap(find.text('Switch'));
    await settle(tester);
    expect(hub.created.first.disconnectCalled, isTrue);
    expect(hub.last.config!.name, 'Beta');
    expect(find.text('Connected'), findsOneWidget);
  });

  appTest('delete asks for confirmation', (tester) async {
    await seed(tester, 'Old');
    await pumpApp(tester);

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete connection?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
    expect(find.text('Old'), findsNothing);
    expect(find.text('No connections yet. Add one to get started.'), findsOneWidget);
  });

  appTest('duplicate adds a copy', (tester) async {
    await seed(tester, 'Prod');
    await pumpApp(tester);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await settle(tester);
    expect(find.text('Prod (copy)'), findsOneWidget);
  });

  appTest('on a phone, tapping a connection opens its page', (tester) async {
    await seed(tester, 'Pocket');
    await pumpApp(tester, size: const Size(390, 844));
    await tester.tap(find.text('Pocket'));
    await tester.pumpAndSettle();

    expect(find.text('Disconnected · v3.1.1'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);
    expect(find.text('Connected · v3.1.1'), findsOneWidget);
  });

  appTest('on a phone, long-pressing a connection card opens its menu', (tester) async {
    await seed(tester, 'Pocket');
    await pumpApp(tester, size: const Size(390, 844));
    expect(find.text('Tap a connection to open it. Long-press to edit, duplicate or delete.'), findsOneWidget);
    await tester.longPress(find.text('Pocket'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    await tester.tap(find.text('Duplicate'));
    await settle(tester);
    expect(find.text('Pocket (copy)'), findsOneWidget);
  });

  appTest('while connected, Edit is disabled in the menu and on the phone page', (tester) async {
    await seed(tester, 'Live');
    await pumpApp(tester);
    await tester.tap(find.text('Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    final item = tester.widget<PopupMenuItem<Object?>>(find.byKey(const Key('editConnectionItem')));
    expect(item.enabled, isFalse);
    expect(find.text('Disconnect to edit'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5)); // close the menu
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Disconnect'));
    await settle(tester);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    expect(tester.widget<PopupMenuItem<Object?>>(find.byKey(const Key('editConnectionItem'))).enabled, isTrue);
  });

  appTest('on a phone, Edit is disabled while connected', (tester) async {
    await seed(tester, 'Pocket');
    await pumpApp(tester, size: const Size(390, 844));
    await tester.tap(find.text('Pocket'));
    await tester.pumpAndSettle();
    IconButton edit() => tester.widget<IconButton>(find.byKey(const Key('editConnection')));
    expect(edit().onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);
    expect(edit().onPressed, isNull);
  });

  appTest('Reconnect after editing the active connection reconnects', (tester) async {
    final id = await seed(tester, 'Live');
    await pumpApp(tester);
    await tester.tap(find.text('Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await settle(tester);

    // The UI blocks this, but the route can still be opened directly.
    GoRouter.of(tester.element(find.byType(HomePage))).push(Routes.editConnection(id));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveConnection')));
    await settle(tester);

    expect(find.text('Reconnect'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsWidgets); // the SnackBar can be closed
    await tester.tap(find.text('Reconnect'));
    await settle(tester);
    expect(hub.created, hasLength(2));
    expect(hub.created.first.disconnectCalled, isTrue);
    expect(find.text('Connected'), findsOneWidget);
  });
}
