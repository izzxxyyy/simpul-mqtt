import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

import '../../core/mqtt/mqtt5_types.dart';
import '../../core/widgets/form_parts.dart';
import '../../core/widgets/panel_parts.dart';
import '../../core/widgets/user_properties_editor.dart';
import '../../l10n/app_localizations.dart';
import '../connections/connection_config.dart';
import '../connections/connection_repository.dart';
import '../session/session_controller.dart';
import '../subscriptions/subscription_config.dart';
import '../subscriptions/subscription_form_dialog.dart';
import '../subscriptions/subscription_repository.dart';
import '../subscriptions/subscription_validator.dart';
import 'message_log.dart';
import 'message_repository.dart';
import 'payload_codec.dart';

/// Formats offered when publishing (auto has no meaning here).
const publishFormats = [PayloadFormat.json, PayloadFormat.text, PayloadFormat.hex, PayloadFormat.base64];

/// Topic, QoS, retain, format and payload, with a Send button
/// (also Ctrl/Cmd+Enter in the payload).
class PublishBar extends ConsumerStatefulWidget {
  const PublishBar({super.key, required this.connectionId, this.compact = false});

  final int connectionId;

  /// Phone layout: topic with a "QoS n" options button, then the payload
  /// and a round send button. QoS, retain, format, Meta and history move
  /// into a bottom sheet.
  final bool compact;

  @override
  ConsumerState<PublishBar> createState() => _PublishBarState();
}

class _PublishBarState extends ConsumerState<PublishBar> {
  final _topic = TextEditingController();
  final _payload = TextEditingController();
  int _qos = 0;
  bool _retain = false;
  PayloadFormat _format = PayloadFormat.json;
  String? _topicError;
  String? _payloadError;
  bool _sending = false;

  // MQTT 5 "Meta" properties
  bool _showMeta = false;
  final _contentType = TextEditingController();
  final _responseTopic = TextEditingController();
  final _correlation = TextEditingController();
  final _messageExpiry = TextEditingController();
  final _topicAlias = TextEditingController();
  bool _payloadFormatIndicator = false;
  List<UserProperty> _userProperties = const [];

  bool get _isV5 =>
      ref.read(connectionsProvider).value?.where((c) => c.id == widget.connectionId).firstOrNull?.mqttVersion ==
      MqttVersion.v5;

  /// The Meta card's values; `null` on 3.1.1 or when nothing is set.
  MessageProperties? get _properties {
    if (!_isV5) return null;
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    int? number(TextEditingController c) {
      final v = parseOptionalInt(c.text);
      return v == null || v < 0 ? null : v;
    }

    final p = MessageProperties(
      payloadFormatIndicator: _payloadFormatIndicator ? true : null,
      messageExpiryInterval: number(_messageExpiry),
      contentType: text(_contentType),
      responseTopic: text(_responseTopic),
      correlationData: text(_correlation) == null ? null : utf8.encode(_correlation.text.trim()),
      userProperties: _userProperties,
      topicAlias: number(_topicAlias),
    );
    return p.isEmpty ? null : p;
  }

  @override
  void initState() {
    super.initState();
    _payload.addListener(() => setState(() {})); // live JSON warning
    _fillTopicFrom(ref.read(selectedSubscriptionIdProvider));
  }

