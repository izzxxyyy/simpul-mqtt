import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';
import '../session/session_widgets.dart';
import '../subscriptions/subscriptions_panel.dart';
import 'connection_repository.dart';

/// Phone view of one connection: status, connect/disconnect and its
/// subscriptions; tapping one opens its messages.
class ConnectionDetailPage extends ConsumerWidget {
  const ConnectionDetailPage({super.key, required this.connectionId});

  final int connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final connection = ref
        .watch(connectionsProvider)
        .value
        ?.where((c) => c.id == connectionId)
        .firstOrNull;

    if (connection == null) {
      return Scaffold(appBar: AppBar());
    }
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(connection.name, overflow: TextOverflow.ellipsis),
            Text(
              connection.url,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.editConnection(connectionId)),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ConnectButton(connection: connection),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(connectionId: connectionId),
                  ResponseInfoChip(connectionId: connectionId),
                ],
              ),
            ),
          ),
          ConnectionErrorBanner(connectionId: connectionId),
          const Divider(height: 1),
          Expanded(
            child: SubscriptionsPanel(
              connectionId: connectionId,
              onOpen: () => context.push(Routes.messages(connectionId)),
            ),
          ),
        ],
      ),
    );
  }
}
