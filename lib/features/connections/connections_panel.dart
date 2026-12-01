import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/widgets/panel_parts.dart';
import '../../l10n/app_localizations.dart';
import '../session/session_controller.dart';
import '../session/session_widgets.dart';
import 'connection_config.dart';
import 'connection_repository.dart';
import 'connection_transfer.dart';
import 'connection_transfer_actions.dart';
import 'selected_connection.dart';
import '../messages/message_repository.dart';
import '../subscriptions/subscription_repository.dart';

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
        // On phones the app bar carries the title and these actions.
        if (!openOnTap)
          PanelHeader(
            title: l10n.connections,
            actions: [
              SoftIconButton(
                tooltip: l10n.newConnection,
                icon: Icons.add,
                onPressed: () => context.push(Routes.newConnection),
              ),
              const ConnectionTransferButton(size: 28),
            ],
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
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                );
              }
              if (openOnTap) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    for (final c in items)
                      _PhoneConnectionCard(
                        connection: c,
                        status: statusFor(session, c.id),
                        onTap: () => context.push(Routes.connection(c.id!)),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                      child: Text(
                        l10n.phoneListHint,
                        style: TextStyle(fontSize: 12.5, color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ],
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

/// Import / export of saved connections.
class ConnectionTransferButton extends ConsumerWidget {
  const ConnectionTransferButton({super.key, this.size});

  /// Square size; `null` uses the normal icon-button size (app bars).
  final double? size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final button = PopupMenuButton<_PanelAction>(
      tooltip: l10n.connectionsMenu,
      padding: size == null ? const EdgeInsets.all(8) : EdgeInsets.zero,
      iconSize: size == null ? 22 : 18,
      icon: Icon(Icons.import_export, color: size == null ? c.text : c.muted),
      onSelected: (action) => _transfer(context, ref, action),
      itemBuilder: (context) => [
        menuItem(value: _PanelAction.import, icon: Icons.file_download_outlined, label: l10n.importConnections),
        menuItem(value: _PanelAction.export, icon: Icons.file_upload_outlined, label: l10n.exportConnections),
      ],
    );
    return size == null ? button : SizedBox.square(dimension: size, child: button);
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

/// Edit, Duplicate and Delete for one connection.
List<PopupMenuEntry<_MenuAction>> _menuItems(AppLocalizations l10n, ConnectionStatus status) {
  // Editing a live connection waits until it is disconnected.
  final editLocked = status != ConnectionStatus.disconnected && status != ConnectionStatus.error;
  return [
    menuItem(
      key: const Key('editConnectionItem'),
      value: _MenuAction.edit,
      enabled: !editLocked,
      icon: Icons.edit_outlined,
      label: editLocked ? l10n.disconnectToEdit : l10n.edit,
    ),
    menuItem(value: _MenuAction.duplicate, icon: Icons.content_copy_outlined, label: l10n.duplicate),
    const PopupMenuDivider(height: 9),
    menuItem(value: _MenuAction.delete, icon: Icons.delete_outline, label: l10n.delete, danger: true),
  ];
}

Future<void> _onMenu(BuildContext context, WidgetRef ref, ConnectionConfig connection, _MenuAction? action) async {
  final id = connection.id!;
  switch (action) {
    case _MenuAction.edit:
      context.push(Routes.editConnection(id));
    case _MenuAction.duplicate:
      await ref.read(connectionRepositoryProvider).duplicate(id, copyName: AppLocalizations.of(context).copyName);
    case _MenuAction.delete:
      await deleteWithConfirm(context, ref, connection);
    case null:
      break;
  }
}

/// Phone list card: name and status pill, URL, then version, transport and
/// counts. Long-press opens Edit / Duplicate / Delete.
class _PhoneConnectionCard extends ConsumerWidget {
  const _PhoneConnectionCard({required this.connection, required this.status, required this.onTap});

  final ConnectionConfig connection;
  final ConnectionStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final id = connection.id!;
    final subs = ref.watch(subscriptionsProvider(id)).value?.length ?? 0;
    final messages = ref.watch(messageCountProvider(id)).value ?? 0;
    final active = status != ConnectionStatus.disconnected;
    final meta = [
      connection.mqttVersion == MqttVersion.v5 ? 'MQTT 5.0' : 'MQTT 3.1.1',
      if (connection.protocol.isSecure) 'TLS',
      if (connection.protocol.isWebSocket) 'WebSocket',
      l10n.subscriptionCount(subs),
      if (messages > 0) l10n.messageCount(messages),
    ].join(' · ');

    Future<void> showActions(Offset at) async {
      final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
      final action = await showMenu<_MenuAction>(
        context: context,
        position: RelativeRect.fromRect(at & const Size(1, 1), Offset.zero & overlay.size),
        items: _menuItems(l10n, status),
      );
      if (context.mounted) await _onMenu(context, ref, connection, action);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: c.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: active ? c.accent : c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('connectionCard-$id'),
          onTap: onTap,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onLongPressStart: (d) => showActions(d.globalPosition),
            onSecondaryTapDown: (d) => showActions(d.globalPosition),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          connection.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.text),
                        ),
                      ),
                      const SizedBox(width: 10),
                      StatusChip(connectionId: id),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    connection.url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, color: c.muted),
                  ),
                  const SizedBox(height: 8),
                  Text(meta, style: TextStyle(fontSize: 12.5, color: c.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectionTile extends ConsumerWidget {
  const _ConnectionTile({required this.connection, required this.status, required this.selected, required this.onTap});

  final ConnectionConfig connection;
  final ConnectionStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final menu = PopupMenuButton<_MenuAction>(
      tooltip: l10n.moreActions,
      padding: EdgeInsets.zero,
      iconSize: 18,
      icon: Icon(Icons.more_vert, color: c.muted),
      onSelected: (action) => _onMenu(context, ref, connection, action),
      itemBuilder: (context) => _menuItems(l10n, status),
    );
    return SelectableCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusDot(status: status, size: 8),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        connection.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: c.text),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Text(
                    connection.url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: AppTheme.mono, fontSize: 11.5, color: c.muted),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 32, height: 32, child: menu),
        ],
      ),
    );
  }
}
