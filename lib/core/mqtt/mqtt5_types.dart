import 'dart:convert';

import 'package:flutter/foundation.dart';

/// MQTT 5 types shared by the gateway, storage and UI. They don't depend on
/// any MQTT library. Everything here is ignored on MQTT 3.1.1 connections.

/// A name–value pair (MQTT 5 user property). Names may repeat.
@immutable
class UserProperty {
  const UserProperty(this.name, this.value);

  final String name;
  final String value;

  @override
  bool operator ==(Object other) => other is UserProperty && other.name == name && other.value == value;

  @override
  int get hashCode => Object.hash(name, value);

  @override
  String toString() => '$name=$value';
}

List<Object> _propsToJson(List<UserProperty> props) => [
      for (final p in props) [p.name, p.value],
    ];

List<UserProperty> _propsFromJson(Object? json) => [
      if (json is List)
        for (final e in json)
          if (e is List && e.length == 2) UserProperty('${e[0]}', '${e[1]}'),
    ];

int? _int(Object? v) => v is int ? v : null;
String? _str(Object? v) => v is String ? v : null;

/// PUBLISH properties, sent or received.
@immutable
class MessageProperties {
  const MessageProperties({
    this.payloadFormatIndicator,
    this.messageExpiryInterval,
    this.contentType,
    this.responseTopic,
    this.correlationData,
    this.userProperties = const [],
    this.subscriptionIdentifiers = const [],
    this.topicAlias,
  });

  /// true = the payload is UTF-8 text.
  final bool? payloadFormatIndicator;

  /// Seconds.
  final int? messageExpiryInterval;
  final String? contentType;
  final String? responseTopic;
  final Uint8List? correlationData;
  final List<UserProperty> userProperties;

  /// Received only: ids of the subscriptions that matched.
  final List<int> subscriptionIdentifiers;
  final int? topicAlias;

  bool get isEmpty =>
      payloadFormatIndicator == null &&
      messageExpiryInterval == null &&
      contentType == null &&
      responseTopic == null &&
      correlationData == null &&
      userProperties.isEmpty &&
      subscriptionIdentifiers.isEmpty &&
      topicAlias == null;

  Map<String, Object> toJson() => {
        'payloadFormatIndicator': ?payloadFormatIndicator,
        'messageExpiryInterval': ?messageExpiryInterval,
        'contentType': ?contentType,
        'responseTopic': ?responseTopic,
        if (correlationData != null) 'correlationData': base64Encode(correlationData!),
        if (userProperties.isNotEmpty) 'userProperties': _propsToJson(userProperties),
        if (subscriptionIdentifiers.isNotEmpty) 'subscriptionIdentifiers': subscriptionIdentifiers,
        'topicAlias': ?topicAlias,
      };

  factory MessageProperties.fromJson(Map<String, Object?> j) => MessageProperties(
        payloadFormatIndicator: j['payloadFormatIndicator'] is bool ? j['payloadFormatIndicator'] as bool : null,
        messageExpiryInterval: _int(j['messageExpiryInterval']),
        contentType: _str(j['contentType']),
        responseTopic: _str(j['responseTopic']),
        correlationData: j['correlationData'] is String ? base64Decode(j['correlationData'] as String) : null,
        userProperties: _propsFromJson(j['userProperties']),
        subscriptionIdentifiers: [
          if (j['subscriptionIdentifiers'] is List)
            for (final e in j['subscriptionIdentifiers'] as List)
              if (e is int) e,
        ],
        topicAlias: _int(j['topicAlias']),
      );

  /// `null` for empty properties, so nothing is stored.
  static String? encode(MessageProperties? p) => p == null || p.isEmpty ? null : jsonEncode(p.toJson());

  static MessageProperties? decode(String? s) =>
      s == null ? null : MessageProperties.fromJson(jsonDecode(s) as Map<String, Object?>);
}

/// SUBSCRIBE options beyond topic and QoS.
@immutable
class SubscribeOptions {
  const SubscribeOptions({
    this.subscriptionIdentifier,
    this.noLocal = false,
    this.retainAsPublished = false,
    this.retainHandling = 0,
    this.userProperties = const [],
  });

  /// 1 – 268435455.
  final int? subscriptionIdentifier;

  /// Don't receive what this client publishes.
  final bool noLocal;
  final bool retainAsPublished;

  /// 0 = send retained on subscribe, 1 = only for a new subscription, 2 = never.
  final int retainHandling;
  final List<UserProperty> userProperties;

  bool get isDefault =>
      subscriptionIdentifier == null &&
      !noLocal &&
      !retainAsPublished &&
      retainHandling == 0 &&
      userProperties.isEmpty;

