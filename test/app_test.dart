import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mqtt_client_app/app/app.dart';
import 'package:mqtt_client_app/app/app_info.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/features/messages/messages_panel.dart';
import 'package:mqtt_client_app/features/settings/app_settings.dart';
import 'package:mqtt_client_app/features/settings/settings_repository.dart';

import 'helpers/fakes.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(1280, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(db: db, hub: FakeGatewayHub()),
        child: const MqttClientApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Unmounts the app at the end so Drift can close its query streams.
  void appTest(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  }

  ThemeMode currentThemeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  appTest('wide layout shows the three panels', (tester) async {
    await pumpApp(tester);
    expect(find.text('CONNECTIONS'), findsOneWidget);
    expect(find.text('SUBSCRIPTIONS'), findsOneWidget);
    expect(find.byType(MessagesPanel), findsOneWidget);
  });

  appTest('phone layout shows only connections', (tester) async {
    await pumpApp(tester, size: const Size(390, 844));
    expect(find.text('MQTT Client'), findsOneWidget); // app name stays visible
    expect(find.text('Connections'), findsOneWidget);
    expect(find.byType(MessagesPanel), findsNothing);
  });

  appTest('choosing Dark in settings switches and saves the theme',
      (tester) async {
    await pumpApp(tester);
    expect(currentThemeMode(tester), ThemeMode.system);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(currentThemeMode(tester), ThemeMode.dark);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.themeMode, ThemeMode.dark);
  });

  appTest('choosing Bahasa Indonesia translates the UI', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('languageSelector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bahasa Indonesia').last);
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Tema'), findsOneWidget);
  });

  appTest('stored settings are applied on launch', (tester) async {
    await tester.runAsync(() => SettingsRepository(db)
        .save(const AppSettings(themeMode: ThemeMode.light, language: AppLanguage.id)));
    await pumpApp(tester);
    expect(currentThemeMode(tester), ThemeMode.light);
    expect(find.text('KONEKSI'), findsOneWidget);
  });

  appTest('the header button toggles light and dark', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Switch light or dark theme'));
    await tester.pumpAndSettle();
    final first = currentThemeMode(tester);
    expect(first, isNot(ThemeMode.system));
    await tester.tap(find.byTooltip('Switch light or dark theme'));
    await tester.pumpAndSettle();
    expect(currentThemeMode(tester), first == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  });

  test('AppInfo.version matches pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':').last.trim().split('+').first, AppInfo.version);
  });

  appTest('settings show time samples and the About section', (tester) async {
    await pumpApp(tester, size: const Size(1280, 1100));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('10:42:01.120'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('aboutVersion')));
    expect(find.text('Version ${AppInfo.version}'), findsOneWidget);
    expect(find.text('Release notes'), findsOneWidget);
    expect(find.text('Source on GitHub'), findsOneWidget);
    expect(find.textContaining('© 2026 izzxxyyy'), findsOneWidget);
  });

  appTest('on a phone the header toggles light and dark', (tester) async {
    await pumpApp(tester, size: const Size(390, 844));
    await tester.tap(find.byKey(const Key('phoneThemeToggle')));
    await tester.pumpAndSettle();
    final first = currentThemeMode(tester);
    expect(first, isNot(ThemeMode.system));
    await tester.tap(find.byKey(const Key('phoneThemeToggle')));
    await tester.pumpAndSettle();
    expect(currentThemeMode(tester), first == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  });
}
