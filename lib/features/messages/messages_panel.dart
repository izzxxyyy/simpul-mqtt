import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

import '../../core/files/file_access.dart';
import '../../core/widgets/panel_parts.dart';
import '../../l10n/app_localizations.dart';
import '../connections/connection_repository.dart';
import '../settings/app_settings.dart';
import '../settings/settings_controller.dart';
import '../subscriptions/subscription_config.dart';
import '../subscriptions/subscription_form_dialog.dart' show SubscriptionLabels;
import '../subscriptions/subscription_repository.dart';
import 'message_details_dialog.dart';
import 'message_log.dart';
import 'message_export.dart';
import 'message_repository.dart';
import 'payload_codec.dart';
import 'publish_bar.dart';
import 'topic_match.dart';

/// Which direction the list shows.
enum MessageDirection { all, incoming, outgoing }

/// Search and direction filter applied on top of the subscription filter.
bool matchesView(StoredMessage m, {String search = '', MessageDirection direction = MessageDirection.all}) {
  if (direction == MessageDirection.incoming && m.outgoing) return false;
  if (direction == MessageDirection.outgoing && !m.outgoing) return false;
  final q = search.trim().toLowerCase();
  if (q.isEmpty) return true;
  if (m.topic.toLowerCase().contains(q)) return true;
  return utf8.decode(m.payload, allowMalformed: true).toLowerCase().contains(q);
}

/// Messages of [connectionId] (all, or those matching the selected
/// subscription), newest at the bottom, with search, a direction filter,
/// export, and the publish bar underneath.
class MessagesPanel extends ConsumerStatefulWidget {
  const MessagesPanel({super.key, required this.connectionId, this.compact = false});

  /// Phone layout: a slim search row and the compact publish bar.
  final bool compact;

  /// `null` when no connection is selected.
  final int? connectionId;

  @override
  ConsumerState<MessagesPanel> createState() => _MessagesPanelState();
}

class _MessagesPanelState extends ConsumerState<MessagesPanel> {
  final _search = TextEditingController();
  MessageDirection _direction = MessageDirection.all;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(StoredMessage m) => matchesView(m, search: _search.text, direction: _direction);

  Future<void> _export(MessageQuery query, ExportFormat format) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final connection = ref.read(connectionsProvider).value?.where((c) => c.id == query.connectionId).firstOrNull;
    final name = connection?.name ?? 'messages';
    try {
      final all = await ref.read(messageRepositoryProvider).fetchAll(query);
      final text = exportMessages(all.where(_matches).toList(), format, connectionName: name);
      final stamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
      final safeName = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
      final path = await ref
          .read(fileAccessProvider)
          .save(
            fileName: '$safeName-messages-$stamp.${exportExtension(format)}',
            bytes: utf8.encode(text),
            mimeType: format == ExportFormat.json ? 'application/json' : 'text/csv',
          );
      if (path != null) messenger.showSnackBar(SnackBar(content: Text(l10n.savedTo(path))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.connectionId;
    if (id == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Expanded(child: _Hint(text: l10n.messagesNoConnection))],
      );
    }

    final subs = ref.watch(subscriptionsProvider(id)).value ?? const <SubscriptionConfig>[];
    final selectedId = ref.watch(selectedSubscriptionIdProvider);
    final selected = subs.where((s) => s.id == selectedId).firstOrNull;
    final query = MessageQuery(id, selected?.topic);
    final messages = ref.watch(messagesProvider(query));
    final all = messages.value ?? const <StoredMessage>[];
    final filtering = _search.text.trim().isNotEmpty || _direction != MessageDirection.all;
    final shown = filtering ? all.where(_matches).toList() : all;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.compact)
          _CompactToolbar(
            search: _search,
            direction: _direction,
            onDirection: (d) => setState(() => _direction = d),
            onClear: all.isEmpty ? null : () => _confirmClear(context, ref, query),
            onExport: all.isEmpty ? null : (format) => _export(query, format),
          )
        else
        _Header(
          title: selected == null ? l10n.allMessages : selected.label,
          topic: selected == null ? l10n.everyTopic : (selected.hasAlias ? selected.topic : null),
          color: selected == null ? AppColors.of(context).accent : Color(selected.color),
          count: messages.hasValue ? shown.length : null,
          search: _search,
          direction: _direction,
          onDirection: (d) => setState(() => _direction = d),
          onClear: all.isEmpty ? null : () => _confirmClear(context, ref, query),
          onExport: all.isEmpty ? null : (format) => _export(query, format),
        ),
        Expanded(
          child: messages.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _Hint(text: '$e'),
            data: (_) => shown.isEmpty
                ? _Hint(text: all.isEmpty ? l10n.noMessagesYet : l10n.noMatches)
                : _MessageList(messages: shown, subscriptions: subs),
          ),
        ),
        PublishBar(connectionId: id, compact: widget.compact),
      ],
    );
  }
}

