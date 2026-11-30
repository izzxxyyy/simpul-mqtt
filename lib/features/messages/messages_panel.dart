import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/files/file_access.dart';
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
  const MessagesPanel({super.key, required this.connectionId});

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
    final connection = ref
        .read(connectionsProvider)
        .value
        ?.where((c) => c.id == query.connectionId)
        .firstOrNull;
    final name = connection?.name ?? 'messages';
    try {
      final all = await ref.read(messageRepositoryProvider).fetchAll(query);
      final text = exportMessages(all.where(_matches).toList(), format, connectionName: name);
      final stamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
      final safeName = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
      final path = await ref.read(fileAccessProvider).save(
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
        children: [
          _Header(title: l10n.messages),
          Expanded(child: _Hint(text: l10n.messagesNoConnection)),
        ],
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
        _Header(
          title: l10n.messages,
          subtitle: selected == null ? l10n.allMessages : selected.label,
          count: messages.hasValue ? shown.length : null,
          onClear: all.isEmpty ? null : () => _confirmClear(context, ref, query),
          onExport: all.isEmpty ? null : (format) => _export(query, format),
        ),
        _Toolbar(
          search: _search,
          direction: _direction,
          onDirection: (d) => setState(() => _direction = d),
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
        const Divider(height: 1),
        PublishBar(connectionId: id),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.search, required this.direction, required this.onDirection});

  final TextEditingController search;
  final MessageDirection direction;
  final ValueChanged<MessageDirection> onDirection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final field = TextField(
      key: const Key('messageSearch'),
      controller: search,
      decoration: InputDecoration(
        isDense: true,
        hintText: l10n.searchHint,
        prefixIcon: const Icon(Icons.search, size: 18),
        suffixIcon: search.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.clear,
                icon: const Icon(Icons.close, size: 18),
                onPressed: search.clear,
              ),
      ),
    );
    final segments = SegmentedButton<MessageDirection>(
      key: const Key('messageDirection'),
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        ButtonSegment(value: MessageDirection.all, label: Text(l10n.directionAll)),
        ButtonSegment(value: MessageDirection.incoming, label: Text(l10n.directionIn)),
        ButtonSegment(value: MessageDirection.outgoing, label: Text(l10n.directionOut)),
      ],
      selected: {direction},
      onSelectionChanged: (v) => onDirection(v.first),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth < 520
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [field, const SizedBox(height: 6), segments],
              )
            : Row(children: [Expanded(child: field), const SizedBox(width: 12), segments]),
      ),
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

class _Header extends StatelessWidget {
  const _Header({required this.title, this.subtitle, this.count, this.onClear, this.onExport});

  final String title;
  final String? subtitle;
  final int? count;
  final VoidCallback? onClear;
  final ValueChanged<ExportFormat>? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(color: muted, letterSpacing: 0.8),
          ),
          if (subtitle != null) ...[
            const SizedBox(width: 12),
            Flexible(
              child: Text(subtitle!,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
            ),
          ],
          if (count != null) ...[
            const SizedBox(width: 8),
            Text(l10n.messageCount(count!), style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ],
          const Spacer(),
          if (subtitle != null) ...[
            PopupMenuButton<ExportFormat>(
              tooltip: l10n.exportMessages,
              enabled: onExport != null,
              icon: const Icon(Icons.download_outlined),
              onSelected: onExport,
              itemBuilder: (context) => [
                PopupMenuItem(value: ExportFormat.json, child: Text(l10n.exportAsJson)),
                PopupMenuItem(value: ExportFormat.csv, child: Text(l10n.exportAsCsv)),
              ],
            ),
            IconButton(
              tooltip: l10n.clear,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: onClear,
            ),
          ],
        ],
      ),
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
    final timeFormat =
        (ref.watch(settingsControllerProvider).value ?? const AppSettings()).timeFormat;
    final format = DateFormat(timeFormat == TimeFormat.time ? 'HH:mm:ss.SSS' : 'yyyy-MM-dd HH:mm:ss.SSS');
    return SelectionArea(
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        itemCount: messages.length,
        itemBuilder: (context, i) {
          final m = messages[messages.length - 1 - i];
          final sub = subscriptions.where((s) => topicMatches(s.topic, m.topic)).firstOrNull;
          return _MessageTile(
            key: ValueKey(m.id),
            message: m,
            subscription: sub,
            time: format.format(m.time),
          );
        },
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({super.key, required this.message, required this.subscription, required this.time});

  final StoredMessage message;

  /// First subscription whose filter matches; gives the colour and format.
  final SubscriptionConfig? subscription;
  final String time;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final m = message;
    final accent = subscription == null ? scheme.outline : Color(subscription!.color);
    final shown = formatPayload(
      m.payload,
      m.outgoing ? PayloadFormat.auto : (subscription?.payloadFormat ?? PayloadFormat.auto),
    );
    final mono = theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace');
    final meta = [
      l10n.qosLabel(m.qos),
      if (m.retain) l10n.retained,
      if (shown.shownAs != PayloadFormat.text) l10n.payloadFormat(shown.shownAs),
      time,
    ].join(' · ');

    return Align(
      alignment: m.outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          decoration: BoxDecoration(
            color: m.outgoing ? scheme.primaryContainer : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border(left: BorderSide(color: accent, width: 4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(m.outgoing ? Icons.north_east : Icons.south_west, size: 14, color: accent),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(m.topic, style: mono?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  if (m.properties != null)
                    IconButton(
                      tooltip: l10n.messageDetails,
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => showMessageDetails(context, m),
                    ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: l10n.copyPayload,
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.copy_outlined),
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
              const SizedBox(height: 2),
              Text(meta, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
              if (shown.text.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(shown.text, style: mono),
              ],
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
