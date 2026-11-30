import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../session/session_controller.dart';
import '../../core/mqtt/mqtt5_types.dart';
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
      _name, _host, _port, _path, _clientId, _username, _password,
      _keepAlive, _connectTimeout, _reconnectInterval, _willTopic, _willPayload,
      _sessionExpiry, _receiveMaximum, _maximumPacketSize, _topicAliasMaximum,
      _willDelay, _willExpiry, _willContentType, _willResponseTopic, _willCorrelation,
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
      TextField(
        key: key,
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label, helperText: hint, helperMaxLines: 2, errorText: _err(field)),
      );

  Future<void> _save() async {
    final repo = ref.read(connectionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final config = _buildConfig();
    final others = (await repo.getAll())
        .where((c) => c.id != widget.connectionId)
        .map((c) => c.name);
    if (!mounted) return;
    final errors = validateConnection(config, existingNames: others);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    setState(() => _saving = true);
    if (_isEdit) {
      await repo.update(config);
      final session = ref.read(sessionControllerProvider);
      if (session.isActive(config.id!)) {
        messenger.showSnackBar(SnackBar(
          content: Text(l10n.reconnectToApply),
          action: SnackBarAction(
            label: l10n.reconnect,
            onPressed: () => ref.read(sessionControllerProvider.notifier).connect(config.id!),
          ),
        ));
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
    final theme = Theme.of(context);
    final digits = [FilteringTextInputFormatter.digitsOnly];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? l10n.editConnection : l10n.newConnection),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              key: const Key('saveConnection'),
              onPressed: _saving || _loading ? null : _save,
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                  children: [
                    _SectionTitle(l10n.sectionGeneral),
                    TextField(
                      key: const Key('fieldName'),
                      controller: _name,
                      autofocus: !_isEdit,
                      decoration: InputDecoration(
                        labelText: '${l10n.fieldName} *',
                        errorText: _err(ConnectionField.name),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ResponsiveRow(children: [
                      (flex: 3, child: DropdownButtonFormField<MqttProtocol>(
                        key: const Key('fieldProtocol'),
                        initialValue: _protocol,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l10n.fieldProtocol),
                        items: [
                          for (final p in MqttProtocol.values)
                            DropdownMenuItem(
                              value: p,
                              child: Text('${p.scheme}://', overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (p) => p == null ? null : _changeProtocol(p),
                      )),
                      (flex: 5, child: TextField(
                        key: const Key('fieldHost'),
                        controller: _host,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: '${l10n.fieldHost} *',
                          errorText: _err(ConnectionField.host),
                        ),
                      )),
                      (flex: 2, child: TextField(
                        key: const Key('fieldPort'),
                        controller: _port,
                        keyboardType: TextInputType.number,
                        inputFormatters: digits,
                        decoration: InputDecoration(
                          labelText: '${l10n.fieldPort} *',
                          errorText: _err(ConnectionField.port),
                        ),
                      )),
                    ]),
                    if (_protocol.isWebSocket) ...[
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('fieldPath'),
                        controller: _path,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: l10n.fieldPath,
                          errorText: _err(ConnectionField.path),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('fieldClientId'),
                            controller: _clientId,
                            autocorrect: false,
                            decoration: InputDecoration(
                              labelText: '${l10n.fieldClientId} *',
                              errorText: _err(ConnectionField.clientId),
                              helperText: isLongClientId(_clientId.text)
                                  ? l10n.clientIdLongWarning
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: OutlinedButton(
                            onPressed: () => _clientId.text = ConnectionConfig.generateClientId(),
                            child: Text(l10n.generate),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ResponsiveRow(children: [
                      (flex: 1, child: TextField(
                        controller: _username,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: l10n.fieldUsername,
                          hintText: l10n.optional,
                        ),
                      )),
                      (flex: 1, child: TextField(
                        key: const Key('fieldPassword'),
                        controller: _password,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: l10n.fieldPassword,
                          helperText: l10n.passwordHint,
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            onPressed: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      )),
                    ]),

                    _SectionTitle(l10n.sectionMqtt),
                    Text(l10n.fieldVersion, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SegmentedButton<MqttVersion>(
                        key: const Key('fieldVersion'),
                        segments: const [
                          ButtonSegment(value: MqttVersion.v311, label: Text('3.1.1')),
                          ButtonSegment(value: MqttVersion.v5, label: Text('5.0')),
                        ],
                        selected: {_version},
                        showSelectedIcon: false,
                        onSelectionChanged: (v) => setState(() => _version = v.first),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.fieldCleanSession),
                      value: _cleanSession,
                      onChanged: (v) => setState(() => _cleanSession = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.fieldAutoReconnect),
                      value: _autoReconnect,
                      onChanged: (v) => setState(() => _autoReconnect = v),
                    ),
                    const SizedBox(height: 8),
                    _ResponsiveRow(children: [
                      (flex: 1, child: TextField(
                        controller: _keepAlive,
                        keyboardType: TextInputType.number,
                        inputFormatters: digits,
                        decoration: InputDecoration(
                          labelText: l10n.fieldKeepAlive,
                          errorText: _err(ConnectionField.keepAlive),
                        ),
                      )),
                      (flex: 1, child: TextField(
                        controller: _connectTimeout,
                        keyboardType: TextInputType.number,
                        inputFormatters: digits,
                        decoration: InputDecoration(
                          labelText: l10n.fieldConnectTimeout,
                          errorText: _err(ConnectionField.connectTimeout),
                        ),
                      )),
                      (flex: 1, child: TextField(
                        controller: _reconnectInterval,
                        enabled: _autoReconnect,
                        keyboardType: TextInputType.number,
                        inputFormatters: digits,
                        decoration: InputDecoration(
                          labelText: l10n.fieldReconnectInterval,
                          errorText: _err(ConnectionField.reconnectInterval),
                        ),
                      )),
                    ]),

                    if (_version == MqttVersion.v5) ...[
                      _SectionTitle(l10n.sectionMqtt5),
                      _ResponsiveRow(children: [
                        (flex: 1, child: _numberField(_sessionExpiry, l10n.fieldSessionExpiry,
                            ConnectionField.sessionExpiry,
                            hint: l10n.sessionExpiryHint, key: const Key('fieldSessionExpiry'))),
                        (flex: 1, child: _numberField(_receiveMaximum, l10n.fieldReceiveMaximum,
                            ConnectionField.receiveMaximum)),
                      ]),
                      const SizedBox(height: 12),
                      _ResponsiveRow(children: [
                        (flex: 1, child: _numberField(_maximumPacketSize, l10n.fieldMaximumPacketSize,
                            ConnectionField.maximumPacketSize)),
                        (flex: 1, child: _numberField(_topicAliasMaximum, l10n.fieldTopicAliasMaximum,
                            ConnectionField.topicAliasMaximum)),
                      ]),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.fieldRequestResponseInfo),
                        value: _requestResponseInfo,
                        onChanged: (v) => setState(() => _requestResponseInfo = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.fieldRequestProblemInfo),
                        value: _requestProblemInfo,
                        onChanged: (v) => setState(() => _requestProblemInfo = v),
                      ),
                      UserPropertiesEditor(
                        key: ValueKey('connProps$_editorsGeneration'),
                        keyPrefix: 'connProp',
                        initial: _userProperties,
                        onChanged: (v) => _userProperties = v,
                      ),
                    ],

                    _SectionTitle(l10n.sectionWill),
                    Text(
                      l10n.willHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('fieldWillTopic'),
                      controller: _willTopic,
                      style: const TextStyle(fontFamily: 'monospace'),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.fieldWillTopic,
                        errorText: _err(ConnectionField.willTopic),
                      ),
                    ),
                    if (_willTopic.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('fieldWillPayload'),
                        controller: _willPayload,
                        minLines: 1,
                        maxLines: 4,
                        style: const TextStyle(fontFamily: 'monospace'),
                        decoration: InputDecoration(labelText: l10n.fieldWillPayload),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          SegmentedButton<int>(
                            segments: [
                              for (final q in [0, 1, 2]) ButtonSegment(value: q, label: Text(l10n.qosLabel(q))),
                            ],
                            selected: {_willQos},
                            showSelectedIcon: false,
                            onSelectionChanged: (v) => setState(() => _willQos = v.first),
                          ),
                          const SizedBox(width: 12),
                          FilterChip(
                            label: Text(l10n.retain),
                            selected: _willRetain,
                            onSelected: (v) => setState(() => _willRetain = v),
                          ),
                        ],
                      ),
                      if (_version == MqttVersion.v5)
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          childrenPadding: const EdgeInsets.only(bottom: 8),
                          title: Text(l10n.willProperties),
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.fieldPayloadFormatIndicator),
                              value: _willPayloadFormat,
                              onChanged: (v) => setState(() => _willPayloadFormat = v),
                            ),
                            _ResponsiveRow(children: [
                              (flex: 1, child: _numberField(_willDelay, l10n.fieldWillDelay, ConnectionField.willDelay)),
                              (flex: 1, child: _numberField(_willExpiry, l10n.fieldMessageExpiry, ConnectionField.willExpiry)),
                            ]),
                            const SizedBox(height: 12),
                            _ResponsiveRow(children: [
                              (flex: 1, child: TextField(
                                controller: _willContentType,
                                decoration: InputDecoration(labelText: l10n.fieldContentType),
                              )),
                              (flex: 1, child: TextField(
                                controller: _willResponseTopic,
                                decoration: InputDecoration(labelText: l10n.fieldResponseTopic),
                              )),
                            ]),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _willCorrelation,
                              decoration: InputDecoration(labelText: l10n.fieldCorrelationData),
                            ),
                            const SizedBox(height: 12),
                            UserPropertiesEditor(
                              key: ValueKey('willProps$_editorsGeneration'),
                              keyPrefix: 'willProp',
                              initial: _willUserProperties,
                              onChanged: (v) => _willUserProperties = v,
                            ),
                          ],
                        ),
                    ],

                    _SectionTitle(l10n.sectionTls),
                    if (!_protocol.isSecure)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          l10n.tlsOnlySecure,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    _PemTile(
                      label: l10n.tlsCaCert,
                      value: _caCert,
                      onPick: () => _pickPem((t) => _caCert = t),
                      onClear: () => setState(() => _caCert = null),
                    ),
                    _PemTile(
                      label: l10n.tlsClientCert,
                      value: _clientCert,
                      onPick: () => _pickPem((t) => _clientCert = t),
                      onClear: () => setState(() => _clientCert = null),
                    ),
                    _PemTile(
                      label: l10n.tlsClientKey,
                      value: _clientKey,
                      onPick: () => _pickPem((t) => _clientKey = t),
                      onClear: () => setState(() => _clientKey = null),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.tlsAllowInvalid),
                      subtitle: _allowInvalidCert
                          ? Text(
                              l10n.tlsAllowInvalidWarning,
                              style: TextStyle(color: theme.colorScheme.error),
                            )
                          : null,
                      value: _allowInvalidCert,
                      onChanged: (v) => setState(() => _allowInvalidCert = v),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// Side by side on wide forms, stacked on phones.
class _ResponsiveRow extends StatelessWidget {
  const _ResponsiveRow({required this.children});

  final List<({int flex, Widget child})> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 520) {
        return Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              children[i].child,
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(flex: children[i].flex, child: children[i].child),
          ],
        ],
      );
    });
  }
}

class _PemTile extends StatelessWidget {
  const _PemTile({
    required this.label,
    required this.value,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final String? value;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isSet = value != null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(isSet ? Icons.verified_outlined : Icons.description_outlined),
      title: Text(label),
      subtitle: Text(isSet ? l10n.fileSet : l10n.fileNotSet),
      trailing: Wrap(
        spacing: 8,
        children: [
          if (isSet) TextButton(onPressed: onClear, child: Text(l10n.removeFile)),
          OutlinedButton(onPressed: onPick, child: Text(l10n.chooseFile)),
        ],
      ),
    );
  }
}
