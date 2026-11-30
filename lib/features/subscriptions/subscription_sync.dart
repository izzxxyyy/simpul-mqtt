import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/mqtt/mqtt_gateway.dart';
import '../session/session_controller.dart';
import 'subscription_config.dart';
import 'subscription_repository.dart';

/// Broker-side state of an enabled subscription on the live connection.
enum SubscriptionStatus { pending, subscribed, failed }

/// Status per subscription id of the live connection. Empty while offline;
/// disabled subscriptions have no entry.
final subscriptionSyncProvider =
    NotifierProvider<SubscriptionSync, Map<int, SubscriptionStatus>>(SubscriptionSync.new);

/// Keeps the broker in step with the saved subscriptions of the connected
/// connection: subscribes all enabled ones on connect (and again after every
/// reconnect, which brings a new gateway), and follows adds, edits, toggles
/// and deletes while online.
///
/// Must be kept alive while the app runs (see `MqttClientApp`).
class SubscriptionSync extends Notifier<Map<int, SubscriptionStatus>> {
  MqttGateway? _gateway;
  StreamSubscription<List<SubscriptionConfig>>? _listSub;

  /// What was sent to the current gateway, by subscription id.
  final Map<int, SubscriptionConfig> _applied = {};

  /// Syncs run one after another so a fast series of edits can't interleave.
  Future<void> _queue = Future.value();

  @override
  Map<int, SubscriptionStatus> build() {
    ref.listen(sessionControllerProvider, (_, next) => _onSession(next));
    ref.onDispose(_stop);
    return const {};
  }

  void _onSession(SessionState session) {
    final gateway = session.status == ConnectionStatus.connected
        ? ref.read(sessionControllerProvider.notifier).gateway
        : null;
    if (identical(gateway, _gateway)) return;
    _stop();
    state = const {};
    if (gateway == null) return;

    _gateway = gateway;
    _listSub = ref
        .read(subscriptionRepositoryProvider)
        .watchFor(session.connectionId!)
        .listen((list) => _queue = _queue.then((_) => _sync(gateway, list)));
  }

  void _stop() {
    _listSub?.cancel();
    _listSub = null;
    _gateway = null;
    _applied.clear();
  }

  Future<void> _sync(MqttGateway gateway, List<SubscriptionConfig> list) async {
    if (!identical(gateway, _gateway)) return;
    final wanted = {
      for (final s in list)
        if (s.enabled) s.id!: s,
    };

    // Drop what was deleted, switched off, or changed topic/QoS/options.
    for (final entry in _applied.entries.toList()) {
      final w = wanted[entry.key];
      if (w != null && w.topic == entry.value.topic && w.qos == entry.value.qos && w.options == entry.value.options) {
        continue;
      }
      _applied.remove(entry.key);
      _set(entry.key, null);
      try {
        await gateway.unsubscribe(entry.value.topic);
      } catch (_) {
        // Best effort: the broker drops it with the session anyway.
      }
      if (!identical(gateway, _gateway)) return;
    }

    // Subscribe what is new, all at once.
    final added = [for (final s in wanted.values) if (!_applied.containsKey(s.id)) s];
    for (final s in added) {
      _applied[s.id!] = s;
      _set(s.id!, SubscriptionStatus.pending);
    }
    await Future.wait(added.map((s) async {
      SubscriptionStatus result;
      try {
        await gateway.subscribe(s.topic, s.qos, options: s.options);
        result = SubscriptionStatus.subscribed;
      } catch (_) {
        result = SubscriptionStatus.failed;
      }
      // Ignore results for a gateway that is gone or a config that changed.
      if (identical(gateway, _gateway) && identical(_applied[s.id], s)) _set(s.id!, result);
    }));
  }

  void _set(int id, SubscriptionStatus? status) {
    final next = Map.of(state);
    if (status == null) {
      next.remove(id);
    } else {
      next[id] = status;
    }
    state = Map.unmodifiable(next);
  }
}
