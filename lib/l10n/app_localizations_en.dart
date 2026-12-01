// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MQTT Client';

  @override
  String get connections => 'Connections';

  @override
  String get subscriptions => 'Subscriptions';

  @override
  String get messages => 'Messages';

  @override
  String get newConnection => 'New connection';

  @override
  String get noConnections => 'No connections yet. Add one to get started.';

  @override
  String get noConnectionSelected =>
      'Select a connection to see its subscriptions.';

  @override
  String get noMessages => 'Messages will appear here once you connect.';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get languageHint => 'Follows the system by default';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get historyLimit => 'Message history limit';

  @override
  String get historyLimitHint => 'Per connection, 1,000–100,000';

  @override
  String get historyLimitInvalid => 'Enter a number between 1,000 and 100,000';

  @override
  String get timeFormat => 'Time format';

  @override
  String get timeFormatTime => 'Time only';

  @override
  String get timeFormatDateTime => 'Date and time';

  @override
  String get autoConnect => 'Auto-connect on launch';

  @override
  String get autoConnectHint => 'Reconnects the last used connection';

  @override
  String get statusDisconnected => 'Disconnected';

  @override
  String get statusConnecting => 'Connecting…';

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusReconnecting => 'Reconnecting…';

  @override
  String get statusError => 'Error';

  @override
  String reconnectingIn(int seconds) {
    return 'Reconnecting in $seconds s';
  }

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get save => 'Save';

  @override
  String get moreActions => 'More actions';

  @override
  String copyName(String name) {
    return '$name (copy)';
  }

  @override
  String get deleteConnectionTitle => 'Delete connection?';

  @override
  String deleteConnectionBody(String name) {
    return '“$name” will be deleted, together with its subscriptions and message history.';
  }

  @override
  String get switchConnectionTitle => 'Switch connection?';

  @override
  String switchConnectionBody(String current, String next) {
    return 'Only one connection can be active. Disconnect from “$current” and connect to “$next”?';
  }

  @override
  String get switchAction => 'Switch';

  @override
  String get reconnectToApply => 'Saved. Reconnect to apply the changes.';

  @override
  String get editConnection => 'Edit connection';

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionMqtt => 'MQTT';

  @override
  String get sectionTls => 'TLS / SSL';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldProtocol => 'Protocol';

  @override
  String get fieldHost => 'Host';

  @override
  String get fieldPort => 'Port';

  @override
  String get fieldPath => 'Path';

  @override
  String get fieldClientId => 'Client ID';

  @override
  String get generate => 'Generate';

  @override
  String get fieldUsername => 'Username';

  @override
  String get fieldPassword => 'Password';

  @override
  String get optional => 'Optional';

  @override
  String get passwordHint => 'Stored in secure storage';

  @override
  String get fieldVersion => 'MQTT version';

  @override
  String get version5Later => 'MQTT 5.0 support arrives in a later update.';

  @override
  String get fieldCleanSession => 'Clean session';

  @override
  String get fieldKeepAlive => 'Keep alive (s)';

  @override
  String get fieldConnectTimeout => 'Connect timeout (s)';

  @override
  String get fieldAutoReconnect => 'Auto reconnect';

  @override
  String get fieldReconnectInterval => 'Reconnect every (s)';

  @override
  String get tlsCaCert => 'CA certificate';

  @override
  String get tlsClientCert => 'Client certificate';

  @override
  String get tlsClientKey => 'Client key';

  @override
  String get chooseFile => 'Choose file…';

  @override
  String get removeFile => 'Remove';

  @override
  String get fileSet => 'Set';

  @override
  String get fileNotSet => 'Not set';

  @override
  String get fileUnreadable => 'That file isn’t a readable PEM text file.';

  @override
  String get tlsAllowInvalid => 'Allow invalid or self-signed certificates';

  @override
  String get tlsAllowInvalidWarning =>
      'The connection is no longer protected against impersonation. Use only with brokers you trust.';

  @override
  String get tlsOnlySecure => 'TLS settings apply only to mqtts:// and wss://.';

  @override
  String get clientIdLongWarning =>
      'Longer than 23 characters; some brokers reject this.';

  @override
  String get errorRequired => 'Required';

  @override
  String get errorDuplicateName => 'Another connection already uses this name';

  @override
  String get errorInvalidHost =>
      'Enter a hostname or IP, without scheme or port';

  @override
  String errorRange(int min, int max) {
    return 'Must be between $min and $max';
  }

  @override
  String get errorPath => 'Must start with /';

  @override
  String get errAuthFailed =>
      'Authentication failed: wrong username or password.';

  @override
  String get errNotAuthorized => 'Not authorized by the broker.';

  @override
  String get errIdentifierRejected => 'The broker rejected the client ID.';

  @override
  String get errProtocolRejected => 'The broker does not accept MQTT 3.1.1.';

  @override
  String get errBrokerUnavailable => 'The broker is unavailable.';

  @override
  String get errHostNotFound => 'Host not found.';

  @override
  String get errConnectionRefused =>
      'Connection refused. Check the host and port.';

  @override
  String get errTimeout => 'Connection timed out.';

  @override
  String get errTlsCertificate => 'The broker’s certificate is not valid.';

  @override
  String get errTls => 'TLS handshake failed.';

  @override
  String get errInvalidCertificateFile =>
      'A certificate or key file could not be used.';

  @override
  String get errLostConnection => 'Connection lost.';

  @override
  String get errUnknown => 'Could not connect.';

  @override
  String get newSubscription => 'New subscription';

  @override
  String get editSubscription => 'Edit subscription';

  @override
  String get fieldTopic => 'Topic';

  @override
  String get topicHint => 'e.g. sensors/+/temperature';

  @override
  String get fieldQos => 'QoS';

  @override
  String qosLabel(int qos) {
    return 'QoS $qos';
  }

  @override
  String get fieldAlias => 'Alias';

  @override
  String get aliasHint => 'Shown instead of the topic';

  @override
  String get fieldColor => 'Color';

  @override
  String get fieldPayloadFormat => 'Payload format';

  @override
  String get payloadAuto => 'Auto';

  @override
  String get payloadText => 'Text';

  @override
  String get payloadJson => 'JSON';

  @override
  String get payloadHex => 'Hex';

  @override
  String get payloadBase64 => 'Base64';

  @override
  String get allMessages => 'All messages';

  @override
  String get noSubscriptions =>
      'No subscriptions yet. Add a topic to start receiving messages.';

  @override
  String get subscriptionActive => 'Active';

  @override
  String get subscriptionPending => 'Subscribing…';

  @override
  String get subscriptionRejected => 'Rejected by the broker';

  @override
  String get subscriptionOfflineHint =>
      'Changes are sent to the broker when you connect.';

  @override
  String get deleteSubscriptionTitle => 'Delete subscription?';

  @override
  String deleteSubscriptionBody(String topic) {
    return 'Stop listening to $topic and remove it from this connection.';
  }

  @override
  String get errTopicWildcard =>
      '“+” and “#” must fill a whole level, and “#” must be last';

  @override
  String get errTopicInvalidChar => 'The topic contains an invalid character';

  @override
  String get errTopicTooLong => 'The topic is too long';

  @override
  String get errTopicDuplicate =>
      'This connection already subscribes to this topic';

  @override
  String get clear => 'Clear';

  @override
  String get clearMessagesTitle => 'Clear messages?';

  @override
  String get clearAllBody =>
      'Delete every message of this connection. This can\'t be undone.';

  @override
  String clearFilteredBody(String topic) {
    return 'Delete the messages matching $topic. This can\'t be undone.';
  }

  @override
  String messageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
      zero: 'No messages',
    );
    return '$_temp0';
  }

  @override
  String get noMessagesYet => 'No messages yet.';

  @override
  String get messagesNoConnection => 'Select a connection to see its messages.';

  @override
  String get retained => 'Retained';

  @override
  String get send => 'Send';

  @override
  String get fieldPayload => 'Payload';

  @override
  String get retain => 'Retain';

  @override
  String get connectToPublish => 'Connect to publish';

  @override
  String get invalidJsonWarning => 'Not valid JSON. It will be sent as typed.';

  @override
  String get errPublishWildcard =>
      'Topics you publish to can\'t contain + or #';

  @override
  String errPayloadInvalid(String format) {
    return 'Not valid $format';
  }

  @override
  String get publishFailed => 'Could not publish.';

  @override
  String get sectionWill => 'Last Will';

  @override
  String get willHint =>
      'The broker publishes this message if the app drops off without disconnecting. Leave the topic empty to turn it off.';

  @override
  String get fieldWillTopic => 'Will topic';

  @override
  String get fieldWillPayload => 'Will payload';

  @override
  String get errWillTopic => 'Enter a topic without + or #';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search topic or payload';

  @override
  String get directionAll => 'All';

  @override
  String get directionIn => 'Received';

  @override
  String get directionOut => 'Sent';

  @override
  String get copyPayload => 'Copy payload';

  @override
  String get copied => 'Copied';

  @override
  String get exportMessages => 'Export messages';

  @override
  String get exportAsJson => 'Export as JSON';

  @override
  String get exportAsCsv => 'Export as CSV';

  @override
  String savedTo(String path) {
    return 'Saved to $path';
  }

  @override
  String get saveFailed => 'Could not save the file.';

  @override
  String get noMatches => 'No messages match.';

  @override
  String get payloadHistory => 'Sent before';

  @override
  String get payloadHistoryEmpty => 'Nothing sent yet';

  @override
  String get importConnections => 'Import connections…';

  @override
  String get exportConnections => 'Export connections…';

  @override
  String importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count connections',
      one: 'Imported 1 connection',
      zero: 'No connections imported',
    );
    return '$_temp0';
  }

  @override
  String importFailed(String detail) {
    return 'Could not import: $detail';
  }

  @override
  String exportSecretsNote(String path) {
    return 'Saved to $path. Passwords and client keys are not included.';
  }

  @override
  String get connectionsMenu => 'Import and export';

  @override
  String get sectionMqtt5 => 'MQTT 5';

  @override
  String get fieldSessionExpiry => 'Session expiry (s)';

  @override
  String get sessionExpiryHint =>
      'Empty = never expires, 0 = ends with the connection';

  @override
  String get fieldReceiveMaximum => 'Receive maximum';

  @override
  String get fieldMaximumPacketSize => 'Maximum packet size (bytes)';

  @override
  String get fieldTopicAliasMaximum => 'Topic alias maximum';

  @override
  String get fieldRequestResponseInfo => 'Request response information';

  @override
  String get fieldRequestProblemInfo => 'Request problem information';

  @override
  String get userProperties => 'User properties';

  @override
  String get addUserProperty => 'Add property';

  @override
  String get propertyName => 'Name';

  @override
  String get propertyValue => 'Value';

  @override
  String get willProperties => 'Will properties (MQTT 5)';

  @override
  String get fieldPayloadFormatIndicator => 'Payload is UTF-8 text';

  @override
  String get fieldWillDelay => 'Will delay (s)';

  @override
  String get fieldMessageExpiry => 'Message expiry (s)';

  @override
  String get fieldContentType => 'Content type';

  @override
  String get fieldResponseTopic => 'Response topic';

  @override
  String get fieldCorrelationData => 'Correlation data';

  @override
  String get fieldTopicAlias => 'Topic alias';

  @override
  String get subscriptionOptions => 'MQTT 5 options';

  @override
  String get fieldSubscriptionId => 'Subscription identifier';

  @override
  String get fieldNoLocal => 'No Local: don\'t receive my own messages';

  @override
  String get fieldRetainAsPublished => 'Retain as Published';

  @override
  String get fieldRetainHandling => 'Retain handling';

  @override
  String get retainHandling0 => 'Send retained messages on subscribe';

  @override
  String get retainHandling1 => 'Only for a new subscription';

  @override
  String get retainHandling2 => 'Never send retained messages';

  @override
  String get hasUserProperties => 'Has user properties';

  @override
  String get metaButton => 'Meta';

  @override
  String get metaTooltip => 'MQTT 5 message properties';

  @override
  String get messageDetails => 'Message details';

  @override
  String get propertySubscriptionIds => 'Subscription identifiers';

  @override
  String get responseInformation => 'Response information';

  @override
  String get close => 'Close';

  @override
  String bgConnectedTitle(String name) {
    return 'Connected to $name';
  }

  @override
  String bgReconnectingTitle(String name) {
    return 'Reconnecting to $name…';
  }

  @override
  String bgConnectingTitle(String name) {
    return 'Connecting to $name…';
  }

  @override
  String get bgText => 'Keeping the MQTT connection open in the background.';

  @override
  String get bgChannelName => 'MQTT connection';

  @override
  String get toggleTheme => 'Switch light or dark theme';

  @override
  String get unfiltered => 'Unfiltered';

  @override
  String get paused => 'Paused';

  @override
  String get everyTopic => 'Every topic on this connection';

  @override
  String get pauseSubscription => 'Pause';

  @override
  String get resumeSubscription => 'Resume';

  @override
  String get fieldFormat => 'Format';

  @override
  String get useTls => 'Use TLS (switches protocol to mqtts:// or wss://)';

  @override
  String get saveConnection => 'Save connection';

  @override
  String get stateOn => 'on';

  @override
  String get stateOff => 'off';

  @override
  String get fieldVersionShort => 'Version';

  @override
  String get fieldCleanStart => 'Clean start';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get activeSubscribed => 'Active (subscribed)';

  @override
  String get payloadDisplay => 'Payload display';

  @override
  String get qosAtMostOnce => 'At most once';

  @override
  String get qosAtLeastOnce => 'At least once';

  @override
  String get qosExactlyOnce => 'Exactly once';

  @override
  String get fieldTopicFilter => 'Topic filter';

  @override
  String get topicFilterHint =>
      '+ matches one level, # matches the rest (only at the end).';

  @override
  String get sectionMqtt5Props => 'MQTT 5 properties';

  @override
  String get propertyRemove => 'Remove property';

  @override
  String get disconnectToEdit => 'Disconnect to edit';

  @override
  String get prettyJson => 'Format JSON';

  @override
  String get showRawJson => 'Show as received';

  @override
  String get about => 'About';

  @override
  String get appDescription =>
      'A cross-platform MQTT client for desktop and Android.';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get releaseNotes => 'Release notes';

  @override
  String get sourceCode => 'Source on GitHub';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get openSourceLicenses => 'Open-source licenses';

  @override
  String copyrightLine(int year, String author, String license) {
    return '© $year $author · $license License';
  }

  @override
  String madeBy(String author) {
    return 'Made by $author';
  }

  @override
  String get linkOpenFailed => 'Couldn\'t open the link.';

  @override
  String get phoneListHint =>
      'Tap a connection to open it. Long-press to edit, duplicate or delete.';

  @override
  String subscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
      zero: 'No subscriptions',
    );
    return '$_temp0';
  }

  @override
  String get compactJson => 'Put JSON on one line';
}
