import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/core/db/app_database.dart';
import 'package:mqtt_client_app/features/connections/connection_repository.dart';
import 'package:mqtt_client_app/features/session/session_controller.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_repository.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_sync.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeGatewayHub hub;
  late ProviderContainer container;
  late int conn;

  SessionController session() => container.read(sessionControllerProvider.notifier);
  Map<int, SubscriptionStatus> statuses() => container.read(subscriptionSyncProvider);
  SubscriptionRepository subs() => container.read(subscriptionRepositoryProvider);

  /// Polls until [check] holds (or fails after 2 s).
  Future<void> until(bool Function() check, [String what = 'condition']) async {
    final deadline = DateTime.now().add(const Duration(seconds: 2));
    while (!check()) {
      if (DateTime.now().isAfter(deadline)) fail('Timed out waiting for $what');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  setUp(() async {
    db = memoryDb();
    hub = FakeGatewayHub();
    container = ProviderContainer(overrides: testOverrides(db: db, hub: hub));
    container.listen(subscriptionSyncProvider, (_, _) {}); // keep alive, as the app does
    conn = await container.read(connectionRepositoryProvider).create(sampleConnection());
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('connecting subscribes every enabled subscription with its QoS', () async {
    final a = await subs().create(sampleSubscription(conn, topic: 'a/#', qos: 1));
    await subs().create(sampleSubscription(conn, topic: 'off', enabled: false));
    await session().connect(conn);
    await until(() => statuses()[a] == SubscriptionStatus.subscribed, 'subscribed');
    expect(hub.last.subscribeCalls, [('a/#', 1)]);
    expect(statuses().keys, [a]);
  });

  test('statuses go pending, then subscribed', () async {
    final a = await subs().create(sampleSubscription(conn, topic: 'slow'));
    hub.subscribeGate = Completer<void>();
    await session().connect(conn);
    await until(() => statuses()[a] == SubscriptionStatus.pending, 'pending');
    hub.subscribeGate!.complete();
    await until(() => statuses()[a] == SubscriptionStatus.subscribed, 'subscribed');
  });

  test('a subscription the broker refuses is marked failed', () async {
    final ok = await subs().create(sampleSubscription(conn, topic: 'ok'));
    final bad = await subs().create(sampleSubscription(conn, topic: 'forbidden/#'));
    hub.rejectTopics.add('forbidden/#');
    await session().connect(conn);
    await until(() => statuses()[bad] == SubscriptionStatus.failed, 'failed');
    expect(statuses()[ok], SubscriptionStatus.subscribed);
  });

  test('changes while online go to the broker', () async {
    final a = await subs().create(sampleSubscription(conn, topic: 'a'));
    await session().connect(conn);
    await until(() => statuses()[a] == SubscriptionStatus.subscribed);
    final gw = hub.last;

    // Add.
    final b = await subs().create(sampleSubscription(conn, topic: 'b', qos: 2));
    await until(() => statuses()[b] == SubscriptionStatus.subscribed, 'b subscribed');
    expect(gw.subscribeCalls.last, ('b', 2));

    // Switch off: unsubscribed, status gone.
    await subs().setEnabled(a, false);
    await until(() => !statuses().containsKey(a), 'a removed');
    expect(gw.unsubscribeCalls, ['a']);

    // Switch on again: subscribed again.
    await subs().setEnabled(a, true);
    await until(() => statuses()[a] == SubscriptionStatus.subscribed, 'a back');

    // Change the topic: old one out, new one in.
    final current = (await subs().getFor(conn)).firstWhere((s) => s.id == b);
    await subs().update(current.copyWith(topic: 'b2'));
    await until(() => gw.subscribed.contains('b2') && !gw.subscribed.contains('b'), 'b renamed');

    // A cosmetic edit sends nothing.
    final calls = gw.subscribeCalls.length;
    await subs().update((await subs().getFor(conn)).firstWhere((s) => s.id == b).copyWith(alias: () => 'Nice'));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(gw.subscribeCalls, hasLength(calls));

    // Delete.
    await subs().delete(b);
    await until(() => !gw.subscribed.contains('b2'), 'b deleted');
    expect(statuses().containsKey(b), isFalse);
  });

  test('subscriptions are sent again after a reconnect', () async {
    final a = await subs().create(sampleSubscription(conn, topic: 'a'));
    await session().connect(conn);
    await until(() => statuses()[a] == SubscriptionStatus.subscribed);
    final first = hub.last;

    first.dropConnection();
    await until(() => hub.created.length == 2 && hub.last.subscribed.contains('a'), 'resubscribed');
    expect(statuses()[a], SubscriptionStatus.subscribed);
    expect(hub.last.subscribeCalls, [('a', 0)]);
  });

  test('going offline clears statuses; edits offline wait for the next connect', () async {
    final a = await subs().create(sampleSubscription(conn, topic: 'a'));
    await session().connect(conn);
    await until(() => statuses()[a] == SubscriptionStatus.subscribed);
    await session().disconnect();
    await until(() => statuses().isEmpty, 'cleared');

    final b = await subs().create(sampleSubscription(conn, topic: 'b'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(hub.last.subscribeCalls, [('a', 0)]); // nothing sent while offline

    await session().connect(conn);
    await until(() => statuses()[b] == SubscriptionStatus.subscribed, 'b on connect');
    expect(hub.last.subscribeCalls.map((c) => c.$1).toSet(), {'a', 'b'});
  });
}
