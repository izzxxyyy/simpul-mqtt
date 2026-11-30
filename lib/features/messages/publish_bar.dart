import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/mqtt/mqtt5_types.dart';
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
  const PublishBar({super.key, required this.connectionId});

  final int connectionId;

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
    final mono = Theme.of(context).textTheme.bodySmall?.copyWith(fontFamily: 'monospace');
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
                      Text(m.topic, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: mono?.copyWith(fontWeight: FontWeight.w600)),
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
      await ref.read(messageLogProvider.notifier).publish(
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
          children: [Expanded(child: a), const SizedBox(width: 8), Expanded(child: b)],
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
                  decoration: deco(l10n.fieldContentType)),
              TextField(
                  key: const Key('metaResponseTopic'),
                  controller: _responseTopic,
                  decoration: deco(l10n.fieldResponseTopic)),
            ),
            const SizedBox(height: 8),
            pair(
              TextField(
                  key: const Key('metaCorrelation'),
                  controller: _correlation,
                  decoration: deco(l10n.fieldCorrelationData)),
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
    final theme = Theme.of(context);
    ref.listen(selectedSubscriptionIdProvider, (_, next) => _fillTopicFrom(next));
    final session = ref.watch(sessionControllerProvider);
    final online = session.connectionId == widget.connectionId &&
        session.status == ConnectionStatus.connected;
    final isV5 = ref
            .watch(connectionsProvider)
            .value
            ?.where((c) => c.id == widget.connectionId)
            .firstOrNull
            ?.mqttVersion ==
        MqttVersion.v5;
    final jsonWarning = _format == PayloadFormat.json &&
        _payload.text.trim().isNotEmpty &&
        !isValidJson(_payload.text);

    final topicField = TextField(
      key: const Key('publishTopic'),
      controller: _topic,
      style: const TextStyle(fontFamily: 'monospace'),
      decoration: InputDecoration(
        labelText: l10n.fieldTopic,
        isDense: true,
        errorText: _topicError,
      ),
      onChanged: (_) {
        if (_topicError != null) setState(() => _topicError = null);
      },
    );
    final options = Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DropdownButton<int>(
          key: const Key('publishQos'),
          value: _qos,
          underline: const SizedBox(),
          items: [for (final q in [0, 1, 2]) DropdownMenuItem(value: q, child: Text(l10n.qosLabel(q)))],
          onChanged: (v) => setState(() => _qos = v ?? _qos),
        ),
        FilterChip(
          key: const Key('publishRetain'),
          label: Text(l10n.retain),
          selected: _retain,
          onSelected: (v) => setState(() => _retain = v),
        ),
        if (isV5)
          FilterChip(
            key: const Key('publishMeta'),
            tooltip: l10n.metaTooltip,
            label: Text(l10n.metaButton),
            selected: _showMeta,
            onSelected: (v) => setState(() => _showMeta = v),
          ),
        Builder(
          builder: (buttonContext) => IconButton(
            key: const Key('publishHistory'),
            tooltip: l10n.payloadHistory,
            icon: const Icon(Icons.history),
            onPressed: () => _pickHistory(buttonContext),
          ),
        ),
        DropdownButton<PayloadFormat>(
          key: const Key('publishFormat'),
          value: _format,
          underline: const SizedBox(),
          items: [
            for (final f in publishFormats) DropdownMenuItem(value: f, child: Text(l10n.payloadFormat(f))),
          ],
          onChanged: (v) => setState(() {
            _format = v ?? _format;
            _payloadError = null;
          }),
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
        minLines: 2,
        maxLines: 6,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        decoration: InputDecoration(
          labelText: l10n.fieldPayload,
          isDense: true,
          alignLabelWithHint: true,
          errorText: _payloadError,
          helperText: jsonWarning ? l10n.invalidJsonWarning : null,
          helperStyle: TextStyle(color: theme.colorScheme.tertiary),
        ),
      ),
    );

    final sendButton = Tooltip(
      message: online ? l10n.send : l10n.connectToPublish,
      child: IconButton.filled(
        key: const Key('publishSend'),
        icon: const Icon(Icons.send),
        onPressed: online && !_sending ? _send : null,
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (constraints.maxWidth < 560) ...[
              topicField,
              const SizedBox(height: 4),
              options,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Expanded(child: topicField), const SizedBox(width: 12), options],
              ),
            if (isV5 && _showMeta) _metaCard(l10n),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: payloadField),
                const SizedBox(width: 8),
                Padding(
                  padding: EdgeInsets.only(bottom: (_payloadError != null || jsonWarning) ? 22 : 0),
                  child: sendButton,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
