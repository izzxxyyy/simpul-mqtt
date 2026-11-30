import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../connections/connection_repository.dart';
import '../session/session_widgets.dart';
import 'messages_panel.dart';

/// Phone page with a connection's messages and the publish bar.
class MessagesPage extends ConsumerWidget {
  const MessagesPage({super.key, required this.connectionId});

  final int connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection =
        ref.watch(connectionsProvider).value?.where((c) => c.id == connectionId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(connection?.name ?? '', overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: StatusChip(connectionId: connectionId),
          ),
        ],
      ),
      body: SafeArea(top: false, child: MessagesPanel(connectionId: connectionId)),
    );
  }
}