  SubscribeOptions copyWith({
    int? Function()? subscriptionIdentifier,
    bool? noLocal,
    bool? retainAsPublished,
    int? retainHandling,
    List<UserProperty>? userProperties,
  }) =>
      SubscribeOptions(
        subscriptionIdentifier: subscriptionIdentifier == null ? this.subscriptionIdentifier : subscriptionIdentifier(),
        noLocal: noLocal ?? this.noLocal,
        retainAsPublished: retainAsPublished ?? this.retainAsPublished,
        retainHandling: retainHandling ?? this.retainHandling,
        userProperties: userProperties ?? this.userProperties,
      );

  Map<String, Object> toJson() => {
        'subscriptionIdentifier': ?subscriptionIdentifier,
        if (noLocal) 'noLocal': true,
        if (retainAsPublished) 'retainAsPublished': true,
        if (retainHandling != 0) 'retainHandling': retainHandling,
        if (userProperties.isNotEmpty) 'userProperties': _propsToJson(userProperties),
      };

  factory SubscribeOptions.fromJson(Map<String, Object?> j) => SubscribeOptions(
        subscriptionIdentifier: _int(j['subscriptionIdentifier']),
        noLocal: j['noLocal'] == true,
        retainAsPublished: j['retainAsPublished'] == true,
        retainHandling: _int(j['retainHandling']) ?? 0,
        userProperties: _propsFromJson(j['userProperties']),
      );

  static String? encode(SubscribeOptions o) => o.isDefault ? null : jsonEncode(o.toJson());

  static SubscribeOptions decode(String? s) =>
      s == null ? const SubscribeOptions() : SubscribeOptions.fromJson(jsonDecode(s) as Map<String, Object?>);

  @override
  bool operator ==(Object other) =>
      other is SubscribeOptions &&
      other.subscriptionIdentifier == subscriptionIdentifier &&
      other.noLocal == noLocal &&
      other.retainAsPublished == retainAsPublished &&
      other.retainHandling == retainHandling &&
      listEquals(other.userProperties, userProperties);

  @override
  int get hashCode =>
      Object.hash(subscriptionIdentifier, noLocal, retainAsPublished, retainHandling, Object.hashAll(userProperties));
}

/// CONNECT and Last Will properties of an MQTT 5 connection. Clean Start is
/// the connection's `cleanSession` flag.
@immutable
class Mqtt5ConnectOptions {
  const Mqtt5ConnectOptions({
    this.sessionExpiryInterval = 0,
    this.receiveMaximum,
    this.maximumPacketSize,
    this.topicAliasMaximum,
    this.requestResponseInformation = false,
    this.requestProblemInformation = true,
    this.userProperties = const [],
    this.willPayloadFormatIndicator = false,
    this.willDelayInterval,
    this.willMessageExpiry,
    this.willContentType,
    this.willResponseTopic,
    this.willCorrelationData,
    this.willUserProperties = const [],
  });

  /// Seconds the broker keeps the session after a disconnect. 0 = end with
  /// the connection; `null` = never expires (0xFFFFFFFF).
  final int? sessionExpiryInterval;
  final int? receiveMaximum;
  final int? maximumPacketSize;
  final int? topicAliasMaximum;
  final bool requestResponseInformation;
  final bool requestProblemInformation;
  final List<UserProperty> userProperties;

  final bool willPayloadFormatIndicator;

  /// Seconds.
  final int? willDelayInterval;

  /// Seconds.
  final int? willMessageExpiry;
  final String? willContentType;
  final String? willResponseTopic;

  /// UTF-8 text, sent as binary.
  final String? willCorrelationData;
  final List<UserProperty> willUserProperties;

  /// 0xFFFFFFFF, "never expires".
  static const neverExpires = 0xFFFFFFFF;

