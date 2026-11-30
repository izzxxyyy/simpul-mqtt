import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';
import '../session/session_controller.dart';
import '../session/session_widgets.dart';
import 'connection_config.dart';
import 'connection_repository.dart';
import 'connection_transfer.dart';
import 'connection_transfer_actions.dart';
import 'selected_connection.dart';

enum _MenuAction { edit, duplicate, delete }

enum _PanelAction { import, export }

/// List of saved connections. On wide screens a tap selects; on phones
/// ([openOnTap]) it opens the connection's page.
class ConnectionsPanel extends ConsumerWidget {
  const ConnectionsPanel({super.key, required this.openOnTap});

  final bool openOnTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final connections = ref.watch(connectionsProvider);
    final selectedId = ref.watch(selectedConnectionIdProvider);
    final session = ref.watch(sessionControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.connections.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.newConnection,
                icon: const Icon(Icons.add),
                onPressed: () => context.push(Routes.newConnection),
              ),
              PopupMenuButton<_PanelAction>(
                tooltip: l10n.connectionsMenu,
                icon: const Icon(Icons.import_export),
                onSelected: (action) => _transfer(context, ref, action),
                itemBuilder: (context) => [
                  PopupMenuItem(value: _PanelAction.import, child: Text(l10n.importConnections)),
                  PopupMenuItem(value: _PanelAction.export, child: Text(l10n.exportConnections)),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: connections.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (items) {
              if (items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.noConnections,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 88),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final c = items[i];
                  return _ConnectionTile(
                    connection: c,
                    status: statusFor(session, c.id),
                    selected: !openOnTap && c.id == selectedId,
                    onTap: () {
                      if (openOnTap) {
                        context.push(Routes.connection(c.id!));
                      } else {
                        ref.read(selectedConnectionIdProvider.notifier).select(c.id);
                      }
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

Future<void> _transfer(BuildContext context, WidgetRef ref, _PanelAction action) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger.showSnackBar(SnackBar(content: Text(text)));
  switch (action) {
    case _PanelAction.export:
      try {
        final path = await exportAllConnections(ref);
        if (path != null) say(l10n.exportSecretsNote(path));
      } catch (_) {
        say(l10n.saveFailed);
      }
    case _PanelAction.import:
      try {
        final count = await importConnectionsFromFile(ref, copyName: l10n.copyName);
        if (count != null) say(l10n.importedCount(count));
      } on ConnectionImportException catch (e) {
        say(l10n.importFailed(e.message));
      } catch (e) {
        say(l10n.importFailed('$e'));
      }
  }
}

class _ConnectionTile extends ConsumerWidget {
  const _ConnectionTile({
    required this.connection,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final ConnectionConfig connection;
  final ConnectionStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        selected: selected,
        selectedTileColor: theme.colorScheme.secondaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        leading: StatusDot(status: status, size: 10),
        minLeadingWidth: 10,
        title: Text(connection.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          connection.url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
        ),
        onTap: onTap,
        trailing: PopupMenuButton<_MenuAction>(
          tooltip: l10n.moreActions,
          onSelected: (action) async {
            final id = connection.id!;
            switch (action) {
              case _MenuAction.edit:
                context.push(Routes.editConnection(id));
              case _MenuAction.duplicate:
                await ref
                    .read(connectionRepositoryProvider)
                    .duplicate(id, copyName: l10n.copyName);
              case _MenuAction.delete:
                await deleteWithConfirm(context, ref, connection);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: _MenuAction.edit, child: Text(l10n.edit)),
            PopupMenuItem(value: _MenuAction.duplicate, child: Text(l10n.duplicate)),
            PopupMenuItem(
              value: _MenuAction.delete,
              child: Text(l10n.delete, style: TextStyle(color: theme.colorScheme.error)),
            ),
          ],
        ),
      ),
    );
  }
}
