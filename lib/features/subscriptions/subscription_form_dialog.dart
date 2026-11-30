import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/mqtt/mqtt5_types.dart';
import '../../core/widgets/user_properties_editor.dart';
import '../../l10n/app_localizations.dart';
import '../connections/connection_config.dart';
import '../connections/connection_repository.dart';
import 'subscription_config.dart';
import 'subscription_repository.dart';
import 'subscription_validator.dart';

extension SubscriptionLabels on AppLocalizations {
  String topicError(TopicError e) => switch (e) {
        TopicError.required => errorRequired,
        TopicError.wildcard => errTopicWildcard,
        TopicError.invalidChar => errTopicInvalidChar,
        TopicError.tooLong => errTopicTooLong,
        TopicError.duplicate => errTopicDuplicate,
      };

  String payloadFormat(PayloadFormat f) => switch (f) {
        PayloadFormat.auto => payloadAuto,
        PayloadFormat.text => payloadText,
        PayloadFormat.json => payloadJson,
        PayloadFormat.hex => payloadHex,
        PayloadFormat.base64 => payloadBase64,
      };
}

/// Opens the add (no [existing]) or edit dialog. Returns the saved id.
Future<int?> showSubscriptionDialog(
  BuildContext context, {
  required int connectionId,
  SubscriptionConfig? existing,
}) =>
    showDialog<int>(
      context: context,
      builder: (_) => SubscriptionFormDialog(connectionId: connectionId, existing: existing),
    );

class SubscriptionFormDialog extends ConsumerStatefulWidget {
  const SubscriptionFormDialog({super.key, required this.connectionId, this.existing});

  final int connectionId;
  final SubscriptionConfig? existing;

  @override
  ConsumerState<SubscriptionFormDialog> createState() => _SubscriptionFormDialogState();
}

class _SubscriptionFormDialogState extends ConsumerState<SubscriptionFormDialog> {
  late final TextEditingController _topic;
  late final TextEditingController _alias;
  late int _qos;
  int? _color;
  late PayloadFormat _format;
  TopicError? _topicError;
  bool _saving = false;

