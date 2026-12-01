import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../messages/messages_panel.dart';
import '../session/session_controller.dart';
import '../session/session_widgets.dart';
import '../subscriptions/subscriptions_panel.dart';
import 'connection_config.dart';
import 'connection_labels.dart';
import 'connection_repository.dart';

/// Phone view of one connection, as in the mockup: name and status with
/// Connect/Disconnect, a row of subscription chips that filter the
/// messages, and the compact publish bar.
class ConnectionDetailPage extends ConsumerWidget {
  const ConnectionDetailPage({super.key, required this.connectionId});

  final int connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final connection = ref.watch(connectionsProvider).value?.where((x) => x.id == connectionId).firstOrNull;
    final session = ref.watch(sessionControllerProvider);
    final active = session.isActive(connectionId);

    if (connection == null) {
      return Scaffold(appBar: AppBar());
    }

    final status = statusFor(session, connectionId);
    final color = statusColor(Theme.of(context).colorScheme, status);
    var statusText = l10n.status(status);
    if (status == ConnectionStatus.reconnecting && session.nextRetry != null) {
      statusText = l10n.reconnectingIn(session.nextRetry!.inSeconds);
    }
    final version = connection.mqttVersion == MqttVersion.v5 ? 'v5.0' : 'v3.1.1';

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              connection.name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '$statusText · $version',
                    key: const Key('detailStatus'),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('editConnection'),
            tooltip: active ? l10n.disconnectToEdit : l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            // Settings only apply on the next connect, so editing waits.
            onPressed: active ? null : () => context.push(Routes.editConnection(connectionId)),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ConnectButton(connection: connection),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConnectionErrorBanner(connectionId: connectionId),
          Align(alignment: Alignment.centerLeft, child: ResponseInfoChip(connectionId: connectionId)),
          SubscriptionChips(connectionId: connectionId),
          Expanded(child: MessagesPanel(connectionId: connectionId, compact: true)),
        ],
      ),
    );
  }
}
