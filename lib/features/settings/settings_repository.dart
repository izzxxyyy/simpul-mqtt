import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import 'app_settings.dart';

/// Reads and writes [AppSettings] as rows in the `settings` table.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const _themeMode = 'theme_mode';
  static const _language = 'language';
  static const _historyLimit = 'history_limit';
  static const _timeFormat = 'time_format';
  static const _autoConnect = 'auto_connect';

  Future<AppSettings> load() async {
    final rows = await _db.select(_db.settings).get();
    final map = {for (final row in rows) row.key: row.value};
    const defaults = AppSettings();

    final limit = int.tryParse(map[_historyLimit] ?? '');
    return AppSettings(
      themeMode: _byName(ThemeMode.values, map[_themeMode], defaults.themeMode),
      language: _byName(AppLanguage.values, map[_language], defaults.language),
      historyLimit: limit != null && AppSettings.isValidHistoryLimit(limit)
          ? limit
          : defaults.historyLimit,
      timeFormat:
          _byName(TimeFormat.values, map[_timeFormat], defaults.timeFormat),
      autoConnect: map[_autoConnect] == 'true',
    );
  }

  Future<void> save(AppSettings settings) async {
    final values = {
      _themeMode: settings.themeMode.name,
      _language: settings.language.name,
      _historyLimit: settings.historyLimit.toString(),
      _timeFormat: settings.timeFormat.name,
      _autoConnect: settings.autoConnect.toString(),
    };
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        _db.settings,
        [
          for (final e in values.entries)
            SettingsCompanion.insert(key: e.key, value: e.value),
        ],
      );
    });
  }

  static T _byName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}