Future<void> _confirmClear(BuildContext context, WidgetRef ref, MessageQuery query) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.clearMessagesTitle),
      content: Text(query.filter == null ? l10n.clearAllBody : l10n.clearFilteredBody(query.filter!)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.clear),
        ),
      ],
    ),
  );
  if (ok == true) await ref.read(messageLogProvider.notifier).clear(query);
}

/// Current filter (swatch, name, topic, count), then the direction pills,
/// search, export and Clear.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.topic,
    required this.color,
    required this.count,
    required this.search,
    required this.direction,
    required this.onDirection,
    required this.onClear,
    required this.onExport,
  });

  final String title;
  final String? topic;
  final Color color;
  final int? count;
  final TextEditingController search;
  final MessageDirection direction;
  final ValueChanged<MessageDirection> onDirection;
  final VoidCallback? onClear;
  final ValueChanged<ExportFormat>? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);

    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Swatch(color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
        if (topic != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              topic!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12, color: c.muted),
            ),
          ),
        ],
        if (count != null) ...[
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              l10n.messageCount(count!),
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: TextStyle(fontSize: 12, color: c.muted),
            ),
          ),
        ],
      ],
    );

    final pills = PillSegments<MessageDirection>(
      key: const Key('messageDirection'),
      values: MessageDirection.values,
      labels: [l10n.directionAll, l10n.directionIn, l10n.directionOut],
      selected: direction,
      onChanged: onDirection,
    );

    final searchField = SizedBox(
      width: 230,
      height: 34,
      child: TextField(
        key: const Key('messageSearch'),
        controller: search,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          fillColor: c.panel,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          prefixIcon: Icon(Icons.search, size: 16, color: c.muted),
          prefixIconConstraints: const BoxConstraints(minWidth: 32),
          suffixIconConstraints: const BoxConstraints(minWidth: 32),
          suffixIcon: search.text.isEmpty
              ? null
              : IconButton(tooltip: l10n.clear, iconSize: 16, icon: const Icon(Icons.close), onPressed: search.clear),
        ),
      ),
    );

    final export = PopupMenuButton<ExportFormat>(
      tooltip: l10n.exportMessages,
      enabled: onExport != null,
      onSelected: onExport,
      itemBuilder: (context) => [
        menuItem(value: ExportFormat.json, icon: Icons.data_object, label: l10n.exportAsJson),
        menuItem(value: ExportFormat.csv, icon: Icons.table_chart_outlined, label: l10n.exportAsCsv),
      ],
      child: _OutlineBox(child: Icon(Icons.download_outlined, size: 16, color: onExport == null ? c.muted : c.text)),
    );

    final clear = Tooltip(
      message: l10n.clear,
      child: OutlinedButton.icon(
        onPressed: onClear,
        style: OutlinedButton.styleFrom(
          foregroundColor: c.danger,
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        icon: const Icon(Icons.delete_outline, size: 16),
        label: Text(l10n.clear),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final controls = [pills, searchField, export, clear];
          if (box.maxWidth < 900) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heading,
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: controls),
              ],
            );
          }
          return Row(
            children: [
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: heading),
              ),
              const SizedBox(width: 12),
              for (final w in controls) ...[w, if (w != clear) const SizedBox(width: 8)],
            ],
          );
        },
      ),
    );
  }
}

enum _ListAction { exportJson, exportCsv, clear }

/// Phone toolbar: search, direction pills and a menu with export and Clear.
class _CompactToolbar extends StatelessWidget {
  const _CompactToolbar({
    required this.search,
    required this.direction,
    required this.onDirection,
    required this.onClear,
    required this.onExport,
  });

  final TextEditingController search;
  final MessageDirection direction;
  final ValueChanged<MessageDirection> onDirection;
  final VoidCallback? onClear;
  final ValueChanged<ExportFormat>? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final empty = onClear == null;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(color: c.panel, border: Border(bottom: BorderSide(color: c.line))),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 34,
              child: TextField(
                key: const Key('messageSearch'),
                controller: search,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  prefixIcon: Icon(Icons.search, size: 16, color: c.muted),
                  prefixIconConstraints: const BoxConstraints(minWidth: 30),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PillSegments<MessageDirection>(
            key: const Key('messageDirection'),
            values: MessageDirection.values,
            labels: [l10n.directionAll, l10n.directionIn, l10n.directionOut],
            selected: direction,
            fontSize: 12,
            onChanged: onDirection,
          ),
          PopupMenuButton<_ListAction>(
            tooltip: l10n.moreActions,
            icon: Icon(Icons.more_vert, color: c.muted),
            onSelected: (a) => switch (a) {
              _ListAction.exportJson => onExport?.call(ExportFormat.json),
              _ListAction.exportCsv => onExport?.call(ExportFormat.csv),
              _ListAction.clear => onClear?.call(),
            },
            itemBuilder: (context) => [
              menuItem(value: _ListAction.exportJson, icon: Icons.data_object, label: l10n.exportAsJson, enabled: !empty),
              menuItem(value: _ListAction.exportCsv, icon: Icons.table_chart_outlined, label: l10n.exportAsCsv, enabled: !empty),
              const PopupMenuDivider(height: 9),
              menuItem(value: _ListAction.clear, icon: Icons.delete_outline, label: l10n.clear, danger: true, enabled: !empty),
            ],
          ),
        ],
      ),
    );
  }
}

