import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/widgets/panel_parts.dart';
import '../../l10n/app_localizations.dart';
import '../messages/message_repository.dart';
import '../session/session_controller.dart';
import 'subscription_config.dart';
import 'subscription_form_dialog.dart';
import 'subscription_repository.dart';
import 'subscription_sync.dart';

enum _MenuAction { edit, toggle, delete }

/// The subscriptions of [connectionId]: an "All messages" entry, then each
/// topic with its colour, message count, QoS (or "Paused") and broker status.
class SubscriptionsPanel extends ConsumerWidget {
  const SubscriptionsPanel({super.key, required this.connectionId, this.onOpen});

  /// `null` when no connection is selected.
  final int? connectionId;

  /// Called after a tap selects an entry (phones open the messages page).
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = connectionId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelHeader(
          title: l10n.subscriptions,
          actions: [
            SoftIconButton(
              tooltip: l10n.newSubscription,
              icon: Icons.add,
              onPressed: id == null ? null : () => showSubscriptionDialog(context, connectionId: id),
            ),
          ],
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
    final online = session.connectionId == connectionId && session.status == ConnectionStatus.connected;
    final selectedId = ref.watch(selectedSubscriptionIdProvider);
    final counts = ref.watch(topicCountsProvider(connectionId)).value ?? const <String, int>{};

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
            _AllTile(selected: selected == null, count: countMatching(counts, null), onTap: () => select(null)),
            for (final s in items)
              _SubscriptionTile(
                subscription: s,
                status: online ? statuses[s.id] : null,
                count: countMatching(counts, s.topic),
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
  const _AllTile({required this.selected, required this.count, required this.onTap});

  final bool selected;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    return SelectableCard(
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Swatch(c.accent),
          const SizedBox(width: 10),
          Expanded(
            child: _Labels(title: l10n.allMessages, subtitle: l10n.unfiltered, monoSubtitle: false),
          ),
          const SizedBox(width: 8),
          CountBadge(count),
        ],
      ),
    );
  }
}

class _Labels extends StatelessWidget {
  const _Labels({required this.title, required this.subtitle, this.monoTitle = false, this.monoSubtitle = true});

