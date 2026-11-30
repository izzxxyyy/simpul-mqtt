// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConnectionsTable extends Connections
    with TableInfo<$ConnectionsTable, ConnectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConnectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolMeta = const VerificationMeta(
    'protocol',
  );
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
    'protocol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('/mqtt'),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mqttVersionMeta = const VerificationMeta(
    'mqttVersion',
  );
  @override
  late final GeneratedColumn<String> mqttVersion = GeneratedColumn<String>(
    'mqtt_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('v311'),
  );
  static const VerificationMeta _cleanSessionMeta = const VerificationMeta(
    'cleanSession',
  );
  @override
  late final GeneratedColumn<bool> cleanSession = GeneratedColumn<bool>(
    'clean_session',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("clean_session" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _keepAliveMeta = const VerificationMeta(
    'keepAlive',
  );
  @override
  late final GeneratedColumn<int> keepAlive = GeneratedColumn<int>(
    'keep_alive',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _connectTimeoutMeta = const VerificationMeta(
    'connectTimeout',
  );
  @override
  late final GeneratedColumn<int> connectTimeout = GeneratedColumn<int>(
    'connect_timeout',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _autoReconnectMeta = const VerificationMeta(
    'autoReconnect',
  );
  @override
  late final GeneratedColumn<bool> autoReconnect = GeneratedColumn<bool>(
    'auto_reconnect',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_reconnect" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reconnectIntervalMeta = const VerificationMeta(
    'reconnectInterval',
  );
  @override
  late final GeneratedColumn<int> reconnectInterval = GeneratedColumn<int>(
    'reconnect_interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _caCertMeta = const VerificationMeta('caCert');
  @override
  late final GeneratedColumn<String> caCert = GeneratedColumn<String>(
    'ca_cert',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientCertMeta = const VerificationMeta(
    'clientCert',
  );
  @override
  late final GeneratedColumn<String> clientCert = GeneratedColumn<String>(
    'client_cert',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allowInvalidCertMeta = const VerificationMeta(
    'allowInvalidCert',
  );
  @override
  late final GeneratedColumn<bool> allowInvalidCert = GeneratedColumn<bool>(
    'allow_invalid_cert',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_invalid_cert" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _willTopicMeta = const VerificationMeta(
    'willTopic',
  );
  @override
  late final GeneratedColumn<String> willTopic = GeneratedColumn<String>(
    'will_topic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _willPayloadMeta = const VerificationMeta(
    'willPayload',
  );
  @override
  late final GeneratedColumn<String> willPayload = GeneratedColumn<String>(
    'will_payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _willQosMeta = const VerificationMeta(
    'willQos',
  );
  @override
  late final GeneratedColumn<int> willQos = GeneratedColumn<int>(
    'will_qos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _willRetainMeta = const VerificationMeta(
    'willRetain',
  );
  @override
  late final GeneratedColumn<bool> willRetain = GeneratedColumn<bool>(
    'will_retain',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("will_retain" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _mqtt5OptionsMeta = const VerificationMeta(
    'mqtt5Options',
  );
  @override
  late final GeneratedColumn<String> mqtt5Options = GeneratedColumn<String>(
    'mqtt5_options',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    protocol,
    host,
    port,
    path,
    clientId,
    username,
    mqttVersion,
    cleanSession,
    keepAlive,
    connectTimeout,
    autoReconnect,
    reconnectInterval,
    caCert,
    clientCert,
    allowInvalidCert,
    sortOrder,
    createdAt,
    updatedAt,
    willTopic,
    willPayload,
    willQos,
    willRetain,
    mqtt5Options,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'connections';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConnectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('protocol')) {
      context.handle(
        _protocolMeta,
        protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta),
      );
    } else if (isInserting) {
      context.missing(_protocolMeta);
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    } else if (isInserting) {
      context.missing(_portMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('mqtt_version')) {
      context.handle(
        _mqttVersionMeta,
        mqttVersion.isAcceptableOrUnknown(
          data['mqtt_version']!,
          _mqttVersionMeta,
        ),
      );
    }
    if (data.containsKey('clean_session')) {
      context.handle(
        _cleanSessionMeta,
        cleanSession.isAcceptableOrUnknown(
          data['clean_session']!,
          _cleanSessionMeta,
        ),
      );
    }
    if (data.containsKey('keep_alive')) {
      context.handle(
        _keepAliveMeta,
        keepAlive.isAcceptableOrUnknown(data['keep_alive']!, _keepAliveMeta),
      );
    }
    if (data.containsKey('connect_timeout')) {
      context.handle(
        _connectTimeoutMeta,
        connectTimeout.isAcceptableOrUnknown(
          data['connect_timeout']!,
          _connectTimeoutMeta,
        ),
      );
    }
    if (data.containsKey('auto_reconnect')) {
      context.handle(
        _autoReconnectMeta,
        autoReconnect.isAcceptableOrUnknown(
          data['auto_reconnect']!,
          _autoReconnectMeta,
        ),
      );
    }
    if (data.containsKey('reconnect_interval')) {
      context.handle(
        _reconnectIntervalMeta,
        reconnectInterval.isAcceptableOrUnknown(
          data['reconnect_interval']!,
          _reconnectIntervalMeta,
        ),
      );
    }
    if (data.containsKey('ca_cert')) {
      context.handle(
        _caCertMeta,
        caCert.isAcceptableOrUnknown(data['ca_cert']!, _caCertMeta),
      );
    }
    if (data.containsKey('client_cert')) {
      context.handle(
        _clientCertMeta,
        clientCert.isAcceptableOrUnknown(data['client_cert']!, _clientCertMeta),
      );
    }
    if (data.containsKey('allow_invalid_cert')) {
      context.handle(
        _allowInvalidCertMeta,
        allowInvalidCert.isAcceptableOrUnknown(
          data['allow_invalid_cert']!,
          _allowInvalidCertMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('will_topic')) {
      context.handle(
        _willTopicMeta,
        willTopic.isAcceptableOrUnknown(data['will_topic']!, _willTopicMeta),
      );
    }
    if (data.containsKey('will_payload')) {
      context.handle(
        _willPayloadMeta,
        willPayload.isAcceptableOrUnknown(
          data['will_payload']!,
          _willPayloadMeta,
        ),
      );
    }
    if (data.containsKey('will_qos')) {
      context.handle(
        _willQosMeta,
        willQos.isAcceptableOrUnknown(data['will_qos']!, _willQosMeta),
      );
    }
    if (data.containsKey('will_retain')) {
      context.handle(
        _willRetainMeta,
        willRetain.isAcceptableOrUnknown(data['will_retain']!, _willRetainMeta),
      );
    }
    if (data.containsKey('mqtt5_options')) {
      context.handle(
        _mqtt5OptionsMeta,
        mqtt5Options.isAcceptableOrUnknown(
          data['mqtt5_options']!,
          _mqtt5OptionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConnectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConnectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      protocol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol'],
      )!,
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      ),
      mqttVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mqtt_version'],
      )!,
      cleanSession: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}clean_session'],
      )!,
      keepAlive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}keep_alive'],
      )!,
      connectTimeout: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connect_timeout'],
      )!,
      autoReconnect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_reconnect'],
      )!,
      reconnectInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reconnect_interval'],
      )!,
      caCert: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ca_cert'],
      ),
      clientCert: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_cert'],
      ),
      allowInvalidCert: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_invalid_cert'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      willTopic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}will_topic'],
      ),
      willPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}will_payload'],
      ),
      willQos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}will_qos'],
      )!,
      willRetain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}will_retain'],
      )!,
      mqtt5Options: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mqtt5_options'],
      ),
    );
  }

  @override
  $ConnectionsTable createAlias(String alias) {
    return $ConnectionsTable(attachedDatabase, alias);
  }
}