/// 34×34 bordered box, the look of the header's small buttons.
class _OutlineBox extends StatelessWidget {
  const _OutlineBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.line),
      ),
      child: child,
    );
  }
}

/// Newest at the bottom. The list is reversed, so it stays pinned to the
/// newest message while the user is at the bottom.
class _MessageList extends ConsumerWidget {
  const _MessageList({required this.messages, required this.subscriptions});

  final List<StoredMessage> messages;
  final List<SubscriptionConfig> subscriptions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeFormat = (ref.watch(settingsControllerProvider).value ?? const AppSettings()).timeFormat;
    final format = DateFormat(timeFormat == TimeFormat.time ? 'HH:mm:ss.SSS' : 'yyyy-MM-dd HH:mm:ss.SSS');
    return SelectionArea(
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        itemCount: messages.length,
        itemBuilder: (context, i) {
          final m = messages[messages.length - 1 - i];
          final sub = subscriptions.where((s) => topicMatches(s.topic, m.topic)).firstOrNull;
          return _MessageTile(key: ValueKey(m.id), message: m, subscription: sub, time: format.format(m.time));
        },
      ),
    );
  }
}

class _MessageTile extends StatefulWidget {
  const _MessageTile({super.key, required this.message, required this.subscription, required this.time});

  final StoredMessage message;

  /// First subscription whose filter matches; gives the colour and format.
  final SubscriptionConfig? subscription;
  final String time;

  @override
  State<_MessageTile> createState() => _MessageTileState();
}

class _MessageTileState extends State<_MessageTile> {
  /// JSON objects and arrays are shown as received until the user asks
  /// for them indented.
  bool _pretty = false;

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final subscription = widget.subscription;
    final time = widget.time;
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final m = message;
    final accent = subscription == null ? c.muted : Color(subscription.color);
    final shown = formatPayload(
      m.payload,
      m.outgoing ? PayloadFormat.auto : (subscription?.payloadFormat ?? PayloadFormat.auto),
      pretty: _pretty,
    );
    final mono = TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, height: 1.5, color: c.text);

    Widget smallButton({
      Key? key,
      required String tooltip,
      required IconData icon,
      required VoidCallback onPressed,
      bool active = false,
    }) =>
        IconButton(
          key: key,
          tooltip: tooltip,
          visualDensity: VisualDensity.compact,
          iconSize: 15,
          color: active ? c.accent : c.muted,
          constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
          padding: EdgeInsets.zero,
          icon: Icon(icon),
          onPressed: onPressed,
        );

    return Align(
      alignment: m.outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
          decoration: BoxDecoration(
            color: m.outgoing ? c.outBg : c.inBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      m.topic,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, color: c.text),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    time,
                    style: TextStyle(fontFamily: AppTheme.mono, fontSize: 11.5, color: c.muted),
                  ),
                  const SizedBox(width: 2),
                  if (shown.shownAs == PayloadFormat.json)
                    smallButton(
                      key: const Key('prettyToggle'),
                      tooltip: _pretty ? l10n.showRawJson : l10n.prettyJson,
                      icon: _pretty ? Icons.short_text : Icons.data_object,
                      active: _pretty,
                      onPressed: () => setState(() => _pretty = !_pretty),
                    ),
                  if (m.properties != null)
                    smallButton(
                      tooltip: l10n.messageDetails,
                      icon: Icons.info_outline,
                      onPressed: () => showMessageDetails(context, m),
                    ),
                  smallButton(
                    tooltip: l10n.copyPayload,
                    icon: Icons.copy_outlined,
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: shown.text));
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.copied), duration: const Duration(seconds: 1)),
                      );
                    },
                  ),
                ],
              ),
              if (shown.text.isNotEmpty) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(shown.text, style: mono),
                ),
              ],
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  Tag(m.outgoing ? l10n.directionOut : l10n.directionIn),
                  Tag(l10n.qosLabel(m.qos)),
                  if (m.retain) Tag(l10n.retained),
                  if (shown.shownAs != PayloadFormat.text) Tag(l10n.payloadFormat(shown.shownAs)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
