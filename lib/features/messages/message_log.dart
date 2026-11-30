import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/mqtt/mqtt_gateway.dart';
import '../session/session_controller.dart';
import '../settings/app_settings.dart';
import '../settings/settings_controller.dart';
import '../subscriptions/subscription_config.dart';
import 'message_repository.dart';
import 'payload_codec.dart';
import 'topic_match.dart';

/// Records incoming messages of the live connection and publishes outgoing
/// ones. Writes are batched every [flushInterval] so a busy topic costs a
/// few database writes per second, not one per message.
///
/// Must be kept alive while the app runs (see `MqttClientApp`).
final messageLogProvider = NotifierProvider<MessageLog, void>(MessageLog.new);

/// Why a publish was refused before it was sent.
enum PublishError { notConnected, topic, payload, failed }

class PublishException implements Exception {
  const PublishException(this.error, [this.detail]);

  final PublishError error;
  final String? detail;

  @override
  String toString() => 'PublishException($error${detail == null ? '' : ': $detail'})';
}

class MessageLog extends Notifier<void> {
  static const flushInterval = Duration(milliseconds: 200);

  MqttGateway? _gateway;
  int? _connectionId;
  StreamSubscription<MqttInbound>? _inboundSub;
  final List<NewMessage> _buffer = [];
  Timer? _flushTimer;
  Future<void> _writing = Future.value();

  // Captured up front: dispose may not use ref.
  late MessageRepository _repo;
  int _limit = AppSettings.defaultHistoryLimit;

  @override
  void build() {
    _repo = ref.read(messageRepositoryProvider);
    _limit = ref.read(settingsControllerProvider).value?.historyLimit ?? _limit;
    ref.listen(settingsControllerProvider, (_, next) {
      _limit = next.value?.historyLimit ?? _limit;
    });
    ref.listen(sessionControllerProvider, (_, next) => _onSession(next));
    ref.onDispose(() {
      _inboundSub?.cancel();
      _flushTimer?.cancel();
      _flush();
    });
  }

  void _onSession(SessionState session) {
    final gateway = session.status == ConnectionStatus.connected
        ? ref.read(sessionControllerProvider.notifier).gateway
        : null;
    if (identical(gateway, _gateway)) return;
    _inboundSub?.cancel();
    _inboundSub = null;
    _gateway = gateway;
    _connectionId = gateway == null ? null : session.connectionId;
    _flush();
    if (gateway == null) return;
    final id = session.connectionId!;
    _inboundSub = gateway.messages.listen((m) => _add(NewMessage(
          connectionId: id,
          topic: m.topic,
          payload: m.payload,
          qos: m.qos,
          retain: m.retain,
          outgoing: false,
          time: DateTime.now(),
          properties: m.properties,
        )));
  }

  void _add(NewMessage m) {
    _buffer.add(m);
    _flushTimer ??= Timer(flushInterval, _flush);
  }

  /// Writes what is buffered. Returns when it (and earlier writes) landed.
  Future<void> _flush() {
    _flushTimer?.cancel();
    _flushTimer = null;
    if (_buffer.isNotEmpty) {
      final batch = List.of(_buffer);
      _buffer.clear();
      final limit = _limit;
      final repo = _repo;
      _writing = _writing.then((_) => repo.insertAll(batch, limit: limit)).catchError((_) {});
    }
    return _writing;
  }

  /// Waits for buffered messages to be written (used by tests and Clear).
  Future<void> flush() => _flush();

  /// Publishes on [connectionId], which must be the connected one, and adds
  /// the message to the history as outgoing. Throws [PublishException].
  Future<void> publish({
    required int connectionId,
    required String topic,
    required String payload,
    required PayloadFormat format,
    required int qos,
    required bool retain,
    MessageProperties? properties,
  }) async {
    final gateway = _gateway;
    if (gateway == null || _connectionId != connectionId) {
      throw const PublishException(PublishError.notConnected);
    }
    final topicError = validatePublishTopic(topic);
    if (topicError != null) throw PublishException(PublishError.topic, topicError.name);
    final Uint8List bytes;
    try {
      bytes = encodePayload(payload, format);
    } on PayloadEncodeException catch (e) {
      throw PublishException(PublishError.payload, e.message);
    }
    try {
      await gateway.publish(topic, bytes, qos: qos, retain: retain, properties: properties);
    } on MqttPublishException catch (e) {
      throw PublishException(PublishError.failed, e.detail);
    }
    _add(NewMessage(
      connectionId: connectionId,
      topic: topic,
      payload: bytes,
      qos: qos,
      retain: retain,
      outgoing: true,
      time: DateTime.now(),
      properties: properties,
    ));
  }

  /// Deletes the history shown by [query].
  Future<void> clear(MessageQuery query) async {
    await _flush();
    await _repo.clear(query);
  }
}
