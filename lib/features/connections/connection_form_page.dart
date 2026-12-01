import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../session/session_controller.dart';
import '../../core/mqtt/mqtt5_types.dart';
import '../../core/widgets/form_parts.dart';
import '../../core/widgets/panel_parts.dart';
import '../../core/widgets/user_properties_editor.dart';
import 'connection_config.dart';
import 'connection_labels.dart';
import 'connection_repository.dart';
import 'connection_validator.dart';
import 'selected_connection.dart';

/// Create ([connectionId] null) or edit a saved connection.
class ConnectionFormPage extends ConsumerStatefulWidget {
  const ConnectionFormPage({super.key, this.connectionId});

  final int? connectionId;

  @override
  ConsumerState<ConnectionFormPage> createState() => _ConnectionFormPageState();
}

class _ConnectionFormPageState extends ConsumerState<ConnectionFormPage> {
  final _name = TextEditingController();
  final _host = TextEditingController(text: 'localhost');
  final _port = TextEditingController(text: '${MqttProtocol.mqtt.defaultPort}');
  final _path = TextEditingController(text: '/mqtt');
  final _clientId = TextEditingController(text: ConnectionConfig.generateClientId());
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _keepAlive = TextEditingController(text: '60');
  final _connectTimeout = TextEditingController(text: '10');
  final _reconnectInterval = TextEditingController(text: '5');
  final _willTopic = TextEditingController();
  final _willPayload = TextEditingController();
  int _willQos = 0;
  bool _willRetain = false;

  // MQTT 5
  MqttVersion _version = MqttVersion.v311;
  final _sessionExpiry = TextEditingController(text: '0');
  final _receiveMaximum = TextEditingController();
  final _maximumPacketSize = TextEditingController();
  final _topicAliasMaximum = TextEditingController();
  final _willDelay = TextEditingController();
  final _willExpiry = TextEditingController();
  final _willContentType = TextEditingController();
  final _willResponseTopic = TextEditingController();
  final _willCorrelation = TextEditingController();
  bool _requestResponseInfo = false;
  bool _requestProblemInfo = true;
  bool _willPayloadFormat = false;
  List<UserProperty> _userProperties = const [];
  List<UserProperty> _willUserProperties = const [];

  /// Bumped on load so the property editors restart with loaded rows.
  int _editorsGeneration = 0;

  MqttProtocol _protocol = MqttProtocol.mqtt;
  bool _cleanSession = true;
  bool _autoReconnect = true;
  bool _allowInvalidCert = false;
  bool _obscurePassword = true;

  /// Last Will box open; starts open when a will is configured.
  bool _willOpen = false;
  String? _caCert;
  String? _clientCert;
  String? _clientKey;

  bool _loading = false;
  bool _saving = false;
  Map<ConnectionField, FieldError> _errors = const {};

  bool get _isEdit => widget.connectionId != null;

