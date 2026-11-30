import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/background/background_service.dart';
import '../features/messages/message_log.dart';
import '../features/settings/app_settings.dart';
import '../features/subscriptions/subscription_sync.dart';
import '../features/settings/settings_controller.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

class MqttClientApp extends ConsumerWidget {
  const MqttClientApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(settingsControllerProvider).value ?? const AppSettings();
    // Keeps subscriptions in step with the broker for the app's lifetime.
    ref.listen(subscriptionSyncProvider, (_, _) {});
    // Records incoming messages for the app's lifetime.
    ref.listen(messageLogProvider, (_, _) {});
    // Android: foreground service notification while connected.
    ref.listen(backgroundServiceProvider, (_, _) {});

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      // English first: unsupported system locales fall back to it.
      supportedLocales: AppLocalizations.supportedLocales,
      // Not AppLocalizations.localizationsDelegates: gen-l10n still emits the
      // legacy flutter_localizations Material delegate, which material_ui
      // widgets don't read. Use material_ui's own delegate list instead.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