  final String title;
  final String? subtitle;
  final bool monoTitle;
  final bool monoSubtitle;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: monoTitle ? 12.5 : 13.5,
            fontFamily: monoTitle ? AppTheme.mono : null,
            color: c.text,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: monoSubtitle ? AppTheme.mono : null,
              fontSize: monoSubtitle ? 11.5 : 12,
              color: c.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class _SubscriptionTile extends ConsumerWidget {
  const _SubscriptionTile({
    required this.subscription,
    required this.status,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final SubscriptionConfig subscription;

  /// Broker status; `null` while offline or when switched off.
  final SubscriptionStatus? status;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final s = subscription;

    final statusIcon = switch (status) {
      SubscriptionStatus.pending => Tooltip(
        message: l10n.subscriptionPending,
        child: const SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      SubscriptionStatus.failed => Tooltip(
        message: l10n.subscriptionRejected,
        child: Icon(Icons.error_outline, size: 14, color: c.danger),
      ),
      _ => null,
    };

    return Opacity(
      opacity: s.enabled ? 1 : 0.6,
      child: SelectableCard(
        key: Key('subscription-${s.id}'),
        selected: selected,
        onTap: onTap,
        child: Row(
          children: [
            Swatch(Color(s.color)),
            const SizedBox(width: 10),
            Expanded(
              child: _Labels(title: s.label, subtitle: s.hasAlias ? s.topic : null, monoTitle: !s.hasAlias),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CountBadge(count),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (s.options.userProperties.isNotEmpty) ...[
                      Tooltip(
                        message: l10n.hasUserProperties,
                        child: Icon(Icons.sell_outlined, size: 12, color: c.muted),
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (statusIcon != null) ...[statusIcon, const SizedBox(width: 4)],
                    Text(
                      s.enabled ? l10n.qosLabel(s.qos) : l10n.paused,
                      style: TextStyle(fontSize: 11, color: c.muted),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(
              width: 30,
              height: 32,
              child: PopupMenuButton<_MenuAction>(
                tooltip: l10n.moreActions,
                padding: EdgeInsets.zero,
                iconSize: 18,
                icon: Icon(Icons.more_vert, color: c.muted),
                onSelected: (action) => _onMenu(context, ref, s, action),
                itemBuilder: (context) => _menuItems(l10n, s),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<PopupMenuEntry<_MenuAction>> _menuItems(AppLocalizations l10n, SubscriptionConfig s) => [
  menuItem(value: _MenuAction.edit, icon: Icons.edit_outlined, label: l10n.edit),
  menuItem(
    key: Key('subscriptionToggle-${s.id}'),
    value: _MenuAction.toggle,
    icon: s.enabled ? Icons.pause_circle_outline : Icons.play_circle_outline,
    label: s.enabled ? l10n.pauseSubscription : l10n.resumeSubscription,
  ),
  const PopupMenuDivider(height: 9),
  menuItem(value: _MenuAction.delete, icon: Icons.delete_outline, label: l10n.delete, danger: true),
];

Future<void> _onMenu(BuildContext context, WidgetRef ref, SubscriptionConfig s, _MenuAction? action) async {
  switch (action) {
    case _MenuAction.edit:
      await showSubscriptionDialog(context, connectionId: s.connectionId, existing: s);
    case _MenuAction.toggle:
      await ref.read(subscriptionRepositoryProvider).setEnabled(s.id!, !s.enabled);
    case _MenuAction.delete:
      await _confirmDelete(context, ref, s);
    case null:
      break;
  }
}

/// Phone filter row: "All · n", one chip per subscription and a dashed
/// "+" chip. Long-press a chip for Edit / Pause / Delete.
class SubscriptionChips extends ConsumerWidget {
  const SubscriptionChips({super.key, required this.connectionId});

  final int connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final subs = ref.watch(subscriptionsProvider(connectionId)).value ?? const <SubscriptionConfig>[];
    final selectedId = ref.watch(selectedSubscriptionIdProvider);
    final selected = subs.any((s) => s.id == selectedId) ? selectedId : null;
    final counts = ref.watch(topicCountsProvider(connectionId)).value ?? const <String, int>{};
    final statuses = ref.watch(subscriptionSyncProvider);
    void select(int? id) => ref.read(selectedSubscriptionIdProvider.notifier).select(id);

    Widget chip({
      Key? key,
      required bool on,
      required Widget label,
      required VoidCallback onTap,
      void Function(Offset)? onMenu,
      bool dimmed = false,
    }) =>
        Opacity(
          opacity: dimmed ? 0.55 : 1,
          child: GestureDetector(
            onLongPressStart: onMenu == null ? null : (d) => onMenu(d.globalPosition),
            onSecondaryTapDown: onMenu == null ? null : (d) => onMenu(d.globalPosition),
            child: Material(
              key: key,
              color: on ? c.accentSoft : c.panel,
              shape: StadiumBorder(side: BorderSide(color: on ? c.accent : c.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                      color: on ? c.accent : c.text,
                    ),
                    child: label,
                  ),
                ),
              ),
            ),
          ),
        );

    Future<void> menuFor(SubscriptionConfig s, Offset at) async {
      final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
      final action = await showMenu<_MenuAction>(
        context: context,
        position: RelativeRect.fromRect(at & const Size(1, 1), Offset.zero & overlay.size),
        items: _menuItems(l10n, s),
      );
      if (context.mounted) await _onMenu(context, ref, s, action);
    }

    return Container(
      height: 56,
      decoration: BoxDecoration(color: c.panel, border: Border(bottom: BorderSide(color: c.line))),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        children: [
          chip(
            key: const Key('chipAll'),
            on: selected == null,
            label: Text('${l10n.directionAll} · ${countMatching(counts, null)}'),
            onTap: () => select(null),
          ),
          for (final s in subs) ...[
            const SizedBox(width: 8),
            chip(
              key: Key('chip-${s.id}'),
              on: s.id == selected,
              dimmed: !s.enabled,
              onTap: () => select(s.id),
              onMenu: (at) => menuFor(s, at),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Swatch(Color(s.color), size: 9),
                  const SizedBox(width: 6),
                  Text(s.label, style: s.hasAlias ? null : const TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5)),
                  if (statuses[s.id] == SubscriptionStatus.failed) ...[
                    const SizedBox(width: 6),
                    Tooltip(
                      message: l10n.subscriptionRejected,
                      child: Icon(Icons.error_outline, size: 14, color: c.danger),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(width: 8),
          Tooltip(
            message: l10n.newSubscription,
            child: InkResponse(
              onTap: () => showSubscriptionDialog(context, connectionId: connectionId),
              radius: 20,
              child: CustomPaint(
                painter: _DashedCircle(color: c.muted),
                child: SizedBox.square(dimension: 36, child: Icon(Icons.add, size: 18, color: c.text)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedCircle extends CustomPainter {
  _DashedCircle({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = size.width / 2 - 0.5;
    const dashes = 18;
    for (var i = 0; i < dashes; i++) {
      final start = i * 2 * 3.14159265 / dashes;
      canvas.drawArc(Rect.fromCircle(center: size.center(Offset.zero), radius: r), start, 3.14159265 / dashes, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCircle old) => old.color != color;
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
        style: (small ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium)?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
