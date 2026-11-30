import 'dart:io';
import 'dart:ui';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../connections/connection_repository.dart';
import '../session/session_controller.dart';
import '../settings/settings_controller.dart';

/// Keeps the app's process alive in the background while a connection is
/// open. On Android that is a foreground service with a notification;
/// elsewhere nothing is needed.
abstract interface class BackgroundKeeper {
  /// Shows/updates the notification and keeps the process running.
  Future<void> show({required String title, required String text, required String channelName});

  /// Lets the process be stopped again.
  Future<void> stop();
}

class NoopBackgroundKeeper implements BackgroundKeeper {
  const NoopBackgroundKeeper();

  @override
  Future<void> show({required String title, required String text, required String channelName}) async {}

  @override
  Future<void> stop() async {}
}

/// Android foreground service (type remoteMessaging) via
/// `flutter_foreground_task`. The MQTT client keeps running in the app's own
/// isolate; the service only stops Android from freezing or killing it.
class AndroidBackgroundKeeper implements BackgroundKeeper {
  bool _initialized = false;
  bool _askedPermission = false;

  void _init(String channelName) {
    if (_initialized) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'mqtt_connection',
        channelName: channelName,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: true,
        allowWifiLock: true,
        allowAutoRestart: false,
      ),
    );
    _initialized = true;
  }

  @override
  Future<void> show({required String title, required String text, required String channelName}) async {
    _init(channelName);
    if (!_askedPermission) {
      _askedPermission = true;
      // Android 13+: without it the service still runs, the notification is hidden.
      if (await FlutterForegroundTask.checkNotificationPermission() != NotificationPermission.granted) {
        await FlutterForegroundTask.requestNotificationPermission();
      }
    }
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.updateService(notificationTitle: title, notificationText: text);
    } else {
      await FlutterForegroundTask.startService(
        serviceId: 4200,
        serviceTypes: const [ForegroundServiceTypes.remoteMessaging],
        notificationIcon: const NotificationIcon(
          metaDataName: 'com.sidekick.mqtt_client.NOTIFICATION_ICON',
          backgroundColor: Color(0xFF3047C4),
        ),
        notificationTitle: title,
        notificationText: text,
      );
    }
  }

  @override
  Future<void> stop() async {
    if (_initialized && await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }
}

final backgroundKeeperProvider = Provider<BackgroundKeeper>(
  (ref) => Platform.isAndroid ? AndroidBackgroundKeeper() : const NoopBackgroundKeeper(),
);

/// Shows the notification while connecting, connected or reconnecting, and
/// removes it otherwise. Must be kept alive while the app runs.
final backgroundServiceProvider = NotifierProvider<BackgroundService, void>(BackgroundService.new);

class BackgroundService extends Notifier<void> {
  /// Last notification shown; `null` when stopped. Avoids redundant calls.
  String? _shown;

  // Captured up front: dispose may not use ref.
  late BackgroundKeeper _keeper;

  /// Keeper calls run one at a time, in order. Starting the service can wait
  /// on the notification-permission prompt; without this, a later
  /// "Connected" update could land before an earlier "Connecting" one.
  Future<void> _queue = Future.value();

  void _enqueue(Future<void> Function() call) {
    _queue = _queue.then((_) => call()).catchError((Object _) {});
  }

  @override
  void build() {
    _keeper = ref.read(backgroundKeeperProvider);
    ref.listen(sessionControllerProvider, (_, next) => _update(next));
    ref.onDispose(() {
      if (_shown != null) _enqueue(_keeper.stop);
    });
  }

  void _update(SessionState session) {
    final keeper = _keeper;
    final active = session.status == ConnectionStatus.connected ||
        session.status == ConnectionStatus.connecting ||
        session.status == ConnectionStatus.reconnecting;
    if (!active) {
      if (_shown != null) {
        _shown = null;
        _enqueue(keeper.stop);
      }
      return;
    }

    final locale = ref.read(settingsControllerProvider).value?.locale ?? PlatformDispatcher.instance.locale;
    final l10n = _lookup(locale);
    final name = ref
            .read(connectionsProvider)
            .value
            ?.where((c) => c.id == session.connectionId)
            .firstOrNull
            ?.name ??
        '';
    final title = switch (session.status) {
      ConnectionStatus.connected => l10n.bgConnectedTitle(name),
      ConnectionStatus.reconnecting => l10n.bgReconnectingTitle(name),
      _ => l10n.bgConnectingTitle(name),
    };
    if (title == _shown) return;
    _shown = title;
    _enqueue(() => keeper.show(title: title, text: l10n.bgText, channelName: l10n.bgChannelName));
  }

  static AppLocalizations _lookup(Locale locale) {
    final supported = AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);
    return lookupAppLocalizations(supported ? Locale(locale.languageCode) : const Locale('en'));
  }
}
