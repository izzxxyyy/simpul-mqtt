import 'package:flutter/foundation.dart';

import '../../core/mqtt/mqtt5_types.dart';

/// How a subscription's payloads are shown (used by the message list, M4).
enum PayloadFormat { auto, text, json, hex, base64 }

/// Colours offered for new subscriptions, as ARGB.
const subscriptionPalette = <int>[
  0xFF3B82F6, // blue
  0xFF10B981, // emerald
  0xFFF59E0B, // amber
  0xFFF43F5E, // rose
  0xFF8B5CF6, // violet
  0xFF06B6D4, // cyan
  0xFFF97316, // orange
  0xFF84CC16, // lime
  0xFFEC4899, // pink
  0xFF64748B, // slate
];

/// First palette colour not used yet; cycles once all are taken.
int nextSubscriptionColor(Iterable<int> used) {
  final taken = used.toSet();
  for (final c in subscriptionPalette) {
    if (!taken.contains(c)) return c;
  }
  return subscriptionPalette[taken.length % subscriptionPalette.length];
}

/// A topic filter saved under a connection.
@immutable
class SubscriptionConfig {
  const SubscriptionConfig({
    this.id,
    required this.connectionId,
    required this.topic,
    this.qos = 0,
    required this.color,
    this.alias,
    this.enabled = true,
    this.payloadFormat = PayloadFormat.auto,
    this.options = const SubscribeOptions(),
  });

  final int? id;
  final int connectionId;
  final String topic;

  /// 0, 1 or 2.
  final int qos;

  /// ARGB colour.
  final int color;
  final String? alias;

  /// Off = unsubscribed but kept.
  final bool enabled;
  final PayloadFormat payloadFormat;

  /// MQTT 5 subscribe options; ignored on 3.1.1 connections.
  final SubscribeOptions options;

  /// What the list shows: the alias when set, else the topic.
  String get label => (alias == null || alias!.trim().isEmpty) ? topic : alias!;

  bool get hasAlias => alias != null && alias!.trim().isNotEmpty;

  SubscriptionConfig copyWith({
    int? Function()? id,
    int? connectionId,
    String? topic,
    int? qos,
    int? color,
    String? Function()? alias,
    bool? enabled,
    PayloadFormat? payloadFormat,
    SubscribeOptions? options,
  }) =>
      SubscriptionConfig(
        id: id == null ? this.id : id(),
        connectionId: connectionId ?? this.connectionId,
        topic: topic ?? this.topic,
        qos: qos ?? this.qos,
        color: color ?? this.color,
        alias: alias == null ? this.alias : alias(),
        enabled: enabled ?? this.enabled,
        payloadFormat: payloadFormat ?? this.payloadFormat,
        options: options ?? this.options,
      );

  @override
  bool operator ==(Object other) =>
      other is SubscriptionConfig &&
      other.id == id &&
      other.connectionId == connectionId &&
      other.topic == topic &&
      other.qos == qos &&
      other.color == color &&
      other.alias == alias &&
      other.enabled == enabled &&
      other.payloadFormat == payloadFormat &&
      other.options == options;

  @override
  int get hashCode =>
      Object.hash(id, connectionId, topic, qos, color, alias, enabled, payloadFormat, options);

  @override
  String toString() => 'SubscriptionConfig($id, $topic, qos $qos, enabled $enabled)';
}