  // MQTT 5 options
  late final TextEditingController _subscriptionId;
  late bool _noLocal;
  late bool _retainAsPublished;
  late int _retainHandling;
  late List<UserProperty> _userProperties;
  bool _subscriptionIdError = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _topic = TextEditingController(text: e?.topic ?? '');
    _alias = TextEditingController(text: e?.alias ?? '');
    _qos = e?.qos ?? 0;
    _color = e?.color;
    _format = e?.payloadFormat ?? PayloadFormat.auto;
    final o = e?.options ?? const SubscribeOptions();
    _subscriptionId = TextEditingController(text: o.subscriptionIdentifier?.toString() ?? '');
    _noLocal = o.noLocal;
    _retainAsPublished = o.retainAsPublished;
    _retainHandling = o.retainHandling;
    _userProperties = o.userProperties;
  }

  bool get _isV5 =>
      ref.read(connectionsProvider).value?.where((c) => c.id == widget.connectionId).firstOrNull?.mqttVersion ==
      MqttVersion.v5;

  @override
  void dispose() {
    _topic.dispose();
    _alias.dispose();
    _subscriptionId.dispose();
    super.dispose();
  }

  List<SubscriptionConfig> get _siblings =>
      ref.read(subscriptionsProvider(widget.connectionId)).value ?? const [];

  Future<void> _save() async {
    final topic = _topic.text.trim();
    final others = _siblings.where((s) => s.id != widget.existing?.id);
    final error = validateSubscriptionTopic(topic, existingTopics: others.map((s) => s.topic));
    final subId = parseOptionalInt(_subscriptionId.text);
    final subIdBad = subId != null && (subId < 1 || subId > 268435455);
    setState(() {
      _topicError = error;
      _subscriptionIdError = subIdBad;
    });
    if (error != null || subIdBad) return;

    setState(() => _saving = true);
    final repo = ref.read(subscriptionRepositoryProvider);
    final alias = _alias.text.trim();
    final color = _color ?? nextSubscriptionColor(others.map((s) => s.color));
    final config = (widget.existing ??
            SubscriptionConfig(connectionId: widget.connectionId, topic: topic, color: color))
        .copyWith(
      topic: topic,
      qos: _qos,
      color: color,
      alias: () => alias.isEmpty ? null : alias,
      payloadFormat: _format,
      options: SubscribeOptions(
        subscriptionIdentifier: subId,
        noLocal: _noLocal,
        retainAsPublished: _retainAsPublished,
        retainHandling: _retainHandling,
        userProperties: _userProperties,
      ),
    );
    final int id;
    if (widget.existing == null) {
      id = await repo.create(config);
    } else {
      await repo.update(config);
      id = config.id!;
    }
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shownColor = _color ??
        nextSubscriptionColor(
            _siblings.where((s) => s.id != widget.existing?.id).map((s) => s.color));

    return AlertDialog(
      title: Text(widget.existing == null ? l10n.newSubscription : l10n.editSubscription),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('fieldTopic'),
                controller: _topic,
                autofocus: widget.existing == null,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: InputDecoration(
                  labelText: l10n.fieldTopic,
                  hintText: l10n.topicHint,
                  errorText: _topicError == null ? null : l10n.topicError(_topicError!),
                  errorMaxLines: 2,
                ),
                onChanged: (_) {
                  if (_topicError != null) setState(() => _topicError = null);
                },
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              Text(l10n.fieldQos, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                key: const Key('fieldQos'),
                segments: const [
                  ButtonSegment(value: 0, label: Text('0')),
                  ButtonSegment(value: 1, label: Text('1')),
                  ButtonSegment(value: 2, label: Text('2')),
                ],
                selected: {_qos},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _qos = v.first),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('fieldAlias'),
                controller: _alias,
                decoration: InputDecoration(
                  labelText: '${l10n.fieldAlias} (${l10n.optional})',
                  hintText: l10n.aliasHint,
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.fieldColor, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in subscriptionPalette)
                    _ColorSwatch(
                      color: Color(c),
                      selected: c == shownColor,
                      onTap: () => setState(() => _color = c),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PayloadFormat>(
                key: const Key('fieldPayloadFormat'),
                initialValue: _format,
                decoration: InputDecoration(labelText: l10n.fieldPayloadFormat),
                items: [
                  for (final f in PayloadFormat.values)
                    DropdownMenuItem(value: f, child: Text(l10n.payloadFormat(f))),
                ],
                onChanged: (v) => setState(() => _format = v ?? _format),
              ),
              if (_isV5) ...[
                const SizedBox(height: 16),
                Text(l10n.subscriptionOptions, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('fieldSubscriptionId'),
                  controller: _subscriptionId,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: '${l10n.fieldSubscriptionId} (${l10n.optional})',
                    errorText: _subscriptionIdError ? l10n.errorRange(1, 268435455) : null,
                  ),
                ),
                SwitchListTile(
                  key: const Key('fieldNoLocal'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.fieldNoLocal),
                  value: _noLocal,
                  onChanged: (v) => setState(() => _noLocal = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.fieldRetainAsPublished),
                  value: _retainAsPublished,
                  onChanged: (v) => setState(() => _retainAsPublished = v),
                ),
                DropdownButtonFormField<int>(
                  key: const Key('fieldRetainHandling'),
                  initialValue: _retainHandling,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fieldRetainHandling),
                  items: [
                    DropdownMenuItem(value: 0, child: Text('0 · ${l10n.retainHandling0}', overflow: TextOverflow.ellipsis)),
                    DropdownMenuItem(value: 1, child: Text('1 · ${l10n.retainHandling1}', overflow: TextOverflow.ellipsis)),
                    DropdownMenuItem(value: 2, child: Text('2 · ${l10n.retainHandling2}', overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => setState(() => _retainHandling = v ?? 0),
                ),
                const SizedBox(height: 12),
                UserPropertiesEditor(
                  keyPrefix: 'subProp',
                  initial: _userProperties,
                  onChanged: (v) => _userProperties = v,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('saveSubscription'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 20,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected
              ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 2)
              : null,
        ),
        child: selected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
      ),
    );
  }
}
