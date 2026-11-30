import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../session/session_controller.dart';
import 'subscription_config.dart';
import 'subscription_form_dialog.dart';
import 'subscription_repository.dart';
import 'subscription_sync.dart';

enum _MenuAction { edit, delete }

/// The subscriptions of [connectionId]: an "All messages" entry, then each
/// topic with its colour, QoS, broker status and an on/off switch.
class SubscriptionsPanel extends ConsumerWidget {
  const SubscriptionsPanel({super.key, required this.connectionId, this.onOpen});

  /// `null` when no connection is selected.
  final int? connectionId;

  /// Called after a tap selects an entry (phones open the messages page).
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final id = connectionId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.subscriptions.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.newSubscription,
                icon: const Icon(Icons.add),
                onPressed: id == null ? null : () => showSubscriptionDialog(context, connectionId: id),
              ),
            ],
          ),
        ),
        Expanded(
          child: id == null
              ? _Hint(text: l10n.noConnectionSelected)
              : _SubscriptionList(connectionId: id, onOpen: onOpen),
        ),
      ],
    );
  }
}

class _SubscriptionList extends ConsumerWidget {
  const _SubscriptionList({required this.connectionId, this.onOpen});

  final int connectionId;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final subs = ref.watch(subscriptionsProvider(connectionId));
    final statuses = ref.watch(subscriptionSyncProvider);
    final session = ref.watch(sessionControllerProvider);
    final online = session.connectionId == connectionId &&
        session.status == ConnectionStatus.connected;
    final selectedId = ref.watch(selectedSubscriptionIdProvider);

    return subs.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _Hint(text: '$e'),
      data: (items) {
        // A selection from another connection means "all".
        final selected = items.any((s) => s.id == selectedId) ? selectedId : null;
        void select(int? id) {
          ref.read(selectedSubscriptionIdProvider.notifier).select(id);
          onOpen?.call();
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
          children: [
            _AllTile(selected: selected == null, onTap: () => select(null)),
            for (final s in items)
              _SubscriptionTile(
                subscription: s,
                status: online ? statuses[s.id] : null,
                selected: s.id == selected,
                onTap: () => select(s.id),
              ),
            if (items.isEmpty) _Hint(text: l10n.noSubscriptions),
            if (items.isNotEmpty && !online) _Hint(text: l10n.subscriptionOfflineHint, small: true),
          ],
        );
      },
    );
  }
}

class _AllTile extends StatelessWidget {
  const _AllTile({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        selected: selected,
        selectedTileColor: theme.colorScheme.secondaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        minLeadingWidth: 12,
        leading: const Icon(Icons.all_inclusive, size: 18),
        title: Text(AppLocalizations.of(context).allMessages),
        onTap: onTap,
      ),
    );
  }
}

class _SubscriptionTile extends ConsumerWidget {
  const _SubscriptionTile({
    required this.subscription,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final SubscriptionConfig subscription;

  /// Broker status; `null` while offline or when switched off.
  final SubscriptionStatus? status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = subscription;
    final muted = theme.colorScheme.onSurfaceVariant;
    final mono = theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Opacity(
        opacity: s.enabled ? 1 : 0.55,
        child: ListTile(
          key: Key('subscription-${s.id}'),
          selected: selected,
          selectedTileColor: theme.colorScheme.secondaryContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.only(left: 12, right: 0),
          minLeadingWidth: 12,
          leading: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: Color(s.color), shape: BoxShape.circle),
          ),
          title: Text(
            s.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: s.hasAlias ? null : theme.textTheme.bodyLarge?.copyWith(fontFamily: 'monospace'),
          ),
          subtitle: Text(
            s.hasAlias ? '${l10n.qosLabel(s.qos)} · ${s.topic}' : l10n.qosLabel(s.qos),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: s.hasAlias ? mono?.copyWith(color: muted) : theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          onTap: onTap,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (s.options.userProperties.isNotEmpty)
                Tooltip(
                  message: l10n.hasUserProperties,
                  child: Icon(Icons.sell_outlined, size: 16, color: muted),
                ),
              if (status == SubscriptionStatus.pending)
                Tooltip(
                  message: l10n.subscriptionPending,
                  child: const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              if (status == SubscriptionStatus.failed)
                Tooltip(
                  message: l10n.subscriptionRejected,
                  child: Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
                ),
              Tooltip(
                message: l10n.subscriptionActive,
                child: Switch(
                  key: Key('subscriptionSwitch-${s.id}'),
                  value: s.enabled,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (v) => ref.read(subscriptionRepositoryProvider).setEnabled(s.id!, v),
                ),
              ),
              PopupMenuButton<_MenuAction>(
                tooltip: l10n.moreActions,
                onSelected: (action) async {
                  switch (action) {
                    case _MenuAction.edit:
                      await showSubscriptionDialog(context, connectionId: s.connectionId, existing: s);
                    case _MenuAction.delete:
                      await _confirmDelete(context, ref, s);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: _MenuAction.edit, child: Text(l10n.edit)),
                  PopupMenuItem(
                    value: _MenuAction.delete,
                    child: Text(l10n.delete, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref, SubscriptionConfig s) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.deleteSubscriptionTitle),
      content: Text(l10n.deleteSubscriptionBody(s.topic)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (ok == true) {
    if (ref.read(selectedSubscriptionIdProvider) == s.id) {
      ref.read(selectedSubscriptionIdProvider.notifier).select(null);
    }
    await ref.read(subscriptionRepositoryProvider).delete(s.id!);
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.all(small ? 12 : 24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: (small ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium)
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