class ConnectionRow extends DataClass implements Insertable<ConnectionRow> {
  final int id;
  final String name;
  final String protocol;
  final String host;
  final int port;
  final String path;
  final String clientId;
  final String? username;
  final String mqttVersion;
  final bool cleanSession;
  final int keepAlive;
  final int connectTimeout;
  final bool autoReconnect;
  final int reconnectInterval;
  final String? caCert;
  final String? clientCert;
  final bool allowInvalidCert;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? willTopic;
  final String? willPayload;
  final int willQos;
  final bool willRetain;

  /// MQTT 5 CONNECT/will properties as JSON (schema 6).
  final String? mqtt5Options;
  const ConnectionRow({
    required this.id,
    required this.name,
    required this.protocol,
    required this.host,
    required this.port,
    required this.path,
    required this.clientId,
    this.username,
    required this.mqttVersion,
    required this.cleanSession,
    required this.keepAlive,
    required this.connectTimeout,
    required this.autoReconnect,
    required this.reconnectInterval,
    this.caCert,
    this.clientCert,
    required this.allowInvalidCert,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.willTopic,
    this.willPayload,
    required this.willQos,
    required this.willRetain,
    this.mqtt5Options,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['protocol'] = Variable<String>(protocol);
    map['host'] = Variable<String>(host);
    map['port'] = Variable<int>(port);
    map['path'] = Variable<String>(path);
    map['client_id'] = Variable<String>(clientId);
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    map['mqtt_version'] = Variable<String>(mqttVersion);
    map['clean_session'] = Variable<bool>(cleanSession);
    map['keep_alive'] = Variable<int>(keepAlive);
    map['connect_timeout'] = Variable<int>(connectTimeout);
    map['auto_reconnect'] = Variable<bool>(autoReconnect);
    map['reconnect_interval'] = Variable<int>(reconnectInterval);
    if (!nullToAbsent || caCert != null) {
      map['ca_cert'] = Variable<String>(caCert);
    }
    if (!nullToAbsent || clientCert != null) {
      map['client_cert'] = Variable<String>(clientCert);
    }
    map['allow_invalid_cert'] = Variable<bool>(allowInvalidCert);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || willTopic != null) {
      map['will_topic'] = Variable<String>(willTopic);
    }
    if (!nullToAbsent || willPayload != null) {
      map['will_payload'] = Variable<String>(willPayload);
    }
    map['will_qos'] = Variable<int>(willQos);
    map['will_retain'] = Variable<bool>(willRetain);
    if (!nullToAbsent || mqtt5Options != null) {
      map['mqtt5_options'] = Variable<String>(mqtt5Options);
    }
    return map;
  }

  ConnectionsCompanion toCompanion(bool nullToAbsent) {
    return ConnectionsCompanion(
      id: Value(id),
      name: Value(name),
      protocol: Value(protocol),
      host: Value(host),
      port: Value(port),
      path: Value(path),
      clientId: Value(clientId),
      username: username == null && nullToAbsent
          ? const Value.absent()
          : Value(username),
      mqttVersion: Value(mqttVersion),
      cleanSession: Value(cleanSession),
      keepAlive: Value(keepAlive),
      connectTimeout: Value(connectTimeout),
      autoReconnect: Value(autoReconnect),
      reconnectInterval: Value(reconnectInterval),
      caCert: caCert == null && nullToAbsent
          ? const Value.absent()
          : Value(caCert),
      clientCert: clientCert == null && nullToAbsent
          ? const Value.absent()
          : Value(clientCert),
      allowInvalidCert: Value(allowInvalidCert),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      willTopic: willTopic == null && nullToAbsent
          ? const Value.absent()
          : Value(willTopic),
      willPayload: willPayload == null && nullToAbsent
          ? const Value.absent()
          : Value(willPayload),
      willQos: Value(willQos),
      willRetain: Value(willRetain),
      mqtt5Options: mqtt5Options == null && nullToAbsent
          ? const Value.absent()
          : Value(mqtt5Options),
    );
  }

  factory ConnectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConnectionRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      protocol: serializer.fromJson<String>(json['protocol']),
      host: serializer.fromJson<String>(json['host']),
      port: serializer.fromJson<int>(json['port']),
      path: serializer.fromJson<String>(json['path']),
      clientId: serializer.fromJson<String>(json['clientId']),
      username: serializer.fromJson<String?>(json['username']),
      mqttVersion: serializer.fromJson<String>(json['mqttVersion']),
      cleanSession: serializer.fromJson<bool>(json['cleanSession']),
      keepAlive: serializer.fromJson<int>(json['keepAlive']),
      connectTimeout: serializer.fromJson<int>(json['connectTimeout']),
      autoReconnect: serializer.fromJson<bool>(json['autoReconnect']),
      reconnectInterval: serializer.fromJson<int>(json['reconnectInterval']),
      caCert: serializer.fromJson<String?>(json['caCert']),
      clientCert: serializer.fromJson<String?>(json['clientCert']),
      allowInvalidCert: serializer.fromJson<bool>(json['allowInvalidCert']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      willTopic: serializer.fromJson<String?>(json['willTopic']),
      willPayload: serializer.fromJson<String?>(json['willPayload']),
      willQos: serializer.fromJson<int>(json['willQos']),
      willRetain: serializer.fromJson<bool>(json['willRetain']),
      mqtt5Options: serializer.fromJson<String?>(json['mqtt5Options']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'protocol': serializer.toJson<String>(protocol),
      'host': serializer.toJson<String>(host),
      'port': serializer.toJson<int>(port),
      'path': serializer.toJson<String>(path),
      'clientId': serializer.toJson<String>(clientId),
      'username': serializer.toJson<String?>(username),
      'mqttVersion': serializer.toJson<String>(mqttVersion),
      'cleanSession': serializer.toJson<bool>(cleanSession),
      'keepAlive': serializer.toJson<int>(keepAlive),
      'connectTimeout': serializer.toJson<int>(connectTimeout),
      'autoReconnect': serializer.toJson<bool>(autoReconnect),
      'reconnectInterval': serializer.toJson<int>(reconnectInterval),
      'caCert': serializer.toJson<String?>(caCert),
      'clientCert': serializer.toJson<String?>(clientCert),
      'allowInvalidCert': serializer.toJson<bool>(allowInvalidCert),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'willTopic': serializer.toJson<String?>(willTopic),
      'willPayload': serializer.toJson<String?>(willPayload),
      'willQos': serializer.toJson<int>(willQos),
      'willRetain': serializer.toJson<bool>(willRetain),
      'mqtt5Options': serializer.toJson<String?>(mqtt5Options),
    };
  }

