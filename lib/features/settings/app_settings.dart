import 'package:material_ui/material_ui.dart';

enum AppLanguage { system, en, id }

enum TimeFormat { time, dateTime }

/// User preferences stored in the `settings` table.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.system,
    this.historyLimit = defaultHistoryLimit,
    this.timeFormat = TimeFormat.time,
    this.autoConnect = false,
  });

  static const int defaultHistoryLimit = 10000;
  static const int minHistoryLimit = 1000;
  static const int maxHistoryLimit = 100000;

  final ThemeMode themeMode;
  final AppLanguage language;

  /// Max messages kept per connection; oldest are pruned beyond this.
  final int historyLimit;
  final TimeFormat timeFormat;
  final bool autoConnect;

  /// `null` means "follow the system locale" (falls back to English).
  Locale? get locale => switch (language) {
        AppLanguage.system => null,
        AppLanguage.en => const Locale('en'),
        AppLanguage.id => const Locale('id'),
      };

  static bool isValidHistoryLimit(int value) =>
      value >= minHistoryLimit && value <= maxHistoryLimit;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    int? historyLimit,
    TimeFormat? timeFormat,
    bool? autoConnect,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      historyLimit: historyLimit ?? this.historyLimit,
      timeFormat: timeFormat ?? this.timeFormat,
      autoConnect: autoConnect ?? this.autoConnect,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.language == language &&
      other.historyLimit == historyLimit &&
      other.timeFormat == timeFormat &&
      other.autoConnect == autoConnect;

  @override
  int get hashCode =>
      Object.hash(themeMode, language, historyLimit, timeFormat, autoConnect);
}
