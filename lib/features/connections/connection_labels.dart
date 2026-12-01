import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/mqtt/mqtt_gateway.dart';
import '../../l10n/app_localizations.dart';
import '../session/session_controller.dart';
import 'connection_validator.dart';

extension ConnectionLabels on AppLocalizations {
  String status(ConnectionStatus s) => switch (s) {
        ConnectionStatus.disconnected => statusDisconnected,
        ConnectionStatus.connecting => statusConnecting,
        ConnectionStatus.connected => statusConnected,
        ConnectionStatus.reconnecting => statusReconnecting,
        ConnectionStatus.error => statusError,
      };

  String connectionError(ConnectionErrorKind kind) => switch (kind) {
        ConnectionErrorKind.authFailed => errAuthFailed,
        ConnectionErrorKind.notAuthorized => errNotAuthorized,
        ConnectionErrorKind.identifierRejected => errIdentifierRejected,
        ConnectionErrorKind.protocolRejected => errProtocolRejected,
        ConnectionErrorKind.brokerUnavailable => errBrokerUnavailable,
        ConnectionErrorKind.hostNotFound => errHostNotFound,
        ConnectionErrorKind.connectionRefused => errConnectionRefused,
        ConnectionErrorKind.timeout => errTimeout,
        ConnectionErrorKind.tlsCertificate => errTlsCertificate,
        ConnectionErrorKind.tls => errTls,
        ConnectionErrorKind.invalidCertificateFile => errInvalidCertificateFile,
        ConnectionErrorKind.lostConnection => errLostConnection,
        ConnectionErrorKind.unknown => errUnknown,
      };

  /// The error, plus the broker's MQTT 5 reason code and string when sent,
  /// e.g. "Authentication failed… (0x86: Bad user name or password)".
  String connectionErrorText(MqttConnectException e) {
    final base = connectionError(e.kind);
    final code = e.reasonCode;
    if (code == null && e.reasonString == null) return base;
    final hex = code == null ? '' : '0x${code.toRadixString(16).padLeft(2, '0').toUpperCase()}';
    final reason = e.reasonString;
    final extra = [if (hex.isNotEmpty) hex, if (reason != null && reason.isNotEmpty) reason].join(': ');
    return '$base ($extra)';
  }

  String fieldError(ConnectionField field, FieldError error) => switch (error) {
        FieldError.required => errorRequired,
        FieldError.duplicate => errorDuplicateName,
        FieldError.invalidHost => errorInvalidHost,
        FieldError.invalidPath => errorPath,
        FieldError.invalidWillTopic => errWillTopic,
        FieldError.outOfRange => switch (field) {
            ConnectionField.port => errorRange(1, 65535),
            ConnectionField.keepAlive => errorRange(0, 65535),
            ConnectionField.connectTimeout => errorRange(1, 300),
            ConnectionField.reconnectInterval => errorRange(1, 3600),
            _ when mqtt5Ranges.containsKey(field) => errorRange(mqtt5Ranges[field]!.$1, mqtt5Ranges[field]!.$2),
            _ => errorRequired,
          },
      };
}

/// Status colour: green connected, amber in progress, red error, grey idle.
Color statusColor(ColorScheme scheme, ConnectionStatus s) => switch (s) {
      ConnectionStatus.connected => _palette(scheme).ok,
      ConnectionStatus.connecting || ConnectionStatus.reconnecting => _palette(scheme).warn,
      ConnectionStatus.error => scheme.error,
      ConnectionStatus.disconnected => scheme.onSurfaceVariant,
    };

AppColors _palette(ColorScheme scheme) =>
    scheme.brightness == Brightness.dark ? AppColors.dark : AppColors.light;
