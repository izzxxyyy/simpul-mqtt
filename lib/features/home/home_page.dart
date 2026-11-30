import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';
import '../connections/connection_repository.dart';
import '../connections/connections_panel.dart';
import '../connections/selected_connection.dart';
import '../messages/messages_panel.dart';
import '../session/session_widgets.dart';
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
    final selected = wide
        ? ref.watch(connectionsProvider).value?.where((c) => c.id == selectedId).firstOrNull
        : null;

    final settingsButton = IconButton(
      tooltip: l10n.settings,
      icon: const Icon(Icons.tune),
      onPressed: () => context.push(Routes.settings),
    );

    if (!wide) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle), actions: [settingsButton]),
        body: const ConnectionsPanel(openOnTap: true),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(Routes.newConnection),
          icon: const Icon(Icons.add),
          label: Text(l10n.newConnection),
        ),
      );
    }

    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: selected == null
            ? Text(l10n.appTitle)
            : Row(
                children: [
                  Flexible(child: Text(selected.name, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      selected.url,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusChip(connectionId: selected.id!),
                  const SizedBox(width: 8),
                  ResponseInfoChip(connectionId: selected.id!),
                ],
              ),
        actions: [
          if (selected != null) ConnectButton(connection: selected),
          const SizedBox(width: 4),
          settingsButton,
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          const SizedBox(width: 280, child: ConnectionsPanel(openOnTap: false)),
          const VerticalDivider(width: 1),
          SizedBox(width: 300, child: SubscriptionsPanel(connectionId: selected?.id)),
          const VerticalDivider(width: 1),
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
    );
  }
}