  Mqtt5ConnectOptions copyWith({
    int? Function()? sessionExpiryInterval,
    int? Function()? receiveMaximum,
    int? Function()? maximumPacketSize,
    int? Function()? topicAliasMaximum,
    bool? requestResponseInformation,
    bool? requestProblemInformation,
    List<UserProperty>? userProperties,
    bool? willPayloadFormatIndicator,
    int? Function()? willDelayInterval,
    int? Function()? willMessageExpiry,
    String? Function()? willContentType,
    String? Function()? willResponseTopic,
    String? Function()? willCorrelationData,
    List<UserProperty>? willUserProperties,
  }) =>
      Mqtt5ConnectOptions(
        sessionExpiryInterval: sessionExpiryInterval == null ? this.sessionExpiryInterval : sessionExpiryInterval(),
        receiveMaximum: receiveMaximum == null ? this.receiveMaximum : receiveMaximum(),
        maximumPacketSize: maximumPacketSize == null ? this.maximumPacketSize : maximumPacketSize(),
        topicAliasMaximum: topicAliasMaximum == null ? this.topicAliasMaximum : topicAliasMaximum(),
        requestResponseInformation: requestResponseInformation ?? this.requestResponseInformation,
        requestProblemInformation: requestProblemInformation ?? this.requestProblemInformation,
        userProperties: userProperties ?? this.userProperties,
        willPayloadFormatIndicator: willPayloadFormatIndicator ?? this.willPayloadFormatIndicator,
        willDelayInterval: willDelayInterval == null ? this.willDelayInterval : willDelayInterval(),
        willMessageExpiry: willMessageExpiry == null ? this.willMessageExpiry : willMessageExpiry(),
        willContentType: willContentType == null ? this.willContentType : willContentType(),
        willResponseTopic: willResponseTopic == null ? this.willResponseTopic : willResponseTopic(),
        willCorrelationData: willCorrelationData == null ? this.willCorrelationData : willCorrelationData(),
        willUserProperties: willUserProperties ?? this.willUserProperties,
      );

  Map<String, Object?> toJson() => {
        // null is meaningful here (never expires), so it is kept.
        'sessionExpiryInterval': sessionExpiryInterval,
        if (receiveMaximum != null) 'receiveMaximum': receiveMaximum,
        if (maximumPacketSize != null) 'maximumPacketSize': maximumPacketSize,
        if (topicAliasMaximum != null) 'topicAliasMaximum': topicAliasMaximum,
        if (requestResponseInformation) 'requestResponseInformation': true,
        if (!requestProblemInformation) 'requestProblemInformation': false,
        if (userProperties.isNotEmpty) 'userProperties': _propsToJson(userProperties),
        if (willPayloadFormatIndicator) 'willPayloadFormatIndicator': true,
        if (willDelayInterval != null) 'willDelayInterval': willDelayInterval,
        if (willMessageExpiry != null) 'willMessageExpiry': willMessageExpiry,
        if (willContentType != null) 'willContentType': willContentType,
        if (willResponseTopic != null) 'willResponseTopic': willResponseTopic,
        if (willCorrelationData != null) 'willCorrelationData': willCorrelationData,
        if (willUserProperties.isNotEmpty) 'willUserProperties': _propsToJson(willUserProperties),
      };

  factory Mqtt5ConnectOptions.fromJson(Map<String, Object?> j) => Mqtt5ConnectOptions(
        sessionExpiryInterval: j.containsKey('sessionExpiryInterval') ? _int(j['sessionExpiryInterval']) : 0,
        receiveMaximum: _int(j['receiveMaximum']),
        maximumPacketSize: _int(j['maximumPacketSize']),
        topicAliasMaximum: _int(j['topicAliasMaximum']),
        requestResponseInformation: j['requestResponseInformation'] == true,
        requestProblemInformation: j['requestProblemInformation'] != false,
        userProperties: _propsFromJson(j['userProperties']),
        willPayloadFormatIndicator: j['willPayloadFormatIndicator'] == true,
        willDelayInterval: _int(j['willDelayInterval']),
        willMessageExpiry: _int(j['willMessageExpiry']),
        willContentType: _str(j['willContentType']),
        willResponseTopic: _str(j['willResponseTopic']),
        willCorrelationData: _str(j['willCorrelationData']),
        willUserProperties: _propsFromJson(j['willUserProperties']),
      );

  static String encode(Mqtt5ConnectOptions o) => jsonEncode(o.toJson());

  static Mqtt5ConnectOptions decode(String? s) =>
      s == null ? const Mqtt5ConnectOptions() : Mqtt5ConnectOptions.fromJson(jsonDecode(s) as Map<String, Object?>);

  @override
  bool operator ==(Object other) => other is Mqtt5ConnectOptions && jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

/// What the broker said in CONNACK (MQTT 5 only; empty for 3.1.1).
@immutable
class ConnackInfo {
  const ConnackInfo({
    this.responseInformation,
    this.assignedClientIdentifier,
    this.serverKeepAlive,
    this.reasonString,
    this.userProperties = const [],
  });

  final String? responseInformation;
  final String? assignedClientIdentifier;

  /// Seconds, when the broker overrides the keep alive.
  final int? serverKeepAlive;
  final String? reasonString;
  final List<UserProperty> userProperties;
}
