import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/widgets/panel_parts.dart';
import '../../l10n/app_localizations.dart';
import '../connections/connection_config.dart';
import '../connections/connection_repository.dart';
import '../connections/connections_panel.dart';
import '../connections/selected_connection.dart';
import '../messages/messages_panel.dart';
import '../session/session_widgets.dart';
import '../settings/settings_controller.dart';
import '../subscriptions/subscriptions_panel.dart';

/// App shell. Three panels on wide screens, the connection list on phones.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const double wideBreakpoint = 900;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    final selectedId = ref.watch(selectedConnectionIdProvider);
    final selected = wide ? ref.watch(connectionsProvider).value?.where((c) => c.id == selectedId).firstOrNull : null;

    if (!wide) {
      return Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          // App name and logo so it is clear which app is open; the page
          // name sits underneath.
          title: Builder(
            builder: (context) {
              final c = AppColors.of(context);
              return Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(9)),
                    child: Icon(Icons.rss_feed, size: 19, color: c.onAccent),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.appTitle,
                          key: const Key('phoneAppTitle'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text),
                        ),
                        Text(
                          l10n.connections,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, color: c.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            const ConnectionTransferButton(),
            // Light/dark switch, as on the desktop header.
            Builder(
              builder: (context) {
                final dark = Theme.of(context).brightness == Brightness.dark;
                return IconButton(
                  key: const Key('phoneThemeToggle'),
                  tooltip: l10n.toggleTheme,
                  icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                  onPressed: () => ref
                      .read(settingsControllerProvider.notifier)
                      .change((a) => a.copyWith(themeMode: dark ? ThemeMode.light : ThemeMode.dark)),
                );
              },
            ),
            IconButton(
              tooltip: l10n.settings,
              icon: const Icon(Icons.tune),
              onPressed: () => context.push(Routes.settings),
            ),
          ],
        ),
        body: const ConnectionsPanel(openOnTap: true),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(Routes.newConnection),
          icon: const Icon(Icons.add),
          label: Text(l10n.newConnection),
        ),
      );
    }

    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(selected: selected),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SidePanel(width: 280, child: ConnectionsPanel(openOnTap: false)),
                _SidePanel(width: 300, child: SubscriptionsPanel(connectionId: selected?.id)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (selected != null) ConnectionErrorBanner(connectionId: selected.id!),
                      Expanded(child: MessagesPanel(connectionId: selected?.id)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Panel background with a hairline on the right.
class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// Logo and title, the selected connection with its status, then Connect,
/// the theme toggle and Settings.
class _Header extends ConsumerWidget {
  const _Header({required this.selected});

  final ConnectionConfig? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final s = selected;

    return Material(
      color: c.panel,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.rss_feed, size: 17, color: c.onAccent),
            ),
            const SizedBox(width: 10),
            Text(l10n.appTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            if (s != null) ...[
              const SizedBox(width: 16),
              Container(width: 1, height: 24, color: c.line),
              const SizedBox(width: 16),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        s.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      flex: 2,
                      child: Text(
                        s.mqttVersion == MqttVersion.v5 ? '${s.url} · v5.0' : s.url,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, color: c.muted),
                      ),
                    ),
                    const SizedBox(width: 10),
                    StatusChip(connectionId: s.id!),
                    const SizedBox(width: 8),
                    ResponseInfoChip(connectionId: s.id!),
                  ],
                ),
              ),
            ] else
              const Spacer(),
            const SizedBox(width: 16),
            if (s != null) ...[ConnectButton(connection: s), const SizedBox(width: 8)],
            BoxIconButton(
              tooltip: l10n.toggleTheme,
              icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              onPressed: () => ref
                  .read(settingsControllerProvider.notifier)
                  .change((a) => a.copyWith(themeMode: dark ? ThemeMode.light : ThemeMode.dark)),
            ),
            const SizedBox(width: 8),
            BoxIconButton(tooltip: l10n.settings, icon: Icons.tune, onPressed: () => context.push(Routes.settings)),
          ],
        ),
      ),
    );
  }
}
