import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/files/file_access.dart';
import '../subscriptions/subscription_repository.dart';
import 'connection_repository.dart';
import 'connection_transfer.dart';

/// Saves every connection (without secrets) with its subscriptions.
/// Returns where it was saved, or `null` if the user cancelled.
Future<String?> exportAllConnections(WidgetRef ref) async {
  final connections = await ref.read(connectionRepositoryProvider).getAll();
  final subs = ref.read(subscriptionRepositoryProvider);
  final bundles = [
    for (final c in connections) ConnectionBundle(c, await subs.getFor(c.id!)),
  ];
  final stamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
  return ref.read(fileAccessProvider).save(
        fileName: 'mqtt-connections-$stamp.json',
        bytes: utf8.encode(exportConnections(bundles)),
        mimeType: 'application/json',
      );
}

/// Asks for a file and adds its connections. Names already in use get
/// [copyName] (then a number). Returns how many were added, or `null` if the
/// user cancelled. Throws [ConnectionImportException] for a bad file.
Future<int?> importConnectionsFromFile(WidgetRef ref, {required String Function(String) copyName}) async {
  final bytes = await ref.read(fileAccessProvider).open();
  if (bytes == null) return null;
  final String source;
  try {
    source = utf8.decode(bytes);
  } on FormatException {
    throw const ConnectionImportException('The file is not UTF-8 text');
  }
  final bundles = importConnections(source);

  final repo = ref.read(connectionRepositoryProvider);
  final subs = ref.read(subscriptionRepositoryProvider);
  final taken = (await repo.getAll()).map((c) => c.name.toLowerCase()).toSet();
  for (final b in bundles) {
    var name = b.connection.name.trim();
    if (taken.contains(name.toLowerCase())) {
      final base = copyName(name);
      name = base;
      for (var n = 2; taken.contains(name.toLowerCase()); n++) {
        name = '$base $n';
      }
    }
    taken.add(name.toLowerCase());
    final id = await repo.create(b.connection.copyWith(name: name));
    final topics = <String>{};
    for (final s in b.subscriptions) {
      if (!topics.add(s.topic)) continue; // the database refuses duplicates
      await subs.create(s.copyWith(connectionId: id, id: () => null));
    }
  }
  return bundles.length;
}
