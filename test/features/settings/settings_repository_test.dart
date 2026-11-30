import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/features/settings/app_settings.dart';
import 'package:mqtt_client_app/features/settings/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() => db.close());

  test('returns defaults when nothing is stored', () async {
    expect(await repo.load(), const AppSettings());
  });

  test('saves and reloads every field', () async {
    const custom = AppSettings(
      themeMode: ThemeMode.dark,
      language: AppLanguage.id,
      historyLimit: 25000,
      timeFormat: TimeFormat.dateTime,
      autoConnect: true,
    );
    await repo.save(custom);
    expect(await repo.load(), custom);
  });

  test('overwrites previous values', () async {
    await repo.save(const AppSettings(themeMode: ThemeMode.dark));
    await repo.save(const AppSettings(themeMode: ThemeMode.light));
    expect((await repo.load()).themeMode, ThemeMode.light);
  });

  test('falls back to defaults for unknown or out-of-range values', () async {
    await db.into(db.settings).insert(
          SettingsCompanion.insert(key: 'theme_mode', value: 'purple'),
        );
    await db.into(db.settings).insert(
          SettingsCompanion.insert(key: 'history_limit', value: '5'),
        );
    final loaded = await repo.load();
    expect(loaded.themeMode, ThemeMode.system);
    expect(loaded.historyLimit, AppSettings.defaultHistoryLimit);
  });

  test('history limit bounds', () {
    expect(AppSettings.isValidHistoryLimit(999), isFalse);
    expect(AppSettings.isValidHistoryLimit(1000), isTrue);
    expect(AppSettings.isValidHistoryLimit(100000), isTrue);
    expect(AppSettings.isValidHistoryLimit(100001), isFalse);
  });
}
