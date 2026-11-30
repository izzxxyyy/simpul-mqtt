import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../connections/connection_config.dart';
import '../connections/connection_labels.dart';
import '../connections/connection_repository.dart';
import '../connections/selected_connection.dart';
import 'session_controller.dart';

/// Status of [connectionId] as far as the single session is concerned.
ConnectionStatus statusFor(SessionState s, int? connectionId) =>
    connectionId != null && s.connectionId == connectionId
        ? s.status
        : ConnectionStatus.disconnected;

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.status, this.size = 8});

  final ConnectionStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: statusColor(Theme.of(context).colorScheme, status),
        shape: BoxShape.circle,
      ),
    );
  }
}

class StatusChip extends ConsumerWidget {
  const StatusChip({super.key, required this.connectionId});

  final int connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionControllerProvider);
    final status = statusFor(session, connectionId);
    final color = statusColor(Theme.of(context).colorScheme, status);
    var label = l10n.status(status);
    if (status == ConnectionStatus.reconnecting && session.nextRetry != null) {
      label = l10n.reconnectingIn(session.nextRetry!.inSeconds);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusDot(status: status, size: 7),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

/// Connect / Disconnect (or Cancel while connecting) for one connection.
class ConnectButton extends ConsumerWidget {
  const ConnectButton({super.key, required this.connection});

  final ConnectionConfig connection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = statusFor(ref.watch(sessionControllerProvider), connection.id);
    final controller = ref.read(sessionControllerProvider.notifier);
    return switch (status) {
      ConnectionStatus.connected => OutlinedButton(
          onPressed: controller.disconnect,
          child: Text(l10n.disconnect),
        ),
      ConnectionStatus.connecting || ConnectionStatus.reconnecting => OutlinedButton(
          onPressed: controller.disconnect,
          child: Text(l10n.cancel),
        ),
      ConnectionStatus.disconnected || ConnectionStatus.error => FilledButton(
          onPressed: () => connectWithConfirm(context, ref, connection),
          child: Text(l10n.connect),
        ),
    };
  }
}

/// Shows why the last attempt failed, or why we're reconnecting.
class ConnectionErrorBanner extends ConsumerWidget {
  const ConnectionErrorBanner({super.key, required this.connectionId});

  final int connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final error = session.error;
    if (session.connectionId != connectionId || error == null) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final isError = session.status == ConnectionStatus.error;
    return Material(
      color: isError ? scheme.errorContainer : scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.sync_problem,
              size: 18,
              color: isError ? scheme.onErrorContainer : scheme.onTertiaryContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Tooltip(
                message: error.detail ?? '',
                child: Text(
                  l10n.connectionErrorText(error),
                  style: TextStyle(
                    color: isError ? scheme.onErrorContainer : scheme.onTertiaryContainer,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Connects to [target]; asks first when another connection is active.
Future<void> connectWithConfirm(
  BuildContext context,
  WidgetRef ref,
  ConnectionConfig target,
) async {
  final session = ref.read(sessionControllerProvider);
  final activeId = session.connectionId;
  if (activeId != null && activeId != target.id && session.isActive(activeId)) {
    final connections = ref.read(connectionsProvider).value ?? const [];
    final current = connections.where((c) => c.id == activeId).firstOrNull;
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.switchConnectionTitle),
        content: Text(l10n.switchConnectionBody(current?.name ?? '', target.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.switchAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
  }
  await ref.read(sessionControllerProvider.notifier).connect(target.id!);
}

/// Deletes [connection] after confirmation. Returns true if deleted.
Future<bool> deleteWithConfirm(
  BuildContext context,
  WidgetRef ref,
  ConnectionConfig connection,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.deleteConnectionTitle),
      content: Text(l10n.deleteConnectionBody(connection.name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  final id = connection.id!;
  await ref.read(sessionControllerProvider.notifier).forget(id);
  await ref.read(connectionRepositoryProvider).delete(id);
  if (ref.read(selectedConnectionIdProvider) == id) {
    ref.read(selectedConnectionIdProvider.notifier).select(null);
  }
  return true;
}


/// The broker's Response Information (MQTT 5 CONNACK) for [connectionId]
/// while connected; tap to copy. Nothing otherwise.
class ResponseInfoChip extends ConsumerWidget {
  const ResponseInfoChip({super.key, required this.connectionId});

  final int connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final info = session.connectionId == connectionId ? session.connack?.responseInformation : null;
    if (info == null || info.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: '${l10n.responseInformation}: $info',
      child: ActionChip(
        key: const Key('responseInfoChip'),
        avatar: const Icon(Icons.copy_outlined, size: 14),
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Text(info, overflow: TextOverflow.ellipsis),
        ),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          await Clipboard.setData(ClipboardData(text: info));
          messenger.showSnackBar(SnackBar(content: Text(l10n.copied), duration: const Duration(seconds: 1)));
        },
      ),
    );
  }
}
