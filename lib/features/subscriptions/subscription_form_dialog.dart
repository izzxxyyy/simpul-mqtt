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
Future<int?> showSubscriptionDialog(BuildContext context, {required int connectionId, SubscriptionConfig? existing}) =>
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
  late bool _enabled;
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
    _enabled = e?.enabled ?? true;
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

  List<SubscriptionConfig> get _siblings => ref.read(subscriptionsProvider(widget.connectionId)).value ?? const [];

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
    final config =
        (widget.existing ?? SubscriptionConfig(connectionId: widget.connectionId, topic: topic, color: color)).copyWith(
          topic: topic,
          qos: _qos,
          color: color,
          alias: () => alias.isEmpty ? null : alias,
          payloadFormat: _format,
          enabled: _enabled,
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
    final c = AppColors.of(context);
    final shownColor =
        _color ?? nextSubscriptionColor(_siblings.where((s) => s.id != widget.existing?.id).map((s) => s.color));
    const mono = TextStyle(fontFamily: AppTheme.mono, fontSize: 14);
    final isNew = widget.existing == null;

    return FormCard.dialog(
      title: isNew ? l10n.newSubscription : l10n.editSubscription,
      closeTooltip: l10n.close,
      onClose: () => Navigator.pop(context),
      actions: [
        FormButtons.cancel(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
        FormButtons.primary(
          key: const Key('saveSubscription'),
          label: isNew ? l10n.subscribe : l10n.save,
          onPressed: _saving ? null : _save,
        ),
      ],
      children: [
        LabeledField(
          label: '${l10n.fieldTopicFilter} *',
          hint: _topicError == null ? l10n.topicFilterHint : null,
          child: TextField(
            key: const Key('fieldTopic'),
            controller: _topic,
            autofocus: isNew,
            style: mono,
            decoration: InputDecoration(
              hintText: l10n.topicHint,
              errorText: _topicError == null ? null : l10n.topicError(_topicError!),
              errorMaxLines: 2,
            ),
            onChanged: (_) {
              if (_topicError != null) setState(() => _topicError = null);
            },
            onSubmitted: (_) => _save(),
          ),
        ),
        LabeledField(
          label: l10n.fieldAlias,
          child: TextField(
            key: const Key('fieldAlias'),
            controller: _alias,
            decoration: InputDecoration(hintText: l10n.aliasHint),
          ),
        ),
        LabeledField(
          label: l10n.fieldQos,
          child: PillSegments<int>(
            key: const Key('fieldQos'),
            values: const [0, 1, 2],
            labels: ['0 · ${l10n.qosAtMostOnce}', '1 · ${l10n.qosAtLeastOnce}', '2 · ${l10n.qosExactlyOnce}'],
            selected: _qos,
            expand: true,
            height: 34,
            fontSize: 12.5,
            onChanged: (v) => setState(() => _qos = v),
          ),
        ),
        LabeledField(
          label: l10n.fieldColor,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final col in subscriptionPalette)
                _ColorSwatch(
                  color: Color(col),
                  selected: col == shownColor,
                  ring: c.text,
                  gap: c.panel,
                  onTap: () => setState(() => _color = col),
                ),
            ],
          ),
        ),
        FormRow(
          breakpoint: 340,
          children: [
            LabeledField(
              label: l10n.payloadDisplay,
              child: DropdownButtonFormField<PayloadFormat>(
                // Styled like the popup menus: rounded, raised fill, soft shadow.
                dropdownColor: menuFill(context),
                borderRadius: menuRadius,
                elevation: 8,
                menuMaxHeight: 360,
                key: const Key('fieldPayloadFormat'),
                initialValue: _format,
                isDense: true,
                items: [
                  for (final f in PayloadFormat.values) DropdownMenuItem(value: f, child: Text(l10n.payloadFormat(f))),
                ],
                onChanged: (v) => setState(() => _format = v ?? _format),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: CheckRow(
                checkboxKey: const Key('fieldActive'),
                label: l10n.activeSubscribed,
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
            ),
          ],
        ),
        if (_isV5)
          FormSection(
            title: l10n.subscriptionOptions,
            boxed: true,
            children: [
              Wrap(
                spacing: 20,
                runSpacing: 4,
                children: [
                  CheckRow(
                    checkboxKey: const Key('fieldNoLocal'),
                    label: l10n.fieldNoLocal,
                    value: _noLocal,
                    onChanged: (v) => setState(() => _noLocal = v),
                  ),
                  CheckRow(
                    label: l10n.fieldRetainAsPublished,
                    value: _retainAsPublished,
                    onChanged: (v) => setState(() => _retainAsPublished = v),
                  ),
                ],
              ),
              FormRow(
                breakpoint: 380,
                children: [
                  LabeledField(
                    label: l10n.fieldRetainHandling,
                    child: DropdownButtonFormField<int>(
                      // Styled like the popup menus: rounded, raised fill, soft shadow.
                      dropdownColor: menuFill(context),
                      borderRadius: menuRadius,
                      elevation: 8,
                      menuMaxHeight: 360,
                      key: const Key('fieldRetainHandling'),
                      initialValue: _retainHandling,
                      isExpanded: true,
                      items: [
                        for (final (i, label) in [
                          l10n.retainHandling0,
                          l10n.retainHandling1,
                          l10n.retainHandling2,
                        ].indexed)
                          DropdownMenuItem(
                            value: i,
                            child: Text('$i · $label', overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (v) => setState(() => _retainHandling = v ?? 0),
                    ),
                  ),
                  LabeledField(
                    label: l10n.fieldSubscriptionId,
                    child: TextField(
                      key: const Key('fieldSubscriptionId'),
                      controller: _subscriptionId,
                      keyboardType: TextInputType.number,
                      style: mono,
                      decoration: InputDecoration(
                        hintText: l10n.optional,
                        errorText: _subscriptionIdError ? l10n.errorRange(1, 268435455) : null,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                ],
              ),
              UserPropertiesEditor(
                keyPrefix: 'subProp',
                initial: _userProperties,
                onChanged: (v) => _userProperties = v,
              ),
            ],
          ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.ring,
    required this.gap,
    required this.onTap,
  });

  final Color color;
  final bool selected;

  /// Outer ring of the selected swatch, and the gap between it and the fill.
  final Color ring;
  final Color gap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 20,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected ? Border.all(color: gap, width: 3) : null,
          boxShadow: selected ? [BoxShadow(color: ring, spreadRadius: 2)] : null,
        ),
      ),
    );
  }
}