  ConnectionRow copyWith({
    int? id,
    String? name,
    String? protocol,
    String? host,
    int? port,
    String? path,
    String? clientId,
    Value<String?> username = const Value.absent(),
    String? mqttVersion,
    bool? cleanSession,
    int? keepAlive,
    int? connectTimeout,
    bool? autoReconnect,
    int? reconnectInterval,
    Value<String?> caCert = const Value.absent(),
    Value<String?> clientCert = const Value.absent(),
    bool? allowInvalidCert,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> willTopic = const Value.absent(),
    Value<String?> willPayload = const Value.absent(),
    int? willQos,
    bool? willRetain,
    Value<String?> mqtt5Options = const Value.absent(),
  }) => ConnectionRow(
    id: id ?? this.id,
    name: name ?? this.name,
    protocol: protocol ?? this.protocol,
    host: host ?? this.host,
    port: port ?? this.port,
    path: path ?? this.path,
    clientId: clientId ?? this.clientId,
    username: username.present ? username.value : this.username,
    mqttVersion: mqttVersion ?? this.mqttVersion,
    cleanSession: cleanSession ?? this.cleanSession,
    keepAlive: keepAlive ?? this.keepAlive,
    connectTimeout: connectTimeout ?? this.connectTimeout,
    autoReconnect: autoReconnect ?? this.autoReconnect,
    reconnectInterval: reconnectInterval ?? this.reconnectInterval,
    caCert: caCert.present ? caCert.value : this.caCert,
    clientCert: clientCert.present ? clientCert.value : this.clientCert,
    allowInvalidCert: allowInvalidCert ?? this.allowInvalidCert,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    willTopic: willTopic.present ? willTopic.value : this.willTopic,
    willPayload: willPayload.present ? willPayload.value : this.willPayload,
    willQos: willQos ?? this.willQos,
    willRetain: willRetain ?? this.willRetain,
    mqtt5Options: mqtt5Options.present ? mqtt5Options.value : this.mqtt5Options,
  );
  ConnectionRow copyWithCompanion(ConnectionsCompanion data) {
    return ConnectionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      host: data.host.present ? data.host.value : this.host,
      port: data.port.present ? data.port.value : this.port,
      path: data.path.present ? data.path.value : this.path,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      username: data.username.present ? data.username.value : this.username,
      mqttVersion: data.mqttVersion.present
          ? data.mqttVersion.value
          : this.mqttVersion,
      cleanSession: data.cleanSession.present
          ? data.cleanSession.value
          : this.cleanSession,
      keepAlive: data.keepAlive.present ? data.keepAlive.value : this.keepAlive,
      connectTimeout: data.connectTimeout.present
          ? data.connectTimeout.value
          : this.connectTimeout,
      autoReconnect: data.autoReconnect.present
          ? data.autoReconnect.value
          : this.autoReconnect,
      reconnectInterval: data.reconnectInterval.present
          ? data.reconnectInterval.value
          : this.reconnectInterval,
      caCert: data.caCert.present ? data.caCert.value : this.caCert,
      clientCert: data.clientCert.present
          ? data.clientCert.value
          : this.clientCert,
      allowInvalidCert: data.allowInvalidCert.present
          ? data.allowInvalidCert.value
          : this.allowInvalidCert,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      willTopic: data.willTopic.present ? data.willTopic.value : this.willTopic,
      willPayload: data.willPayload.present
          ? data.willPayload.value
          : this.willPayload,
      willQos: data.willQos.present ? data.willQos.value : this.willQos,
      willRetain: data.willRetain.present
          ? data.willRetain.value
          : this.willRetain,
      mqtt5Options: data.mqtt5Options.present
          ? data.mqtt5Options.value
          : this.mqtt5Options,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConnectionRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('protocol: $protocol, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('path: $path, ')
          ..write('clientId: $clientId, ')
          ..write('username: $username, ')
          ..write('mqttVersion: $mqttVersion, ')
          ..write('cleanSession: $cleanSession, ')
          ..write('keepAlive: $keepAlive, ')
          ..write('connectTimeout: $connectTimeout, ')
          ..write('autoReconnect: $autoReconnect, ')
          ..write('reconnectInterval: $reconnectInterval, ')
          ..write('caCert: $caCert, ')
          ..write('clientCert: $clientCert, ')
          ..write('allowInvalidCert: $allowInvalidCert, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('willTopic: $willTopic, ')
          ..write('willPayload: $willPayload, ')
          ..write('willQos: $willQos, ')
          ..write('willRetain: $willRetain, ')
          ..write('mqtt5Options: $mqtt5Options')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    protocol,
    host,
    port,
    path,
    clientId,
    username,
    mqttVersion,
    cleanSession,
    keepAlive,
    connectTimeout,
    autoReconnect,
    reconnectInterval,
    caCert,
    clientCert,
    allowInvalidCert,
    sortOrder,
    createdAt,
    updatedAt,
    willTopic,
    willPayload,
    willQos,
    willRetain,
    mqtt5Options,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConnectionRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.protocol == this.protocol &&
          other.host == this.host &&
          other.port == this.port &&
          other.path == this.path &&
          other.clientId == this.clientId &&
          other.username == this.username &&
          other.mqttVersion == this.mqttVersion &&
          other.cleanSession == this.cleanSession &&
          other.keepAlive == this.keepAlive &&
          other.connectTimeout == this.connectTimeout &&
          other.autoReconnect == this.autoReconnect &&
          other.reconnectInterval == this.reconnectInterval &&
          other.caCert == this.caCert &&
          other.clientCert == this.clientCert &&
          other.allowInvalidCert == this.allowInvalidCert &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.willTopic == this.willTopic &&
          other.willPayload == this.willPayload &&
          other.willQos == this.willQos &&
          other.willRetain == this.willRetain &&
          other.mqtt5Options == this.mqtt5Options);
}

class ConnectionsCompanion extends UpdateCompanion<ConnectionRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> protocol;
  final Value<String> host;
  final Value<int> port;
  final Value<String> path;
  final Value<String> clientId;
  final Value<String?> username;
  final Value<String> mqttVersion;
  final Value<bool> cleanSession;
  final Value<int> keepAlive;
  final Value<int> connectTimeout;
  final Value<bool> autoReconnect;
  final Value<int> reconnectInterval;
  final Value<String?> caCert;
  final Value<String?> clientCert;
  final Value<bool> allowInvalidCert;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> willTopic;
  final Value<String?> willPayload;
  final Value<int> willQos;
  final Value<bool> willRetain;
  final Value<String?> mqtt5Options;
  const ConnectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.protocol = const Value.absent(),
    this.host = const Value.absent(),
    this.port = const Value.absent(),
    this.path = const Value.absent(),
    this.clientId = const Value.absent(),
    this.username = const Value.absent(),
    this.mqttVersion = const Value.absent(),
    this.cleanSession = const Value.absent(),
    this.keepAlive = const Value.absent(),
    this.connectTimeout = const Value.absent(),
    this.autoReconnect = const Value.absent(),
    this.reconnectInterval = const Value.absent(),
    this.caCert = const Value.absent(),
    this.clientCert = const Value.absent(),
    this.allowInvalidCert = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.willTopic = const Value.absent(),
    this.willPayload = const Value.absent(),
    this.willQos = const Value.absent(),
    this.willRetain = const Value.absent(),
    this.mqtt5Options = const Value.absent(),
  });
  ConnectionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String protocol,
    required String host,
    required int port,
    this.path = const Value.absent(),
    required String clientId,
    this.username = const Value.absent(),
    this.mqttVersion = const Value.absent(),
    this.cleanSession = const Value.absent(),
    this.keepAlive = const Value.absent(),
    this.connectTimeout = const Value.absent(),
    this.autoReconnect = const Value.absent(),
    this.reconnectInterval = const Value.absent(),
    this.caCert = const Value.absent(),
    this.clientCert = const Value.absent(),
    this.allowInvalidCert = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.willTopic = const Value.absent(),
    this.willPayload = const Value.absent(),
    this.willQos = const Value.absent(),
    this.willRetain = const Value.absent(),
    this.mqtt5Options = const Value.absent(),
  }) : name = Value(name),
       protocol = Value(protocol),
       host = Value(host),
       port = Value(port),
       clientId = Value(clientId);
  static Insertable<ConnectionRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? protocol,
    Expression<String>? host,
    Expression<int>? port,
    Expression<String>? path,
    Expression<String>? clientId,
    Expression<String>? username,
    Expression<String>? mqttVersion,
    Expression<bool>? cleanSession,
    Expression<int>? keepAlive,
    Expression<int>? connectTimeout,
    Expression<bool>? autoReconnect,
    Expression<int>? reconnectInterval,
    Expression<String>? caCert,
    Expression<String>? clientCert,
    Expression<bool>? allowInvalidCert,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? willTopic,
    Expression<String>? willPayload,
    Expression<int>? willQos,
    Expression<bool>? willRetain,
    Expression<String>? mqtt5Options,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (protocol != null) 'protocol': protocol,
      if (host != null) 'host': host,
      if (port != null) 'port': port,
      if (path != null) 'path': path,
      if (clientId != null) 'client_id': clientId,
      if (username != null) 'username': username,
      if (mqttVersion != null) 'mqtt_version': mqttVersion,
      if (cleanSession != null) 'clean_session': cleanSession,
      if (keepAlive != null) 'keep_alive': keepAlive,
      if (connectTimeout != null) 'connect_timeout': connectTimeout,
      if (autoReconnect != null) 'auto_reconnect': autoReconnect,
      if (reconnectInterval != null) 'reconnect_interval': reconnectInterval,
      if (caCert != null) 'ca_cert': caCert,
      if (clientCert != null) 'client_cert': clientCert,
      if (allowInvalidCert != null) 'allow_invalid_cert': allowInvalidCert,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (willTopic != null) 'will_topic': willTopic,
      if (willPayload != null) 'will_payload': willPayload,
      if (willQos != null) 'will_qos': willQos,
      if (willRetain != null) 'will_retain': willRetain,
      if (mqtt5Options != null) 'mqtt5_options': mqtt5Options,
    });
  }

  ConnectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? protocol,
    Value<String>? host,
    Value<int>? port,
    Value<String>? path,
    Value<String>? clientId,
    Value<String?>? username,
    Value<String>? mqttVersion,
    Value<bool>? cleanSession,
    Value<int>? keepAlive,
    Value<int>? connectTimeout,
    Value<bool>? autoReconnect,
    Value<int>? reconnectInterval,
    Value<String?>? caCert,
    Value<String?>? clientCert,
    Value<bool>? allowInvalidCert,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? willTopic,
    Value<String?>? willPayload,
    Value<int>? willQos,
    Value<bool>? willRetain,
    Value<String?>? mqtt5Options,
  }) {
    return ConnectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      protocol: protocol ?? this.protocol,
      host: host ?? this.host,
      port: port ?? this.port,
      path: path ?? this.path,
      clientId: clientId ?? this.clientId,
      username: username ?? this.username,
      mqttVersion: mqttVersion ?? this.mqttVersion,
      cleanSession: cleanSession ?? this.cleanSession,
      keepAlive: keepAlive ?? this.keepAlive,
      connectTimeout: connectTimeout ?? this.connectTimeout,
      autoReconnect: autoReconnect ?? this.autoReconnect,
      reconnectInterval: reconnectInterval ?? this.reconnectInterval,
      caCert: caCert ?? this.caCert,
      clientCert: clientCert ?? this.clientCert,
      allowInvalidCert: allowInvalidCert ?? this.allowInvalidCert,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      willTopic: willTopic ?? this.willTopic,
      willPayload: willPayload ?? this.willPayload,
      willQos: willQos ?? this.willQos,
      willRetain: willRetain ?? this.willRetain,
      mqtt5Options: mqtt5Options ?? this.mqtt5Options,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (mqttVersion.present) {
      map['mqtt_version'] = Variable<String>(mqttVersion.value);
    }
    if (cleanSession.present) {
      map['clean_session'] = Variable<bool>(cleanSession.value);
    }
    if (keepAlive.present) {
      map['keep_alive'] = Variable<int>(keepAlive.value);
    }
    if (connectTimeout.present) {
      map['connect_timeout'] = Variable<int>(connectTimeout.value);
    }
    if (autoReconnect.present) {
      map['auto_reconnect'] = Variable<bool>(autoReconnect.value);
    }
    if (reconnectInterval.present) {
      map['reconnect_interval'] = Variable<int>(reconnectInterval.value);
    }
    if (caCert.present) {
      map['ca_cert'] = Variable<String>(caCert.value);
    }
    if (clientCert.present) {
      map['client_cert'] = Variable<String>(clientCert.value);
    }
    if (allowInvalidCert.present) {
      map['allow_invalid_cert'] = Variable<bool>(allowInvalidCert.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (willTopic.present) {
      map['will_topic'] = Variable<String>(willTopic.value);
    }
    if (willPayload.present) {
      map['will_payload'] = Variable<String>(willPayload.value);
    }
    if (willQos.present) {
      map['will_qos'] = Variable<int>(willQos.value);
    }
    if (willRetain.present) {
      map['will_retain'] = Variable<bool>(willRetain.value);
    }
    if (mqtt5Options.present) {
      map['mqtt5_options'] = Variable<String>(mqtt5Options.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConnectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('protocol: $protocol, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('path: $path, ')
          ..write('clientId: $clientId, ')
          ..write('username: $username, ')
          ..write('mqttVersion: $mqttVersion, ')
          ..write('cleanSession: $cleanSession, ')
          ..write('keepAlive: $keepAlive, ')
          ..write('connectTimeout: $connectTimeout, ')
          ..write('autoReconnect: $autoReconnect, ')
          ..write('reconnectInterval: $reconnectInterval, ')
          ..write('caCert: $caCert, ')
          ..write('clientCert: $clientCert, ')
          ..write('allowInvalidCert: $allowInvalidCert, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('willTopic: $willTopic, ')
          ..write('willPayload: $willPayload, ')
          ..write('willQos: $willQos, ')
          ..write('willRetain: $willRetain, ')
          ..write('mqtt5Options: $mqtt5Options')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, SubscriptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<int> connectionId = GeneratedColumn<int>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qosMeta = const VerificationMeta('qos');
  @override
  late final GeneratedColumn<int> qos = GeneratedColumn<int>(
    'qos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _payloadFormatMeta = const VerificationMeta(
    'payloadFormat',
  );
  @override
  late final GeneratedColumn<String> payloadFormat = GeneratedColumn<String>(
    'payload_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _mqtt5OptionsMeta = const VerificationMeta(
    'mqtt5Options',
  );
  @override
  late final GeneratedColumn<String> mqtt5Options = GeneratedColumn<String>(
    'mqtt5_options',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    connectionId,
    topic,
    qos,
    color,
    alias,
    enabled,
    payloadFormat,
    sortOrder,
    createdAt,
    mqtt5Options,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubscriptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('qos')) {
      context.handle(
        _qosMeta,
        qos.isAcceptableOrUnknown(data['qos']!, _qosMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('payload_format')) {
      context.handle(
        _payloadFormatMeta,
        payloadFormat.isAcceptableOrUnknown(
          data['payload_format']!,
          _payloadFormatMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('mqtt5_options')) {
      context.handle(
        _mqtt5OptionsMeta,
        mqtt5Options.isAcceptableOrUnknown(
          data['mqtt5_options']!,
          _mqtt5OptionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {connectionId, topic},
  ];
  @override
  SubscriptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubscriptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connection_id'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      qos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qos'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      payloadFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_format'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      mqtt5Options: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mqtt5_options'],
      ),
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }
}

class SubscriptionRow extends DataClass implements Insertable<SubscriptionRow> {
  final int id;
  final int connectionId;
  final String topic;
  final int qos;

  /// ARGB colour.
  final int color;
  final String? alias;
  final bool enabled;
  final String payloadFormat;
  final int sortOrder;
  final DateTime createdAt;

  /// MQTT 5 subscribe options as JSON; null = defaults (schema 6).
  final String? mqtt5Options;
  const SubscriptionRow({
    required this.id,
    required this.connectionId,
    required this.topic,
    required this.qos,
    required this.color,
    this.alias,
    required this.enabled,
    required this.payloadFormat,
    required this.sortOrder,
    required this.createdAt,
    this.mqtt5Options,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['connection_id'] = Variable<int>(connectionId);
    map['topic'] = Variable<String>(topic);
    map['qos'] = Variable<int>(qos);
    map['color'] = Variable<int>(color);
    if (!nullToAbsent || alias != null) {
      map['alias'] = Variable<String>(alias);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['payload_format'] = Variable<String>(payloadFormat);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || mqtt5Options != null) {
      map['mqtt5_options'] = Variable<String>(mqtt5Options);
    }
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      connectionId: Value(connectionId),
      topic: Value(topic),
      qos: Value(qos),
      color: Value(color),
      alias: alias == null && nullToAbsent
          ? const Value.absent()
          : Value(alias),
      enabled: Value(enabled),
      payloadFormat: Value(payloadFormat),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      mqtt5Options: mqtt5Options == null && nullToAbsent
          ? const Value.absent()
          : Value(mqtt5Options),
    );
  }

  factory SubscriptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubscriptionRow(
      id: serializer.fromJson<int>(json['id']),
      connectionId: serializer.fromJson<int>(json['connectionId']),
      topic: serializer.fromJson<String>(json['topic']),
      qos: serializer.fromJson<int>(json['qos']),
      color: serializer.fromJson<int>(json['color']),
      alias: serializer.fromJson<String?>(json['alias']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      payloadFormat: serializer.fromJson<String>(json['payloadFormat']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      mqtt5Options: serializer.fromJson<String?>(json['mqtt5Options']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'connectionId': serializer.toJson<int>(connectionId),
      'topic': serializer.toJson<String>(topic),
      'qos': serializer.toJson<int>(qos),
      'color': serializer.toJson<int>(color),
      'alias': serializer.toJson<String?>(alias),
      'enabled': serializer.toJson<bool>(enabled),
      'payloadFormat': serializer.toJson<String>(payloadFormat),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'mqtt5Options': serializer.toJson<String?>(mqtt5Options),
    };
  }

  SubscriptionRow copyWith({
    int? id,
    int? connectionId,
    String? topic,
    int? qos,
    int? color,
    Value<String?> alias = const Value.absent(),
    bool? enabled,
    String? payloadFormat,
    int? sortOrder,
    DateTime? createdAt,
    Value<String?> mqtt5Options = const Value.absent(),
  }) => SubscriptionRow(
    id: id ?? this.id,
    connectionId: connectionId ?? this.connectionId,
    topic: topic ?? this.topic,
    qos: qos ?? this.qos,
    color: color ?? this.color,
    alias: alias.present ? alias.value : this.alias,
    enabled: enabled ?? this.enabled,
    payloadFormat: payloadFormat ?? this.payloadFormat,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    mqtt5Options: mqtt5Options.present ? mqtt5Options.value : this.mqtt5Options,
  );
  SubscriptionRow copyWithCompanion(SubscriptionsCompanion data) {
    return SubscriptionRow(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      topic: data.topic.present ? data.topic.value : this.topic,
      qos: data.qos.present ? data.qos.value : this.qos,
      color: data.color.present ? data.color.value : this.color,
      alias: data.alias.present ? data.alias.value : this.alias,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      payloadFormat: data.payloadFormat.present
          ? data.payloadFormat.value
          : this.payloadFormat,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      mqtt5Options: data.mqtt5Options.present
          ? data.mqtt5Options.value
          : this.mqtt5Options,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionRow(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('topic: $topic, ')
          ..write('qos: $qos, ')
          ..write('color: $color, ')
          ..write('alias: $alias, ')
          ..write('enabled: $enabled, ')
          ..write('payloadFormat: $payloadFormat, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('mqtt5Options: $mqtt5Options')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    connectionId,
    topic,
    qos,
    color,
    alias,
    enabled,
    payloadFormat,
    sortOrder,
    createdAt,
    mqtt5Options,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubscriptionRow &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.topic == this.topic &&
          other.qos == this.qos &&
          other.color == this.color &&
          other.alias == this.alias &&
          other.enabled == this.enabled &&
          other.payloadFormat == this.payloadFormat &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.mqtt5Options == this.mqtt5Options);
}

class SubscriptionsCompanion extends UpdateCompanion<SubscriptionRow> {
  final Value<int> id;
  final Value<int> connectionId;
  final Value<String> topic;
  final Value<int> qos;
  final Value<int> color;
  final Value<String?> alias;
  final Value<bool> enabled;
  final Value<String> payloadFormat;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<String?> mqtt5Options;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.topic = const Value.absent(),
    this.qos = const Value.absent(),
    this.color = const Value.absent(),
    this.alias = const Value.absent(),
    this.enabled = const Value.absent(),
    this.payloadFormat = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.mqtt5Options = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    this.id = const Value.absent(),
    required int connectionId,
    required String topic,
    this.qos = const Value.absent(),
    required int color,
    this.alias = const Value.absent(),
    this.enabled = const Value.absent(),
    this.payloadFormat = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.mqtt5Options = const Value.absent(),
  }) : connectionId = Value(connectionId),
       topic = Value(topic),
       color = Value(color);
  static Insertable<SubscriptionRow> custom({
    Expression<int>? id,
    Expression<int>? connectionId,
    Expression<String>? topic,
    Expression<int>? qos,
    Expression<int>? color,
    Expression<String>? alias,
    Expression<bool>? enabled,
    Expression<String>? payloadFormat,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<String>? mqtt5Options,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (topic != null) 'topic': topic,
      if (qos != null) 'qos': qos,
      if (color != null) 'color': color,
      if (alias != null) 'alias': alias,
      if (enabled != null) 'enabled': enabled,
      if (payloadFormat != null) 'payload_format': payloadFormat,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (mqtt5Options != null) 'mqtt5_options': mqtt5Options,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<int>? id,
    Value<int>? connectionId,
    Value<String>? topic,
    Value<int>? qos,
    Value<int>? color,
    Value<String?>? alias,
    Value<bool>? enabled,
    Value<String>? payloadFormat,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<String?>? mqtt5Options,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      topic: topic ?? this.topic,
      qos: qos ?? this.qos,
      color: color ?? this.color,
      alias: alias ?? this.alias,
      enabled: enabled ?? this.enabled,
      payloadFormat: payloadFormat ?? this.payloadFormat,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      mqtt5Options: mqtt5Options ?? this.mqtt5Options,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (connectionId.present) {
      map['connection_id'] = Variable<int>(connectionId.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (qos.present) {
      map['qos'] = Variable<int>(qos.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (payloadFormat.present) {
      map['payload_format'] = Variable<String>(payloadFormat.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (mqtt5Options.present) {
      map['mqtt5_options'] = Variable<String>(mqtt5Options.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('topic: $topic, ')
          ..write('qos: $qos, ')
          ..write('color: $color, ')
          ..write('alias: $alias, ')
          ..write('enabled: $enabled, ')
          ..write('payloadFormat: $payloadFormat, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('mqtt5Options: $mqtt5Options')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages
    with TableInfo<$MessagesTable, MessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<int> connectionId = GeneratedColumn<int>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<Uint8List> payload = GeneratedColumn<Uint8List>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qosMeta = const VerificationMeta('qos');
  @override
  late final GeneratedColumn<int> qos = GeneratedColumn<int>(
    'qos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _retainMeta = const VerificationMeta('retain');
  @override
  late final GeneratedColumn<bool> retain = GeneratedColumn<bool>(
    'retain',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("retain" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _outgoingMeta = const VerificationMeta(
    'outgoing',
  );
  @override
  late final GeneratedColumn<bool> outgoing = GeneratedColumn<bool>(
    'outgoing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("outgoing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propertiesMeta = const VerificationMeta(
    'properties',
  );
  @override
  late final GeneratedColumn<String> properties = GeneratedColumn<String>(
    'properties',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    connectionId,
    topic,
    payload,
    qos,
    retain,
    outgoing,
    timestamp,
    properties,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('qos')) {
      context.handle(
        _qosMeta,
        qos.isAcceptableOrUnknown(data['qos']!, _qosMeta),
      );
    }
    if (data.containsKey('retain')) {
      context.handle(
        _retainMeta,
        retain.isAcceptableOrUnknown(data['retain']!, _retainMeta),
      );
    }
    if (data.containsKey('outgoing')) {
      context.handle(
        _outgoingMeta,
        outgoing.isAcceptableOrUnknown(data['outgoing']!, _outgoingMeta),
      );
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('properties')) {
      context.handle(
        _propertiesMeta,
        properties.isAcceptableOrUnknown(data['properties']!, _propertiesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connection_id'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}payload'],
      )!,
      qos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qos'],
      )!,
      retain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}retain'],
      )!,
      outgoing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}outgoing'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp'],
      )!,
      properties: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}properties'],
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class MessageRow extends DataClass implements Insertable<MessageRow> {
  final int id;
  final int connectionId;
  final String topic;
  final Uint8List payload;
  final int qos;
  final bool retain;
  final bool outgoing;

  /// Milliseconds since epoch (Drift's DateTime column keeps only seconds).
  final int timestamp;

  /// MQTT 5 PUBLISH properties as JSON; null when there were none (schema 6).
  final String? properties;
  const MessageRow({
    required this.id,
    required this.connectionId,
    required this.topic,
    required this.payload,
    required this.qos,
    required this.retain,
    required this.outgoing,
    required this.timestamp,
    this.properties,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['connection_id'] = Variable<int>(connectionId);
    map['topic'] = Variable<String>(topic);
    map['payload'] = Variable<Uint8List>(payload);
    map['qos'] = Variable<int>(qos);
    map['retain'] = Variable<bool>(retain);
    map['outgoing'] = Variable<bool>(outgoing);
    map['timestamp'] = Variable<int>(timestamp);
    if (!nullToAbsent || properties != null) {
      map['properties'] = Variable<String>(properties);
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      connectionId: Value(connectionId),
      topic: Value(topic),
      payload: Value(payload),
      qos: Value(qos),
      retain: Value(retain),
      outgoing: Value(outgoing),
      timestamp: Value(timestamp),
      properties: properties == null && nullToAbsent
          ? const Value.absent()
          : Value(properties),
    );
  }

  factory MessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageRow(
      id: serializer.fromJson<int>(json['id']),
      connectionId: serializer.fromJson<int>(json['connectionId']),
      topic: serializer.fromJson<String>(json['topic']),
      payload: serializer.fromJson<Uint8List>(json['payload']),
      qos: serializer.fromJson<int>(json['qos']),
      retain: serializer.fromJson<bool>(json['retain']),
      outgoing: serializer.fromJson<bool>(json['outgoing']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
      properties: serializer.fromJson<String?>(json['properties']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'connectionId': serializer.toJson<int>(connectionId),
      'topic': serializer.toJson<String>(topic),
      'payload': serializer.toJson<Uint8List>(payload),
      'qos': serializer.toJson<int>(qos),
      'retain': serializer.toJson<bool>(retain),
      'outgoing': serializer.toJson<bool>(outgoing),
      'timestamp': serializer.toJson<int>(timestamp),
      'properties': serializer.toJson<String?>(properties),
    };
  }

  MessageRow copyWith({
    int? id,
    int? connectionId,
    String? topic,
    Uint8List? payload,
    int? qos,
    bool? retain,
    bool? outgoing,
    int? timestamp,
    Value<String?> properties = const Value.absent(),
  }) => MessageRow(
    id: id ?? this.id,
    connectionId: connectionId ?? this.connectionId,
    topic: topic ?? this.topic,
    payload: payload ?? this.payload,
    qos: qos ?? this.qos,
    retain: retain ?? this.retain,
    outgoing: outgoing ?? this.outgoing,
    timestamp: timestamp ?? this.timestamp,
    properties: properties.present ? properties.value : this.properties,
  );
  MessageRow copyWithCompanion(MessagesCompanion data) {
    return MessageRow(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      topic: data.topic.present ? data.topic.value : this.topic,
      payload: data.payload.present ? data.payload.value : this.payload,
      qos: data.qos.present ? data.qos.value : this.qos,
      retain: data.retain.present ? data.retain.value : this.retain,
      outgoing: data.outgoing.present ? data.outgoing.value : this.outgoing,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      properties: data.properties.present
          ? data.properties.value
          : this.properties,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageRow(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('topic: $topic, ')
          ..write('payload: $payload, ')
          ..write('qos: $qos, ')
          ..write('retain: $retain, ')
          ..write('outgoing: $outgoing, ')
          ..write('timestamp: $timestamp, ')
          ..write('properties: $properties')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    connectionId,
    topic,
    $driftBlobEquality.hash(payload),
    qos,
    retain,
    outgoing,
    timestamp,
    properties,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageRow &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.topic == this.topic &&
          $driftBlobEquality.equals(other.payload, this.payload) &&
          other.qos == this.qos &&
          other.retain == this.retain &&
          other.outgoing == this.outgoing &&
          other.timestamp == this.timestamp &&
          other.properties == this.properties);
}

class MessagesCompanion extends UpdateCompanion<MessageRow> {
  final Value<int> id;
  final Value<int> connectionId;
  final Value<String> topic;
  final Value<Uint8List> payload;
  final Value<int> qos;
  final Value<bool> retain;
  final Value<bool> outgoing;
  final Value<int> timestamp;
  final Value<String?> properties;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.topic = const Value.absent(),
    this.payload = const Value.absent(),
    this.qos = const Value.absent(),
    this.retain = const Value.absent(),
    this.outgoing = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.properties = const Value.absent(),
  });
  MessagesCompanion.insert({
    this.id = const Value.absent(),
    required int connectionId,
    required String topic,
    required Uint8List payload,
    this.qos = const Value.absent(),
    this.retain = const Value.absent(),
    this.outgoing = const Value.absent(),
    required int timestamp,
    this.properties = const Value.absent(),
  }) : connectionId = Value(connectionId),
       topic = Value(topic),
       payload = Value(payload),
       timestamp = Value(timestamp);
  static Insertable<MessageRow> custom({
    Expression<int>? id,
    Expression<int>? connectionId,
    Expression<String>? topic,
    Expression<Uint8List>? payload,
    Expression<int>? qos,
    Expression<bool>? retain,
    Expression<bool>? outgoing,
    Expression<int>? timestamp,
    Expression<String>? properties,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (topic != null) 'topic': topic,
      if (payload != null) 'payload': payload,
      if (qos != null) 'qos': qos,
      if (retain != null) 'retain': retain,
      if (outgoing != null) 'outgoing': outgoing,
      if (timestamp != null) 'timestamp': timestamp,
      if (properties != null) 'properties': properties,
    });
  }

  MessagesCompanion copyWith({
    Value<int>? id,
    Value<int>? connectionId,
    Value<String>? topic,
    Value<Uint8List>? payload,
    Value<int>? qos,
    Value<bool>? retain,
    Value<bool>? outgoing,
    Value<int>? timestamp,
    Value<String?>? properties,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      topic: topic ?? this.topic,
      payload: payload ?? this.payload,
      qos: qos ?? this.qos,
      retain: retain ?? this.retain,
      outgoing: outgoing ?? this.outgoing,
      timestamp: timestamp ?? this.timestamp,
      properties: properties ?? this.properties,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (connectionId.present) {
      map['connection_id'] = Variable<int>(connectionId.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (payload.present) {
      map['payload'] = Variable<Uint8List>(payload.value);
    }
    if (qos.present) {
      map['qos'] = Variable<int>(qos.value);
    }
    if (retain.present) {
      map['retain'] = Variable<bool>(retain.value);
    }
    if (outgoing.present) {
      map['outgoing'] = Variable<bool>(outgoing.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    if (properties.present) {
      map['properties'] = Variable<String>(properties.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('topic: $topic, ')
          ..write('payload: $payload, ')
          ..write('qos: $qos, ')
          ..write('retain: $retain, ')
          ..write('outgoing: $outgoing, ')
          ..write('timestamp: $timestamp, ')
          ..write('properties: $properties')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ConnectionsTable connections = $ConnectionsTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final Index messagesByConnection = Index(
    'messages_by_connection',
    'CREATE INDEX messages_by_connection ON messages (connection_id, id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settings,
    connections,
    subscriptions,
    messages,
    messagesByConnection,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subscriptions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('messages', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$ConnectionsTableCreateCompanionBuilder =
    ConnectionsCompanion Function({
      Value<int> id,
      required String name,
      required String protocol,
      required String host,
      required int port,
      Value<String> path,
      required String clientId,
      Value<String?> username,
      Value<String> mqttVersion,
      Value<bool> cleanSession,
      Value<int> keepAlive,
      Value<int> connectTimeout,
      Value<bool> autoReconnect,
      Value<int> reconnectInterval,
      Value<String?> caCert,
      Value<String?> clientCert,
      Value<bool> allowInvalidCert,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String?> willTopic,
      Value<String?> willPayload,
      Value<int> willQos,
      Value<bool> willRetain,
      Value<String?> mqtt5Options,
    });
typedef $$ConnectionsTableUpdateCompanionBuilder =
    ConnectionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> protocol,
      Value<String> host,
      Value<int> port,
      Value<String> path,
      Value<String> clientId,
      Value<String?> username,
      Value<String> mqttVersion,
      Value<bool> cleanSession,
      Value<int> keepAlive,
      Value<int> connectTimeout,
      Value<bool> autoReconnect,
      Value<int> reconnectInterval,
      Value<String?> caCert,
      Value<String?> clientCert,
      Value<bool> allowInvalidCert,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String?> willTopic,
      Value<String?> willPayload,
      Value<int> willQos,
      Value<bool> willRetain,
      Value<String?> mqtt5Options,
    });

final class $$ConnectionsTableReferences
    extends BaseReferences<_$AppDatabase, $ConnectionsTable, ConnectionRow> {
  $$ConnectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SubscriptionsTable, List<SubscriptionRow>>
  _subscriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subscriptions,
    aliasName: 'connections__id__subscriptions__connection_id',
  );

  $$SubscriptionsTableProcessedTableManager get subscriptionsRefs {
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_subscriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MessagesTable, List<MessageRow>>
  _messagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'connections__id__messages__connection_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConnectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ConnectionsTable> {
  $$ConnectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mqttVersion => $composableBuilder(
    column: $table.mqttVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cleanSession => $composableBuilder(
    column: $table.cleanSession,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get keepAlive => $composableBuilder(
    column: $table.keepAlive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get connectTimeout => $composableBuilder(
    column: $table.connectTimeout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoReconnect => $composableBuilder(
    column: $table.autoReconnect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reconnectInterval => $composableBuilder(
    column: $table.reconnectInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caCert => $composableBuilder(
    column: $table.caCert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientCert => $composableBuilder(
    column: $table.clientCert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowInvalidCert => $composableBuilder(
    column: $table.allowInvalidCert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get willTopic => $composableBuilder(
    column: $table.willTopic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get willPayload => $composableBuilder(
    column: $table.willPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get willQos => $composableBuilder(
    column: $table.willQos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get willRetain => $composableBuilder(
    column: $table.willRetain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mqtt5Options => $composableBuilder(
    column: $table.mqtt5Options,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> subscriptionsRefs(
    Expression<bool> Function($$SubscriptionsTableFilterComposer f) f,
  ) {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConnectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConnectionsTable> {
  $$ConnectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mqttVersion => $composableBuilder(
    column: $table.mqttVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cleanSession => $composableBuilder(
    column: $table.cleanSession,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get keepAlive => $composableBuilder(
    column: $table.keepAlive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get connectTimeout => $composableBuilder(
    column: $table.connectTimeout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoReconnect => $composableBuilder(
    column: $table.autoReconnect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reconnectInterval => $composableBuilder(
    column: $table.reconnectInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caCert => $composableBuilder(
    column: $table.caCert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientCert => $composableBuilder(
    column: $table.clientCert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowInvalidCert => $composableBuilder(
    column: $table.allowInvalidCert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get willTopic => $composableBuilder(
    column: $table.willTopic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get willPayload => $composableBuilder(
    column: $table.willPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get willQos => $composableBuilder(
    column: $table.willQos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get willRetain => $composableBuilder(
    column: $table.willRetain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mqtt5Options => $composableBuilder(
    column: $table.mqtt5Options,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConnectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConnectionsTable> {
  $$ConnectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get mqttVersion => $composableBuilder(
    column: $table.mqttVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get cleanSession => $composableBuilder(
    column: $table.cleanSession,
    builder: (column) => column,
  );

  GeneratedColumn<int> get keepAlive =>
      $composableBuilder(column: $table.keepAlive, builder: (column) => column);

  GeneratedColumn<int> get connectTimeout => $composableBuilder(
    column: $table.connectTimeout,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoReconnect => $composableBuilder(
    column: $table.autoReconnect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reconnectInterval => $composableBuilder(
    column: $table.reconnectInterval,
    builder: (column) => column,
  );

  GeneratedColumn<String> get caCert =>
      $composableBuilder(column: $table.caCert, builder: (column) => column);

  GeneratedColumn<String> get clientCert => $composableBuilder(
    column: $table.clientCert,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get allowInvalidCert => $composableBuilder(
    column: $table.allowInvalidCert,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get willTopic =>
      $composableBuilder(column: $table.willTopic, builder: (column) => column);

  GeneratedColumn<String> get willPayload => $composableBuilder(
    column: $table.willPayload,
    builder: (column) => column,
  );

  GeneratedColumn<int> get willQos =>
      $composableBuilder(column: $table.willQos, builder: (column) => column);

  GeneratedColumn<bool> get willRetain => $composableBuilder(
    column: $table.willRetain,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mqtt5Options => $composableBuilder(
    column: $table.mqtt5Options,
    builder: (column) => column,
  );

  Expression<T> subscriptionsRefs<T extends Object>(
    Expression<T> Function($$SubscriptionsTableAnnotationComposer a) f,
  ) {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConnectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConnectionsTable,
          ConnectionRow,
          $$ConnectionsTableFilterComposer,
          $$ConnectionsTableOrderingComposer,
          $$ConnectionsTableAnnotationComposer,
          $$ConnectionsTableCreateCompanionBuilder,
          $$ConnectionsTableUpdateCompanionBuilder,
          (ConnectionRow, $$ConnectionsTableReferences),
          ConnectionRow,
          PrefetchHooks Function({bool subscriptionsRefs, bool messagesRefs})
        > {
  $$ConnectionsTableTableManager(_$AppDatabase db, $ConnectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConnectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConnectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConnectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<String> mqttVersion = const Value.absent(),
                Value<bool> cleanSession = const Value.absent(),
                Value<int> keepAlive = const Value.absent(),
                Value<int> connectTimeout = const Value.absent(),
                Value<bool> autoReconnect = const Value.absent(),
                Value<int> reconnectInterval = const Value.absent(),
                Value<String?> caCert = const Value.absent(),
                Value<String?> clientCert = const Value.absent(),
                Value<bool> allowInvalidCert = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> willTopic = const Value.absent(),
                Value<String?> willPayload = const Value.absent(),
                Value<int> willQos = const Value.absent(),
                Value<bool> willRetain = const Value.absent(),
                Value<String?> mqtt5Options = const Value.absent(),
              }) => ConnectionsCompanion(
                id: id,
                name: name,
                protocol: protocol,
                host: host,
                port: port,
                path: path,
                clientId: clientId,
                username: username,
                mqttVersion: mqttVersion,
                cleanSession: cleanSession,
                keepAlive: keepAlive,
                connectTimeout: connectTimeout,
                autoReconnect: autoReconnect,
                reconnectInterval: reconnectInterval,
                caCert: caCert,
                clientCert: clientCert,
                allowInvalidCert: allowInvalidCert,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                willTopic: willTopic,
                willPayload: willPayload,
                willQos: willQos,
                willRetain: willRetain,
                mqtt5Options: mqtt5Options,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String protocol,
                required String host,
                required int port,
                Value<String> path = const Value.absent(),
                required String clientId,
                Value<String?> username = const Value.absent(),
                Value<String> mqttVersion = const Value.absent(),
                Value<bool> cleanSession = const Value.absent(),
                Value<int> keepAlive = const Value.absent(),
                Value<int> connectTimeout = const Value.absent(),
                Value<bool> autoReconnect = const Value.absent(),
                Value<int> reconnectInterval = const Value.absent(),
                Value<String?> caCert = const Value.absent(),
                Value<String?> clientCert = const Value.absent(),
                Value<bool> allowInvalidCert = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> willTopic = const Value.absent(),
                Value<String?> willPayload = const Value.absent(),
                Value<int> willQos = const Value.absent(),
                Value<bool> willRetain = const Value.absent(),
                Value<String?> mqtt5Options = const Value.absent(),
              }) => ConnectionsCompanion.insert(
                id: id,
                name: name,
                protocol: protocol,
                host: host,
                port: port,
                path: path,
                clientId: clientId,
                username: username,
                mqttVersion: mqttVersion,
                cleanSession: cleanSession,
                keepAlive: keepAlive,
                connectTimeout: connectTimeout,
                autoReconnect: autoReconnect,
                reconnectInterval: reconnectInterval,
                caCert: caCert,
                clientCert: clientCert,
                allowInvalidCert: allowInvalidCert,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                willTopic: willTopic,
                willPayload: willPayload,
                willQos: willQos,
                willRetain: willRetain,
                mqtt5Options: mqtt5Options,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConnectionsTable, ConnectionRow>(table),
                  $$ConnectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({subscriptionsRefs = false, messagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subscriptionsRefs) db.subscriptions,
                    if (messagesRefs) db.messages,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subscriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ConnectionRow,
                          $ConnectionsTable,
                          SubscriptionRow,
                          $SubscriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._subscriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).subscriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (messagesRefs)
                        await $_getPrefetchedDataByColumns<
                          ConnectionRow,
                          $ConnectionsTable,
                          MessageRow,
                          $MessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._messagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).messagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ConnectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConnectionsTable,
      ConnectionRow,
      $$ConnectionsTableFilterComposer,
      $$ConnectionsTableOrderingComposer,
      $$ConnectionsTableAnnotationComposer,
      $$ConnectionsTableCreateCompanionBuilder,
      $$ConnectionsTableUpdateCompanionBuilder,
      (ConnectionRow, $$ConnectionsTableReferences),
      ConnectionRow,
      PrefetchHooks Function({bool subscriptionsRefs, bool messagesRefs})
    >;
typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      required int connectionId,
      required String topic,
      Value<int> qos,
      required int color,
      Value<String?> alias,
      Value<bool> enabled,
      Value<String> payloadFormat,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<String?> mqtt5Options,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      Value<int> connectionId,
      Value<String> topic,
      Value<int> qos,
      Value<int> color,
      Value<String?> alias,
      Value<bool> enabled,
      Value<String> payloadFormat,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<String?> mqtt5Options,
    });

final class $$SubscriptionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow> {
  $$SubscriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) => db
      .connections
      .createAlias('subscriptions__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<int>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qos => $composableBuilder(
    column: $table.qos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadFormat => $composableBuilder(
    column: $table.payloadFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mqtt5Options => $composableBuilder(
    column: $table.mqtt5Options,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qos => $composableBuilder(
    column: $table.qos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadFormat => $composableBuilder(
    column: $table.payloadFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mqtt5Options => $composableBuilder(
    column: $table.mqtt5Options,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<int> get qos =>
      $composableBuilder(column: $table.qos, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get payloadFormat => $composableBuilder(
    column: $table.payloadFormat,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get mqtt5Options => $composableBuilder(
    column: $table.mqtt5Options,
    builder: (column) => column,
  );

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          SubscriptionRow,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (SubscriptionRow, $$SubscriptionsTableReferences),
          SubscriptionRow,
          PrefetchHooks Function({bool connectionId})
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> connectionId = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<int> qos = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> payloadFormat = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> mqtt5Options = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                connectionId: connectionId,
                topic: topic,
                qos: qos,
                color: color,
                alias: alias,
                enabled: enabled,
                payloadFormat: payloadFormat,
                sortOrder: sortOrder,
                createdAt: createdAt,
                mqtt5Options: mqtt5Options,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int connectionId,
                required String topic,
                Value<int> qos = const Value.absent(),
                required int color,
                Value<String?> alias = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> payloadFormat = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> mqtt5Options = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                id: id,
                connectionId: connectionId,
                topic: topic,
                qos: qos,
                color: color,
                alias: alias,
                enabled: enabled,
                payloadFormat: payloadFormat,
                sortOrder: sortOrder,
                createdAt: createdAt,
                mqtt5Options: mqtt5Options,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionsTable, SubscriptionRow>(table),
                  $$SubscriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$SubscriptionsTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$SubscriptionsTableReferences
                            ._connectionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      SubscriptionRow,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (SubscriptionRow, $$SubscriptionsTableReferences),
      SubscriptionRow,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  Value<int> id,
  required int connectionId,
  required String topic,
  required Uint8List payload,
  Value<int> qos,
  Value<bool> retain,
  Value<bool> outgoing,
  required int timestamp,
  Value<String?> properties,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<int> id,
  Value<int> connectionId,
  Value<String> topic,
  Value<Uint8List> payload,
  Value<int> qos,
  Value<bool> retain,
  Value<bool> outgoing,
  Value<int> timestamp,
  Value<String?> properties,
});

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, MessageRow> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) =>
      db.connections.createAlias('messages__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<int>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qos => $composableBuilder(
    column: $table.qos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get retain => $composableBuilder(
    column: $table.retain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get outgoing => $composableBuilder(
    column: $table.outgoing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qos => $composableBuilder(
    column: $table.qos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get retain => $composableBuilder(
    column: $table.retain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get outgoing => $composableBuilder(
    column: $table.outgoing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<Uint8List> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get qos =>
      $composableBuilder(column: $table.qos, builder: (column) => column);

  GeneratedColumn<bool> get retain =>
      $composableBuilder(column: $table.retain, builder: (column) => column);

  GeneratedColumn<bool> get outgoing =>
      $composableBuilder(column: $table.outgoing, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => column,
  );

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          MessageRow,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (MessageRow, $$MessagesTableReferences),
          MessageRow,
          PrefetchHooks Function({bool connectionId})
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> connectionId = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<Uint8List> payload = const Value.absent(),
                Value<int> qos = const Value.absent(),
                Value<bool> retain = const Value.absent(),
                Value<bool> outgoing = const Value.absent(),
                Value<int> timestamp = const Value.absent(),
                Value<String?> properties = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                connectionId: connectionId,
                topic: topic,
                payload: payload,
                qos: qos,
                retain: retain,
                outgoing: outgoing,
                timestamp: timestamp,
                properties: properties,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int connectionId,
                required String topic,
                required Uint8List payload,
                Value<int> qos = const Value.absent(),
                Value<bool> retain = const Value.absent(),
                Value<bool> outgoing = const Value.absent(),
                required int timestamp,
                Value<String?> properties = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                connectionId: connectionId,
                topic: topic,
                payload: payload,
                qos: qos,
                retain: retain,
                outgoing: outgoing,
                timestamp: timestamp,
                properties: properties,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, MessageRow>(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$MessagesTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$MessagesTableReferences
                            ._connectionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      MessageRow,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (MessageRow, $$MessagesTableReferences),
      MessageRow,
      PrefetchHooks Function({bool connectionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ConnectionsTableTableManager get connections =>
      $$ConnectionsTableTableManager(_db, _db.connections);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
}
