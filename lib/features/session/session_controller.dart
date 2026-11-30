import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/mqtt/mqtt5_client_gateway.dart';
import '../../core/mqtt/mqtt_client_gateway.dart';
import '../../core/mqtt/mqtt_gateway.dart';
import '../connections/connection_config.dart';
import '../connections/connection_repository.dart';

enum ConnectionStatus { disconnected, connecting, connected, reconnecting, error }

/// The single active connection (PRD: one at a time in v1.0).
@immutable
class SessionState {
  const SessionState({
    this.connectionId,
    this.status = ConnectionStatus.disconnected,
    this.error,
    this.attempt = 0,
    this.nextRetry,
    this.connack,
  });

  /// The connection this state is about; `null` when nothing was opened.
  final int? connectionId;
  final ConnectionStatus status;

  /// Set when [status] is [ConnectionStatus.error], and kept while
  /// reconnecting so the UI can say why.
  final MqttConnectException? error;

  /// Reconnect attempts made since the connection dropped.
  final int attempt;

  /// Delay before the next reconnect attempt, while reconnecting.
  final Duration? nextRetry;

  /// What the broker said in CONNACK, while connected (MQTT 5 only).
  final ConnackInfo? connack;

  bool isActive(int id) =>
      connectionId == id && status != ConnectionStatus.disconnected && status != ConnectionStatus.error;

  @override
  bool operator ==(Object other) =>
      other is SessionState &&
      other.connectionId == connectionId &&
      other.status == status &&
      other.error?.kind == error?.kind &&
      other.attempt == attempt &&
      other.nextRetry == nextRetry &&
      identical(other.connack, connack);

  @override
  int get hashCode => Object.hash(connectionId, status, error?.kind, attempt, nextRetry, connack);
}

/// Back-off for reconnect attempts: interval, 2×, 4×… capped at 60 s.
Duration reconnectDelay(int intervalSeconds, int attempt) {
  final seconds = intervalSeconds * pow(2, attempt);
  return Duration(seconds: min(seconds, 60).toInt());
}

final mqttGatewayFactoryProvider = Provider<MqttGatewayFactory>(
  (ref) => (version) => switch (version) {
        MqttVersion.v311 => MqttClientGateway(),
        MqttVersion.v5 => Mqtt5ClientGateway(),
      },
);

/// How long to wait before reconnect attempt [attempt]. Overridden in tests.
final reconnectDelayProvider =
    Provider<Duration Function(int intervalSeconds, int attempt)>((ref) => reconnectDelay);

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

class SessionController extends Notifier<SessionState> {
  MqttGateway? _gateway;
  StreamSubscription<void>? _lostSub;
  Timer? _retryTimer;

  /// Bumped on every connect/disconnect so late results of an older attempt
  /// are ignored.
  int _generation = 0;

  /// The live gateway while [SessionState.status] is connected.
  MqttGateway? get gateway => _gateway;

  @override
  SessionState build() {
    ref.onDispose(_teardown);
    return const SessionState();
  }

  /// Connects to [id], closing any other active connection first.
  Future<void> connect(int id) async {
    await _closeCurrent();
    final gen = ++_generation;
    state = SessionState(connectionId: id, status: ConnectionStatus.connecting);
    await _attempt(id, gen, reconnecting: false);
  }

  Future<void> disconnect() async {
    _generation++;
    await _closeCurrent();
    state = SessionState(connectionId: state.connectionId);
  }

  /// Called when a saved connection is deleted.
  Future<void> forget(int id) async {
    if (state.connectionId == id) {
      _generation++;
      await _closeCurrent();
      state = const SessionState();
    }
  }

  Future<void> _attempt(int id, int gen, {required bool reconnecting}) async {
    final config = await ref.read(connectionRepositoryProvider).get(id);
    if (gen != _generation) return;
    if (config == null) {
      state = const SessionState();
      return;
    }

    final gateway = ref.read(mqttGatewayFactoryProvider)(config.mqttVersion);
    try {
      await gateway.connect(config);
    } on MqttConnectException catch (e) {
      if (gen != _generation) return;
      if (reconnecting) {
        _scheduleRetry(config, gen, e);
      } else {
        state = SessionState(connectionId: id, status: ConnectionStatus.error, error: e);
      }
      return;
    } catch (e) {
      if (gen != _generation) return;
      final err = MqttConnectException(ConnectionErrorKind.unknown, e.toString());
      if (reconnecting) {
        _scheduleRetry(config, gen, err);
      } else {
        state = SessionState(connectionId: id, status: ConnectionStatus.error, error: err);
      }
      return;
    }

    if (gen != _generation) {
      // A newer connect/disconnect happened while we were connecting.
      await gateway.disconnect();
      return;
    }
    _gateway = gateway;
    _lostSub = gateway.connectionLost.listen((reason) => _onLost(config, gen, reason));
    state = SessionState(connectionId: id, status: ConnectionStatus.connected, connack: gateway.connack);
  }

  void _onLost(ConnectionConfig config, int gen, MqttConnectException lost) {
    if (gen != _generation) return;
    _lostSub?.cancel();
    _lostSub = null;
    _gateway = null;
    if (config.autoReconnect) {
      _scheduleRetry(config, gen, lost, firstAttempt: true);
    } else {
      state = SessionState(connectionId: config.id, status: ConnectionStatus.error, error: lost);
    }
  }

  void _scheduleRetry(ConnectionConfig config, int gen, MqttConnectException error,
      {bool firstAttempt = false}) {
    final attempt = firstAttempt ? 0 : state.attempt + 1;
    final delay = ref.read(reconnectDelayProvider)(config.reconnectInterval, attempt);
    state = SessionState(
      connectionId: config.id,
      status: ConnectionStatus.reconnecting,
      error: error,
      attempt: attempt,
      nextRetry: delay,
    );
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () {
      if (gen != _generation) return;
      _attempt(config.id!, gen, reconnecting: true);
    });
  }

  Future<void> _closeCurrent() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    await _lostSub?.cancel();
    _lostSub = null;
    final g = _gateway;
    _gateway = null;
    await g?.disconnect();
  }

  void _teardown() {
    _generation++;
    _retryTimer?.cancel();
    _lostSub?.cancel();
    _gateway?.disconnect();
  }
}