  @override
  void initState() {
    super.initState();
    _clientId.addListener(() => setState(() {}));
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final c = await ref.read(connectionRepositoryProvider).get(widget.connectionId!);
    if (!mounted) return;
    if (c == null) {
      context.pop();
      return;
    }
    setState(() {
      _name.text = c.name;
      _protocol = c.protocol;
      _host.text = c.host;
      _port.text = '${c.port}';
      _path.text = c.path;
      _clientId.text = c.clientId;
      _username.text = c.username ?? '';
      _password.text = c.password ?? '';
      _cleanSession = c.cleanSession;
      _keepAlive.text = '${c.keepAlive}';
      _connectTimeout.text = '${c.connectTimeout}';
      _autoReconnect = c.autoReconnect;
      _reconnectInterval.text = '${c.reconnectInterval}';
      _caCert = c.caCert;
      _clientCert = c.clientCert;
      _clientKey = c.clientKey;
      _allowInvalidCert = c.allowInvalidCert;
      _willTopic.text = c.willTopic ?? '';
      _willOpen = (c.willTopic ?? '').isNotEmpty;
      _willPayload.text = c.willPayload ?? '';
      _willQos = c.willQos;
      _willRetain = c.willRetain;
      _version = c.mqttVersion;
      final o = c.mqtt5;
      _sessionExpiry.text = o.sessionExpiryInterval?.toString() ?? '';
      _receiveMaximum.text = o.receiveMaximum?.toString() ?? '';
      _maximumPacketSize.text = o.maximumPacketSize?.toString() ?? '';
      _topicAliasMaximum.text = o.topicAliasMaximum?.toString() ?? '';
      _willDelay.text = o.willDelayInterval?.toString() ?? '';
      _willExpiry.text = o.willMessageExpiry?.toString() ?? '';
      _willContentType.text = o.willContentType ?? '';
      _willResponseTopic.text = o.willResponseTopic ?? '';
      _willCorrelation.text = o.willCorrelationData ?? '';
      _requestResponseInfo = o.requestResponseInformation;
      _requestProblemInfo = o.requestProblemInformation;
      _willPayloadFormat = o.willPayloadFormatIndicator;
      _userProperties = o.userProperties;
      _willUserProperties = o.willUserProperties;
      _editorsGeneration++;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _host,
      _port,
      _path,
      _clientId,
      _username,
      _password,
      _keepAlive,
      _connectTimeout,
      _reconnectInterval,
      _willTopic,
      _willPayload,
      _sessionExpiry,
      _receiveMaximum,
      _maximumPacketSize,
      _topicAliasMaximum,
      _willDelay,
      _willExpiry,
      _willContentType,
      _willResponseTopic,
      _willCorrelation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  ConnectionConfig _buildConfig() {
    int num(TextEditingController c) => int.tryParse(c.text.trim()) ?? -1;
    return ConnectionConfig(
      id: widget.connectionId,
      name: _name.text.trim(),
      protocol: _protocol,
      host: _host.text.trim(),
      port: num(_port),
      path: _path.text.trim(),
      clientId: _clientId.text.trim(),
      username: _username.text.isEmpty ? null : _username.text,
      password: _password.text.isEmpty ? null : _password.text,
      cleanSession: _cleanSession,
      keepAlive: num(_keepAlive),
      connectTimeout: num(_connectTimeout),
      autoReconnect: _autoReconnect,
      reconnectInterval: num(_reconnectInterval),
      caCert: _caCert,
      clientCert: _clientCert,
      clientKey: _clientKey,
      allowInvalidCert: _allowInvalidCert,
      willTopic: _willTopic.text.trim().isEmpty ? null : _willTopic.text.trim(),
      willPayload: _willPayload.text.isEmpty ? null : _willPayload.text,
      willQos: _willQos,
      willRetain: _willRetain,
      mqttVersion: _version,
      mqtt5: Mqtt5ConnectOptions(
        sessionExpiryInterval: parseOptionalInt(_sessionExpiry.text),
        receiveMaximum: parseOptionalInt(_receiveMaximum.text),
        maximumPacketSize: parseOptionalInt(_maximumPacketSize.text),
        topicAliasMaximum: parseOptionalInt(_topicAliasMaximum.text),
        requestResponseInformation: _requestResponseInfo,
        requestProblemInformation: _requestProblemInfo,
        userProperties: _userProperties,
        willPayloadFormatIndicator: _willPayloadFormat,
        willDelayInterval: parseOptionalInt(_willDelay.text),
        willMessageExpiry: parseOptionalInt(_willExpiry.text),
        willContentType: _blankToNull(_willContentType.text),
        willResponseTopic: _blankToNull(_willResponseTopic.text),
        willCorrelationData: _blankToNull(_willCorrelation.text),
        willUserProperties: _willUserProperties,
      ),
    );
  }

  static String? _blankToNull(String s) => s.trim().isEmpty ? null : s.trim();

  Widget _numberField(TextEditingController c, String label, ConnectionField field, {String? hint, Key? key}) =>
      LabeledField(
        label: label,
        child: TextField(
          key: key,
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: _monoInput,
          decoration: InputDecoration(hintText: hint, errorText: _err(field), errorMaxLines: 2),
        ),
      );

  static const _monoInput = TextStyle(fontFamily: AppTheme.mono, fontSize: 14);

  /// Turns TLS on or off by switching to the matching protocol.
  void _setTls(bool on) {
    final next = MqttProtocol.values.firstWhere((p) => p.isWebSocket == _protocol.isWebSocket && p.isSecure == on);
    _changeProtocol(next);
  }

  Future<void> _save() async {
    final repo = ref.read(connectionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final config = _buildConfig();
    final others = (await repo.getAll()).where((c) => c.id != widget.connectionId).map((c) => c.name);
    if (!mounted) return;
    final errors = validateConnection(config, existingNames: others);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    setState(() => _saving = true);
    if (_isEdit) {
      await repo.update(config);
      final session = ref.read(sessionControllerProvider);
      if (session.isActive(config.id!)) {
        // Grab the controller now: this page (and its ref) is gone by the
        // time the user taps Reconnect.
        final controller = ref.read(sessionControllerProvider.notifier);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.reconnectToApply),
            showCloseIcon: true,
            duration: const Duration(seconds: 10),
            action: SnackBarAction(label: l10n.reconnect, onPressed: () => controller.connect(config.id!)),
          ),
        );
      }
    } else {
      final id = await repo.create(config);
      ref.read(selectedConnectionIdProvider.notifier).select(id);
    }
    if (mounted) context.pop();
  }

  void _changeProtocol(MqttProtocol p) {
    setState(() {
      // Follow the protocol's default port unless the user typed their own.
      if (_port.text.trim() == '${_protocol.defaultPort}') {
        _port.text = '${p.defaultPort}';
      }
      _protocol = p;
    });
  }

  Future<void> _pickPem(void Function(String text) assign) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final file = await FilePicker.pickFile();
    if (file == null) return;
    try {
      final text = utf8.decode(await file.readAsBytes());
      if (!text.contains('-----BEGIN')) throw const FormatException();
      setState(() => assign(text));
    } on FormatException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.fileUnreadable)));
    }
  }

  String? _err(ConnectionField f) {
    final e = _errors[f];
    return e == null ? null : AppLocalizations.of(context).fieldError(f, e);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final digits = [FilteringTextInputFormatter.digitsOnly];
    final willOn = _willTopic.text.trim().isNotEmpty;
    final tls = _protocol.isSecure;

    Widget numberIn(TextEditingController ctl, String label, ConnectionField field, {bool enabled = true}) =>
        LabeledField(
          label: label,
          child: TextField(
            controller: ctl,
            enabled: enabled,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            style: _monoInput,
            decoration: InputDecoration(errorText: _err(field), errorMaxLines: 2),
          ),
        );

    final general = FormSection(
      title: l10n.sectionGeneral,
      children: [
        LabeledField(
          label: '${l10n.fieldName} *',
          child: TextField(
            key: const Key('fieldName'),
            controller: _name,
            autofocus: !_isEdit,
            decoration: InputDecoration(errorText: _err(ConnectionField.name)),
          ),
        ),
        FormRow(
          flex: const [5, 14, 4],
          children: [
            LabeledField(
              label: l10n.fieldProtocol,
              // Keyed on the protocol so "Use TLS" also updates the dropdown.
              child: KeyedSubtree(
                key: ValueKey(_protocol),
                child: DropdownButtonFormField<MqttProtocol>(
                  // Styled like the popup menus: rounded, raised fill, soft shadow.
                  dropdownColor: menuFill(context),
                  borderRadius: menuRadius,
                  elevation: 8,
                  menuMaxHeight: 360,
                  key: const Key('fieldProtocol'),
                  initialValue: _protocol,
                  isExpanded: true,
                  isDense: true,
                  items: [
                    for (final p in MqttProtocol.values)
                      DropdownMenuItem(
                        value: p,
                        child: Text('${p.scheme}://', overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (p) => p == null ? null : _changeProtocol(p),
                ),
              ),
            ),
            LabeledField(
              label: '${l10n.fieldHost} *',
              child: TextField(
                key: const Key('fieldHost'),
                controller: _host,
                keyboardType: TextInputType.url,
                autocorrect: false,
                style: _monoInput,
                decoration: InputDecoration(errorText: _err(ConnectionField.host), errorMaxLines: 2),
              ),
            ),
            LabeledField(
              label: '${l10n.fieldPort} *',
              child: TextField(
                key: const Key('fieldPort'),
                controller: _port,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                style: _monoInput,
                decoration: InputDecoration(errorText: _err(ConnectionField.port), errorMaxLines: 2),
              ),
            ),
          ],
        ),
        if (_protocol.isWebSocket)
          LabeledField(
            label: l10n.fieldPath,
            child: TextField(
              key: const Key('fieldPath'),
              controller: _path,
              autocorrect: false,
              style: _monoInput,
              decoration: InputDecoration(errorText: _err(ConnectionField.path)),
            ),
          ),
        LabeledField(
          label: '${l10n.fieldClientId} *',
          hint: isLongClientId(_clientId.text) ? l10n.clientIdLongWarning : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('fieldClientId'),
                  controller: _clientId,
                  autocorrect: false,
                  style: _monoInput,
                  decoration: InputDecoration(errorText: _err(ConnectionField.clientId)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(color: c.fieldBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () => _clientId.text = ConnectionConfig.generateClientId(),
                child: Text(l10n.generate),
              ),
            ],
          ),
        ),
        FormRow(
          children: [
            LabeledField(
              label: l10n.fieldUsername,
              child: TextField(
                controller: _username,
                autocorrect: false,
                decoration: InputDecoration(hintText: l10n.optional),
              ),
            ),
            LabeledField(
              label: l10n.fieldPassword,
              child: TextField(
                key: const Key('fieldPassword'),
                controller: _password,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: l10n.passwordHint,
                  suffixIcon: IconButton(
                    iconSize: 18,
                    icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final mqtt = FormSection(
      title: l10n.sectionMqtt,
      children: [
        // Version on the left, the checkboxes pushed to the right edge (as
        // drawn); they wrap underneath on narrow screens.
        LayoutBuilder(
          builder: (context, box) {
            final version = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.fieldVersionShort,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.text),
                ),
                const SizedBox(width: 16),
                PillSegments<MqttVersion>(
                  key: const Key('fieldVersion'),
                  values: const [MqttVersion.v311, MqttVersion.v5],
                  labels: const ['3.1.1', '5.0'],
                  selected: _version,
                  height: 32,
                  fontSize: 13,
                  onChanged: (v) => setState(() => _version = v),
                ),
              ],
            );
            final checks = Wrap(
              alignment: WrapAlignment.end,
              spacing: 16,
              runSpacing: 4,
              children: [
                CheckRow(
                  label: _version == MqttVersion.v5 ? l10n.fieldCleanStart : l10n.fieldCleanSession,
                  value: _cleanSession,
                  onChanged: (v) => setState(() => _cleanSession = v),
                ),
                CheckRow(
                  label: l10n.fieldAutoReconnect,
                  value: _autoReconnect,
                  onChanged: (v) => setState(() => _autoReconnect = v),
                ),
              ],
            );
            if (box.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [version, const SizedBox(height: 10), checks],
              );
            }
            return Row(
              children: [
                version,
                const SizedBox(width: 16),
                Expanded(
                  child: Align(alignment: Alignment.centerRight, child: checks),
                ),
              ],
            );
          },
        ),
        FormRow(
          children: [
            numberIn(_keepAlive, l10n.fieldKeepAlive, ConnectionField.keepAlive),
            numberIn(_connectTimeout, l10n.fieldConnectTimeout, ConnectionField.connectTimeout),
            numberIn(
              _reconnectInterval,
              l10n.fieldReconnectInterval,
              ConnectionField.reconnectInterval,
              enabled: _autoReconnect,
            ),
          ],
        ),
      ],
    );

    final tlsBox = FormSection(
      title: l10n.sectionTls,
      boxed: true,
      children: [
        CheckRow(checkboxKey: const Key('fieldUseTls'), label: l10n.useTls, value: tls, onChanged: _setTls),
        FormRow(
          children: [
            FilePickButton(
              label: l10n.tlsCaCert,
              isSet: _caCert != null,
              enabled: tls,
              clearTooltip: l10n.removeFile,
              onPick: () => _pickPem((t) => _caCert = t),
              onClear: () => setState(() => _caCert = null),
            ),
            FilePickButton(
              label: l10n.tlsClientCert,
              isSet: _clientCert != null,
              enabled: tls,
              clearTooltip: l10n.removeFile,
              onPick: () => _pickPem((t) => _clientCert = t),
              onClear: () => setState(() => _clientCert = null),
            ),
            FilePickButton(
              label: l10n.tlsClientKey,
              isSet: _clientKey != null,
              enabled: tls,
              clearTooltip: l10n.removeFile,
              onPick: () => _pickPem((t) => _clientKey = t),
              onClear: () => setState(() => _clientKey = null),
            ),
          ],
        ),
        CheckRow(
          label: l10n.tlsAllowInvalid,
          value: _allowInvalidCert,
          onChanged: tls ? (v) => setState(() => _allowInvalidCert = v) : null,
        ),
        if (tls && _allowInvalidCert)
          Text(l10n.tlsAllowInvalidWarning, style: TextStyle(fontSize: 12, color: c.danger)),
      ],
    );

    final mqtt5 = FormSection(
      title: l10n.sectionMqtt5Props,
      boxed: true,
      children: [
        FormRow(
          children: [
            _numberField(
              _sessionExpiry,
              l10n.fieldSessionExpiry,
              ConnectionField.sessionExpiry,
              hint: l10n.sessionExpiryHint,
              key: const Key('fieldSessionExpiry'),
            ),
            _numberField(_receiveMaximum, l10n.fieldReceiveMaximum, ConnectionField.receiveMaximum, hint: '65535'),
          ],
        ),
        FormRow(
          children: [
            _numberField(_topicAliasMaximum, l10n.fieldTopicAliasMaximum, ConnectionField.topicAliasMaximum, hint: '0'),
            _numberField(_maximumPacketSize, l10n.fieldMaximumPacketSize, ConnectionField.maximumPacketSize),
          ],
        ),
        Wrap(
          spacing: 20,
          runSpacing: 4,
          children: [
            CheckRow(
              label: l10n.fieldRequestResponseInfo,
              value: _requestResponseInfo,
              onChanged: (v) => setState(() => _requestResponseInfo = v),
            ),
            CheckRow(
              label: l10n.fieldRequestProblemInfo,
              value: _requestProblemInfo,
              onChanged: (v) => setState(() => _requestProblemInfo = v),
            ),
          ],
        ),
        UserPropertiesEditor(
          key: ValueKey('connProps$_editorsGeneration'),
          keyPrefix: 'connProp',
          initial: _userProperties,
          onChanged: (v) => _userProperties = v,
        ),
      ],
    );

    final will = CollapsibleBox(
      key: const Key('willBox'),
      title: '${l10n.sectionWill} · ${willOn ? l10n.stateOn : l10n.stateOff}',
      expanded: _willOpen,
      onToggle: () => setState(() => _willOpen = !_willOpen),
      children: [
        Text(l10n.willHint, style: TextStyle(fontSize: 13, color: c.muted)),
        LabeledField(
          label: l10n.fieldWillTopic,
          child: TextField(
            key: const Key('fieldWillTopic'),
            controller: _willTopic,
            style: _monoInput,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(errorText: _err(ConnectionField.willTopic)),
          ),
        ),
        if (willOn) ...[
          LabeledField(
            label: l10n.fieldWillPayload,
            child: TextField(
              key: const Key('fieldWillPayload'),
              controller: _willPayload,
              minLines: 2,
              maxLines: 4,
              style: _monoInput,
            ),
          ),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.fieldQos,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.text),
              ),
              PillSegments<int>(
                values: const [0, 1, 2],
                labels: const ['0', '1', '2'],
                selected: _willQos,
                height: 32,
                fontSize: 13,
                onChanged: (v) => setState(() => _willQos = v),
              ),
              CheckRow(label: l10n.retain, value: _willRetain, onChanged: (v) => setState(() => _willRetain = v)),
            ],
          ),
          if (_version == MqttVersion.v5) ...[
            FormLegend(l10n.willProperties),
            CheckRow(
              label: l10n.fieldPayloadFormatIndicator,
              value: _willPayloadFormat,
              onChanged: (v) => setState(() => _willPayloadFormat = v),
            ),
            FormRow(
              children: [
                _numberField(_willDelay, l10n.fieldWillDelay, ConnectionField.willDelay),
                _numberField(_willExpiry, l10n.fieldMessageExpiry, ConnectionField.willExpiry),
              ],
            ),
            FormRow(
              children: [
                LabeledField(
                  label: l10n.fieldContentType,
                  child: TextField(controller: _willContentType),
                ),
                LabeledField(
                  label: l10n.fieldResponseTopic,
                  child: TextField(controller: _willResponseTopic, style: _monoInput),
                ),
              ],
            ),
            LabeledField(
              label: l10n.fieldCorrelationData,
              child: TextField(controller: _willCorrelation),
            ),
            UserPropertiesEditor(
              key: ValueKey('willProps$_editorsGeneration'),
              keyPrefix: 'willProp',
              initial: _willUserProperties,
              onChanged: (v) => _willUserProperties = v,
            ),
          ],
        ],
      ],
    );

    return FormCard(
      title: _isEdit ? l10n.editConnection : l10n.newConnection,
      closeTooltip: l10n.close,
      onClose: () => context.pop(),
      actions: [
        FormButtons.cancel(label: l10n.cancel, onPressed: () => context.pop()),
        FormButtons.primary(
          key: const Key('saveConnection'),
          label: l10n.saveConnection,
          onPressed: _saving || _loading ? null : _save,
        ),
      ],
      children: _loading
          ? const [
              Center(
                child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()),
              ),
            ]
          : [general, mqtt, tlsBox, if (_version == MqttVersion.v5) mqtt5, will],
    );
  }
}
