/// Facts shown in Settings › About.
abstract final class AppInfo {
  static const name = 'MQTT Client';

  /// Keep in step with `version:` in pubspec.yaml (a test checks it).
  static const version = '1.1.0';

  static const author = 'izzxxyyy';
  static const copyrightYear = 2026;
  static const license = 'MIT';
  static const repositoryUrl = 'https://github.com/izzxxyyy/mqtt-client';
  static const releasesUrl = '$repositoryUrl/releases';
  static const issuesUrl = '$repositoryUrl/issues';
}