  @override
  void dispose() {
    for (final c in [_topic, _payload, _contentType, _responseTopic, _correlation, _messageExpiry, _topicAlias]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Selecting a subscription without wildcards fills the topic.
  void _fillTopicFrom(int? subscriptionId) {
    final subs = ref.read(subscriptionsProvider(widget.connectionId)).value ?? const [];
    final sub = subs.where((s) => s.id == subscriptionId).firstOrNull;
    if (sub != null && !sub.topic.contains('+') && !sub.topic.contains('#')) {
      _topic.text = sub.topic;
      _topicError = null;
    }
  }

  /// Offers what was sent before on this connection; picking one fills the
  /// whole bar.
  Future<void> _pickHistory(BuildContext buttonContext) async {
    final l10n = AppLocalizations.of(context);
    final recent = await ref.read(messageRepositoryProvider).recentOutgoing(widget.connectionId);
    if (!mounted || !buttonContext.mounted) return;
    final box = buttonContext.findRenderObject()! as RenderBox;
    final overlay = Overlay.of(buttonContext).context.findRenderObject()! as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(Offset.zero, ancestor: overlay),
        box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );
    final mono = Theme.of(context).textTheme.bodySmall?.copyWith(fontFamily: AppTheme.mono);
    final picked = await showMenu<StoredMessage>(
      context: context,
      position: position,
      constraints: const BoxConstraints(maxWidth: 420),
      items: recent.isEmpty
          ? [PopupMenuItem(enabled: false, child: Text(l10n.payloadHistoryEmpty))]
          : [
              for (final m in recent)
                PopupMenuItem(
                  value: m,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        m.topic,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: mono?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        formatPayload(m.payload, PayloadFormat.auto, maxBytes: 200).text.replaceAll('\n', ' '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: mono,
                      ),
                    ],
                  ),
                ),
            ],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _topic.text = picked.topic;
      _qos = picked.qos;
      _retain = picked.retain;
      _topicError = null;
      _payloadError = null;
      try {
        final text = utf8.decode(picked.payload);
        _format = isValidJson(text) ? PayloadFormat.json : PayloadFormat.text;
        _payload.text = text;
      } on FormatException {
        _format = PayloadFormat.hex;
        _payload.text = formatPayload(picked.payload, PayloadFormat.hex).text;
      }
    });
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _topicError = null;
      _payloadError = null;
      _sending = true;
    });
    try {
      await ref
          .read(messageLogProvider.notifier)
          .publish(
            connectionId: widget.connectionId,
            topic: _topic.text,
            payload: _payload.text,
            format: _format,
            qos: _qos,
            retain: _retain,
            properties: _properties,
          );
    } on PublishException catch (e) {
      if (!mounted) return;
      setState(() {
        switch (e.error) {
          case PublishError.topic:
            final err = TopicError.values.asNameMap()[e.detail];
            _topicError = err == TopicError.wildcard
                ? l10n.errPublishWildcard
                : l10n.topicError(err ?? TopicError.required);
          case PublishError.payload:
            _payloadError = l10n.errPayloadInvalid(l10n.payloadFormat(_format));
          case PublishError.notConnected:
            _payloadError = l10n.connectToPublish;
          case PublishError.failed:
            _payloadError = l10n.publishFailed;
        }
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _metaCard(AppLocalizations l10n) {
    InputDecoration deco(String label) => InputDecoration(isDense: true, labelText: label);
    Widget pair(Widget a, Widget b) => Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: 8),
        Expanded(child: b),
      ],
    );
    return Card(
      key: const Key('publishMetaCard'),
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            pair(
              TextField(
                key: const Key('metaContentType'),
                controller: _contentType,
                decoration: deco(l10n.fieldContentType),
              ),
              TextField(
                key: const Key('metaResponseTopic'),
                controller: _responseTopic,
                decoration: deco(l10n.fieldResponseTopic),
              ),
            ),
            const SizedBox(height: 8),
            pair(
              TextField(
                key: const Key('metaCorrelation'),
                controller: _correlation,
                decoration: deco(l10n.fieldCorrelationData),
              ),
              pair(
                TextField(
                  controller: _messageExpiry,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: deco(l10n.fieldMessageExpiry),
                ),
                TextField(
                  controller: _topicAlias,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: deco(l10n.fieldTopicAlias),
                ),
              ),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.fieldPayloadFormatIndicator),
              value: _payloadFormatIndicator,
              onChanged: (v) => setState(() => _payloadFormatIndicator = v),
            ),
            UserPropertiesEditor(
              keyPrefix: 'metaProp',
              initial: _userProperties,
              onChanged: (v) => _userProperties = v,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(selectedSubscriptionIdProvider, (_, next) => _fillTopicFrom(next));
    final session = ref.watch(sessionControllerProvider);
    final online = session.connectionId == widget.connectionId && session.status == ConnectionStatus.connected;
    final isV5 =
        ref.watch(connectionsProvider).value?.where((c) => c.id == widget.connectionId).firstOrNull?.mqttVersion ==
        MqttVersion.v5;
    final jsonWarning = _format == PayloadFormat.json && _payload.text.trim().isNotEmpty && !isValidJson(_payload.text);

    final c = AppColors.of(context);
    final labelStyle = TextStyle(fontSize: 12, color: c.muted);

    final topicField = _Boxed(
      error: _topicError != null,
      child: Row(
        children: [
          Text(l10n.fieldTopic, style: labelStyle),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('publishTopic'),
              controller: _topic,
              style: TextStyle(fontFamily: AppTheme.mono, fontSize: 13, color: c.text),
              decoration: const InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onChanged: (_) {
                if (_topicError != null) setState(() => _topicError = null);
              },
            ),
          ),
        ],
      ),
    );

    Widget dropdown<T>({
      required Key key,
      required String label,
      required T value,
      required List<DropdownMenuItem<T>> items,
      required ValueChanged<T?> onChanged,
    }) => _Boxed(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: labelStyle),
          const SizedBox(width: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              // Styled like the popup menus: rounded, raised fill, soft shadow.
              dropdownColor: menuFill(context),
              borderRadius: menuRadius,
              elevation: 8,
              menuMaxHeight: 360,
              key: key,
              value: value,
              isDense: true,
              focusColor: Colors.transparent,
              // Regular weight in the list, bold for the chosen value.
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13.5, color: c.text, fontFamily: AppTheme.sans),
              selectedItemBuilder: (context) => [
                for (final item in items)
                  DefaultTextStyle.merge(
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    child: item.child,
                  ),
              ],
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );

    final options = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        dropdown<int>(
          key: const Key('publishQos'),
          label: l10n.fieldQos,
          value: _qos,
          items: [
            for (final q in [0, 1, 2]) DropdownMenuItem(value: q, child: Text('$q')),
          ],
          onChanged: (v) => setState(() => _qos = v ?? _qos),
        ),
        _Boxed(
          onTap: () => setState(() => _retain = !_retain),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 18,
                child: Checkbox(
                  key: const Key('publishRetain'),
                  value: _retain,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  onChanged: (v) => setState(() => _retain = v ?? false),
                ),
              ),
              const SizedBox(width: 6),
              Text(l10n.retain, style: TextStyle(fontSize: 13, color: c.text)),
            ],
          ),
        ),
        dropdown<PayloadFormat>(
          key: const Key('publishFormat'),
          label: l10n.fieldFormat,
          value: _format,
          items: [for (final f in publishFormats) DropdownMenuItem(value: f, child: Text(l10n.payloadFormat(f)))],
          onChanged: (v) => setState(() {
            _format = v ?? _format;
            _payloadError = null;
          }),
        ),
        if (isV5)
          Tooltip(
            message: l10n.metaTooltip,
            child: _Boxed(
              key: const Key('publishMeta'),
              selected: _showMeta,
              onTap: () => setState(() => _showMeta = !_showMeta),
              child: Text(
                '${l10n.metaButton} (v5)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _showMeta ? c.accent : c.text),
              ),
            ),
          ),
        Builder(
          builder: (buttonContext) => Tooltip(
            message: l10n.payloadHistory,
            child: _Boxed(
              key: const Key('publishHistory'),
              onTap: () => _pickHistory(buttonContext),
              child: Icon(Icons.history, size: 17, color: c.text),
            ),
          ),
        ),
      ],
    );

    final payloadField = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): _send,
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): _send,
      },
      child: TextField(
        key: const Key('publishPayload'),
        controller: _payload,
        minLines: 3,
        maxLines: 6,
        style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, height: 1.5, color: c.text),
        decoration: InputDecoration(
          hintText: l10n.fieldPayload,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          suffixIcon: _prettyButton(l10n, c),
          suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          errorText: _payloadError,
          helperText: jsonWarning ? l10n.invalidJsonWarning : null,
          helperStyle: TextStyle(color: c.warn),
        ),
      ),
    );

    final sendButton = Tooltip(
      message: online ? l10n.send : l10n.connectToPublish,
      child: SizedBox(
        width: 96,
        child: FilledButton(
          key: const Key('publishSend'),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            disabledBackgroundColor: c.raised,
            disabledForegroundColor: c.muted,
          ),
          onPressed: online && !_sending ? _send : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.send, size: 18),
              const SizedBox(height: 4),
              Text(l10n.send, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );

    if (widget.compact) {
      return _compactBar(l10n, c, online: online, isV5: isV5, jsonWarning: jsonWarning);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth < 620
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [topicField, const SizedBox(height: 8), options],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: topicField),
                      const SizedBox(width: 8),
                      options,
                    ],
                  ),
          ),
          if (_topicError != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 10),
              child: Text(_topicError!, style: TextStyle(fontSize: 12, color: c.danger)),
            ),
          if (isV5 && _showMeta) _metaCard(l10n),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: payloadField),
                const SizedBox(width: 8),
                Padding(
                  padding: EdgeInsets.only(bottom: (_payloadError != null || jsonWarning) ? 22 : 0),
                  child: sendButton,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The payload as a JSON object or array, or `null` when it is not one.
  Object? get _payloadJson {
    final text = _payload.text.trim();
    if (!text.startsWith('{') && !text.startsWith('[')) return null;
    try {
      final v = jsonDecode(text);
      return v is Map || v is List ? v : null;
    } on FormatException {
      return null;
    }
  }

  static const _indent = JsonEncoder.withIndent('  ');

  /// Indents a JSON object/array payload, or folds it back onto one line.
  void _togglePretty() {
    final v = _payloadJson;
    if (v == null) return;
    final pretty = _indent.convert(v);
    _payload.text = _payload.text.trim() == pretty ? jsonEncode(v) : pretty;
  }

  /// `{ }` button inside the payload field; only for JSON objects and arrays.
  Widget? _prettyButton(AppLocalizations l10n, AppColors c) {
    if (_payloadJson == null) return null;
    final isPretty = _payload.text.contains('\n');
    return Align(
      alignment: Alignment.topRight,
      widthFactor: 1,
      heightFactor: 1,
      child: IconButton(
        key: const Key('payloadPretty'),
        tooltip: isPretty ? l10n.compactJson : l10n.prettyJson,
        iconSize: 17,
        visualDensity: VisualDensity.compact,
        color: isPretty ? c.accent : c.muted,
        icon: Icon(isPretty ? Icons.short_text : Icons.data_object),
        onPressed: _togglePretty,
      ),
    );
  }

  Widget _compactBar(
    AppLocalizations l10n,
    AppColors c, {
    required bool online,
    required bool isV5,
    required bool jsonWarning,
  }) {
    final topic = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(8),
        border: _topicError == null ? null : Border.all(color: c.danger),
      ),
      child: Row(
        children: [
          Text(l10n.fieldTopic, style: TextStyle(fontSize: 12, color: c.muted)),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              key: const Key('publishTopic'),
              controller: _topic,
              style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, color: c.text),
              decoration: const InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onChanged: (_) {
                if (_topicError != null) setState(() => _topicError = null);
              },
            ),
          ),
        ],
      ),
    );

    final optionsButton = Builder(
      builder: (buttonContext) => OutlinedButton(
        key: const Key('publishOptions'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.only(left: 10, right: 6),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontFamily: AppTheme.sans, fontSize: 12, fontWeight: FontWeight.w600),
        ),
        onPressed: () => _openOptions(buttonContext, l10n, isV5: isV5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text([l10n.qosLabel(_qos), if (_retain) 'R'].join(' · ')),
            const SizedBox(width: 2),
            const Icon(Icons.expand_more, size: 18),
          ],
        ),
      ),
    );

    final payload = TextField(
      key: const Key('publishPayload'),
      controller: _payload,
      minLines: 2,
      maxLines: 5,
      style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, height: 1.5, color: c.text),
      decoration: InputDecoration(
        hintText: l10n.fieldPayload,
        fillColor: c.panel,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        suffixIcon: _prettyButton(l10n, c),
        suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        errorText: _payloadError,
        helperText: jsonWarning ? l10n.invalidJsonWarning : null,
        helperStyle: TextStyle(color: c.warn),
      ),
    );

    final send = Tooltip(
      message: online ? l10n.send : l10n.connectToPublish,
      child: FilledButton(
        key: const Key('publishSend'),
        style: FilledButton.styleFrom(
          fixedSize: const Size(48, 48),
          minimumSize: const Size(48, 48),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          disabledBackgroundColor: c.raised,
          disabledForegroundColor: c.muted,
        ),
        onPressed: online && !_sending ? _send : null,
        child: const Icon(Icons.send, size: 20),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: topic),
                const SizedBox(width: 8),
                optionsButton,
              ],
            ),
            if (_topicError != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 10),
                child: Text(_topicError!, style: TextStyle(fontSize: 12, color: c.danger)),
              ),
            if (isV5 && _showMeta) _metaCard(l10n),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: payload),
                const SizedBox(width: 8),
                Padding(
                  padding: EdgeInsets.only(bottom: (_payloadError != null || jsonWarning) ? 22 : 0),
                  child: send,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// QoS, retain, format, Meta (v5) and payload history for the phone bar.
  Future<void> _openOptions(BuildContext buttonContext, AppLocalizations l10n, {required bool isV5}) async {
    var pickHistory = false;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.of(context).panel,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, update) {
          final c = AppColors.of(sheetContext);
          void change(VoidCallback fn) {
            setState(fn);
            update(() {});
          }

          Widget label(String text) => Text(
            text,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.text),
          );

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label(l10n.fieldQos),
                  const SizedBox(height: 8),
                  PillSegments<int>(
                    key: const Key('publishQos'),
                    values: const [0, 1, 2],
                    labels: const ['0', '1', '2'],
                    selected: _qos,
                    expand: true,
                    height: 34,
                    fontSize: 13,
                    onChanged: (v) => change(() => _qos = v),
                  ),
                  const SizedBox(height: 16),
                  label(l10n.fieldFormat),
                  const SizedBox(height: 8),
                  PillSegments<PayloadFormat>(
                    key: const Key('publishFormat'),
                    values: publishFormats,
                    labels: [for (final f in publishFormats) l10n.payloadFormat(f)],
                    selected: _format,
                    expand: true,
                    height: 34,
                    fontSize: 13,
                    onChanged: (v) => change(() {
                      _format = v;
                      _payloadError = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                  CheckRow(
                    checkboxKey: const Key('publishRetain'),
                    label: l10n.retain,
                    value: _retain,
                    onChanged: (v) => change(() => _retain = v),
                  ),
                  if (isV5)
                    CheckRow(
                      checkboxKey: const Key('publishMeta'),
                      label: l10n.metaTooltip,
                      value: _showMeta,
                      onChanged: (v) => change(() => _showMeta = v),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('publishHistory'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                    onPressed: () {
                      pickHistory = true;
                      Navigator.pop(sheetContext);
                    },
                    icon: const Icon(Icons.history, size: 18),
                    label: Text(l10n.payloadHistory),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (pickHistory && buttonContext.mounted) await _pickHistory(buttonContext);
  }
}

/// 36-px bordered box holding one publish control, as in the mockup.
class _Boxed extends StatelessWidget {
  const _Boxed({super.key, required this.child, this.onTap, this.selected = false, this.error = false});

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final border = error ? c.danger : (selected ? c.accent : c.line);
    return Material(
      color: selected ? c.accentSoft : c.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          // Shrink to the content (a bare alignment would fill the width).
          child: Align(alignment: Alignment.centerLeft, widthFactor: 1, child: child),
        ),
      ),
    );
  }
}
