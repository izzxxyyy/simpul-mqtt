import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/mqtt/mqtt5_types.dart';
import '../../l10n/app_localizations.dart';
import 'message_repository.dart';

/// MQTT 5 properties of a message, each value selectable.
Future<void> showMessageDetails(BuildContext context, StoredMessage m) => showDialog<void>(
      context: context,
      builder: (context) => _MessageDetailsDialog(message: m),
    );

class _MessageDetailsDialog extends StatelessWidget {
  const _MessageDetailsDialog({required this.message});

  final StoredMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = message.properties ?? const MessageProperties();
    final rows = <(String, String)>[
      (l10n.fieldTopic, message.topic),
      if (p.contentType != null) (l10n.fieldContentType, p.contentType!),
      if (p.responseTopic != null) (l10n.fieldResponseTopic, p.responseTopic!),
      if (p.correlationData != null) (l10n.fieldCorrelationData, _bytes(p.correlationData!)),
      if (p.payloadFormatIndicator != null)
        (l10n.fieldPayloadFormatIndicator, p.payloadFormatIndicator! ? 'UTF-8' : 'binary'),
      if (p.messageExpiryInterval != null) (l10n.fieldMessageExpiry, '${p.messageExpiryInterval}'),
      if (p.topicAlias != null) (l10n.fieldTopicAlias, '${p.topicAlias}'),
      if (p.subscriptionIdentifiers.isNotEmpty) (l10n.propertySubscriptionIds, p.subscriptionIdentifiers.join(', ')),
      for (final u in p.userProperties) ('${l10n.userProperties}: ${u.name}', u.value),
    ];
    final theme = Theme.of(context);
    final mono = theme.textTheme.bodyMedium?.copyWith(fontFamily: AppTheme.mono);
    return AlertDialog(
      title: Text(l10n.messageDetails),
      content: SizedBox(
        width: 480,
        child: SelectionArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (label, value) in rows) ...[
                  Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  Text(value, style: mono),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close))],
    );
  }

  /// UTF-8 text when it is, else hex.
  static String _bytes(Uint8List b) {
    try {
      return utf8.decode(b);
    } on FormatException {
      return b.map((x) => x.toRadixString(16).padLeft(2, '0')).join(' ');
    }
  }
}
