import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MQTT Client'**
  String get appTitle;

  /// No description provided for @connections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get connections;

  /// No description provided for @subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptions;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @newConnection.
  ///
  /// In en, this message translates to:
  /// **'New connection'**
  String get newConnection;

  /// No description provided for @noConnections.
  ///
  /// In en, this message translates to:
  /// **'No connections yet. Add one to get started.'**
  String get noConnections;

  /// No description provided for @noConnectionSelected.
  ///
  /// In en, this message translates to:
  /// **'Select a connection to see its subscriptions.'**
  String get noConnectionSelected;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages will appear here once you connect.'**
  String get noMessages;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'Follows the system by default'**
  String get languageHint;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @historyLimit.
  ///
  /// In en, this message translates to:
  /// **'Message history limit'**
  String get historyLimit;

  /// No description provided for @historyLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Per connection, 1,000–100,000'**
  String get historyLimitHint;

  /// No description provided for @historyLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1,000 and 100,000'**
  String get historyLimitInvalid;

  /// No description provided for @timeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get timeFormat;

  /// No description provided for @timeFormatTime.
  ///
  /// In en, this message translates to:
  /// **'Time only'**
  String get timeFormatTime;

  /// No description provided for @timeFormatDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get timeFormatDateTime;

  /// No description provided for @autoConnect.
  ///
  /// In en, this message translates to:
  /// **'Auto-connect on launch'**
  String get autoConnect;

  /// No description provided for @autoConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Reconnects the last used connection'**
  String get autoConnectHint;

  /// No description provided for @statusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get statusDisconnected;

  /// No description provided for @statusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get statusConnecting;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @statusReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get statusReconnecting;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get statusError;

  /// No description provided for @reconnectingIn.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting in {seconds} s'**
  String reconnectingIn(int seconds);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @copyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyName(String name);

  /// No description provided for @deleteConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete connection?'**
  String get deleteConnectionTitle;

  /// No description provided for @deleteConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be deleted, together with its subscriptions and message history.'**
  String deleteConnectionBody(String name);

  /// No description provided for @switchConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch connection?'**
  String get switchConnectionTitle;

  /// No description provided for @switchConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Only one connection can be active. Disconnect from “{current}” and connect to “{next}”?'**
  String switchConnectionBody(String current, String next);

  /// No description provided for @switchAction.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchAction;

  /// No description provided for @reconnectToApply.
  ///
  /// In en, this message translates to:
  /// **'Saved. Reconnect to apply the changes.'**
  String get reconnectToApply;

  /// No description provided for @editConnection.
  ///
  /// In en, this message translates to:
  /// **'Edit connection'**
  String get editConnection;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @sectionMqtt.
  ///
  /// In en, this message translates to:
  /// **'MQTT'**
  String get sectionMqtt;

  /// No description provided for @sectionTls.
  ///
  /// In en, this message translates to:
  /// **'TLS / SSL'**
  String get sectionTls;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldProtocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get fieldProtocol;

  /// No description provided for @fieldHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get fieldHost;

  /// No description provided for @fieldPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get fieldPort;

  /// No description provided for @fieldPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get fieldPath;

  /// No description provided for @fieldClientId.
  ///
  /// In en, this message translates to:
  /// **'Client ID'**
  String get fieldClientId;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @fieldUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get fieldUsername;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Stored in secure storage'**
  String get passwordHint;

  /// No description provided for @fieldVersion.
  ///
  /// In en, this message translates to:
  /// **'MQTT version'**
  String get fieldVersion;

  /// No description provided for @version5Later.
  ///
  /// In en, this message translates to:
  /// **'MQTT 5.0 support arrives in a later update.'**
  String get version5Later;

  /// No description provided for @fieldCleanSession.
  ///
  /// In en, this message translates to:
  /// **'Clean session'**
  String get fieldCleanSession;

  /// No description provided for @fieldKeepAlive.
  ///
  /// In en, this message translates to:
  /// **'Keep alive (s)'**
  String get fieldKeepAlive;

  /// No description provided for @fieldConnectTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connect timeout (s)'**
  String get fieldConnectTimeout;

  /// No description provided for @fieldAutoReconnect.
  ///
  /// In en, this message translates to:
  /// **'Auto reconnect'**
  String get fieldAutoReconnect;

  /// No description provided for @fieldReconnectInterval.
  ///
  /// In en, this message translates to:
  /// **'Reconnect every (s)'**
  String get fieldReconnectInterval;

  /// No description provided for @tlsCaCert.
  ///
  /// In en, this message translates to:
  /// **'CA certificate'**
  String get tlsCaCert;

  /// No description provided for @tlsClientCert.
  ///
  /// In en, this message translates to:
  /// **'Client certificate'**
  String get tlsClientCert;

  /// No description provided for @tlsClientKey.
  ///
  /// In en, this message translates to:
  /// **'Client key'**
  String get tlsClientKey;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file…'**
  String get chooseFile;

  /// No description provided for @removeFile.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeFile;

  /// No description provided for @fileSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get fileSet;

  /// No description provided for @fileNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get fileNotSet;

  /// No description provided for @fileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That file isn’t a readable PEM text file.'**
  String get fileUnreadable;

  /// No description provided for @tlsAllowInvalid.
  ///
  /// In en, this message translates to:
  /// **'Allow invalid or self-signed certificates'**
  String get tlsAllowInvalid;

  /// No description provided for @tlsAllowInvalidWarning.
  ///
  /// In en, this message translates to:
  /// **'The connection is no longer protected against impersonation. Use only with brokers you trust.'**
  String get tlsAllowInvalidWarning;

  /// No description provided for @tlsOnlySecure.
  ///
  /// In en, this message translates to:
  /// **'TLS settings apply only to mqtts:// and wss://.'**
  String get tlsOnlySecure;

  /// No description provided for @clientIdLongWarning.
  ///
  /// In en, this message translates to:
  /// **'Longer than 23 characters; some brokers reject this.'**
  String get clientIdLongWarning;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get errorRequired;

  /// No description provided for @errorDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'Another connection already uses this name'**
  String get errorDuplicateName;

  /// No description provided for @errorInvalidHost.
  ///
  /// In en, this message translates to:
  /// **'Enter a hostname or IP, without scheme or port'**
  String get errorInvalidHost;

  /// No description provided for @errorRange.
  ///
  /// In en, this message translates to:
  /// **'Must be between {min} and {max}'**
  String errorRange(int min, int max);

  /// No description provided for @errorPath.
  ///
  /// In en, this message translates to:
  /// **'Must start with /'**
  String get errorPath;

  /// No description provided for @errAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed: wrong username or password.'**
  String get errAuthFailed;

  /// No description provided for @errNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'Not authorized by the broker.'**
  String get errNotAuthorized;

  /// No description provided for @errIdentifierRejected.
  ///
  /// In en, this message translates to:
  /// **'The broker rejected the client ID.'**
  String get errIdentifierRejected;

  /// No description provided for @errProtocolRejected.
  ///
  /// In en, this message translates to:
  /// **'The broker does not accept MQTT 3.1.1.'**
  String get errProtocolRejected;

  /// No description provided for @errBrokerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The broker is unavailable.'**
  String get errBrokerUnavailable;

  /// No description provided for @errHostNotFound.
  ///
  /// In en, this message translates to:
  /// **'Host not found.'**
  String get errHostNotFound;

  /// No description provided for @errConnectionRefused.
  ///
  /// In en, this message translates to:
  /// **'Connection refused. Check the host and port.'**
  String get errConnectionRefused;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out.'**
  String get errTimeout;

  /// No description provided for @errTlsCertificate.
  ///
  /// In en, this message translates to:
  /// **'The broker’s certificate is not valid.'**
  String get errTlsCertificate;

  /// No description provided for @errTls.
  ///
  /// In en, this message translates to:
  /// **'TLS handshake failed.'**
  String get errTls;

  /// No description provided for @errInvalidCertificateFile.
  ///
  /// In en, this message translates to:
  /// **'A certificate or key file could not be used.'**
  String get errInvalidCertificateFile;

  /// No description provided for @errLostConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection lost.'**
  String get errLostConnection;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not connect.'**
  String get errUnknown;

  /// No description provided for @newSubscription.
  ///
  /// In en, this message translates to:
  /// **'New subscription'**
  String get newSubscription;

  /// No description provided for @editSubscription.
  ///
  /// In en, this message translates to:
  /// **'Edit subscription'**
  String get editSubscription;

  /// No description provided for @fieldTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get fieldTopic;

  /// No description provided for @topicHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. sensors/+/temperature'**
  String get topicHint;

  /// No description provided for @fieldQos.
  ///
  /// In en, this message translates to:
  /// **'QoS'**
  String get fieldQos;

  /// No description provided for @qosLabel.
  ///
  /// In en, this message translates to:
  /// **'QoS {qos}'**
  String qosLabel(int qos);

  /// No description provided for @fieldAlias.
  ///
  /// In en, this message translates to:
  /// **'Alias'**
  String get fieldAlias;

  /// No description provided for @aliasHint.
  ///
  /// In en, this message translates to:
  /// **'Shown instead of the topic'**
  String get aliasHint;

  /// No description provided for @fieldColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get fieldColor;

  /// No description provided for @fieldPayloadFormat.
  ///
  /// In en, this message translates to:
  /// **'Payload format'**
  String get fieldPayloadFormat;

  /// No description provided for @payloadAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get payloadAuto;

  /// No description provided for @payloadText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get payloadText;

  /// No description provided for @payloadJson.
  ///
  /// In en, this message translates to:
  /// **'JSON'**
  String get payloadJson;

  /// No description provided for @payloadHex.
  ///
  /// In en, this message translates to:
  /// **'Hex'**
  String get payloadHex;

  /// No description provided for @payloadBase64.
  ///
  /// In en, this message translates to:
  /// **'Base64'**
  String get payloadBase64;

  /// No description provided for @allMessages.
  ///
  /// In en, this message translates to:
  /// **'All messages'**
  String get allMessages;

  /// No description provided for @noSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet. Add a topic to start receiving messages.'**
  String get noSubscriptions;

  /// No description provided for @subscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionActive;

  /// No description provided for @subscriptionPending.
  ///
  /// In en, this message translates to:
  /// **'Subscribing…'**
  String get subscriptionPending;

  /// No description provided for @subscriptionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected by the broker'**
  String get subscriptionRejected;

  /// No description provided for @subscriptionOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Changes are sent to the broker when you connect.'**
  String get subscriptionOfflineHint;

  /// No description provided for @deleteSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete subscription?'**
  String get deleteSubscriptionTitle;

  /// No description provided for @deleteSubscriptionBody.
  ///
  /// In en, this message translates to:
  /// **'Stop listening to {topic} and remove it from this connection.'**
  String deleteSubscriptionBody(String topic);

  /// No description provided for @errTopicWildcard.
  ///
  /// In en, this message translates to:
  /// **'“+” and “#” must fill a whole level, and “#” must be last'**
  String get errTopicWildcard;

  /// No description provided for @errTopicInvalidChar.
  ///
  /// In en, this message translates to:
  /// **'The topic contains an invalid character'**
  String get errTopicInvalidChar;

  /// No description provided for @errTopicTooLong.
  ///
  /// In en, this message translates to:
  /// **'The topic is too long'**
  String get errTopicTooLong;

  /// No description provided for @errTopicDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This connection already subscribes to this topic'**
  String get errTopicDuplicate;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear messages?'**
  String get clearMessagesTitle;

  /// No description provided for @clearAllBody.
  ///
  /// In en, this message translates to:
  /// **'Delete every message of this connection. This can\'t be undone.'**
  String get clearAllBody;

  /// No description provided for @clearFilteredBody.
  ///
  /// In en, this message translates to:
  /// **'Delete the messages matching {topic}. This can\'t be undone.'**
  String clearFilteredBody(String topic);

  /// No description provided for @messageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No messages} =1{1 message} other{{count} messages}}'**
  String messageCount(int count);

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get noMessagesYet;

  /// No description provided for @messagesNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Select a connection to see its messages.'**
  String get messagesNoConnection;

  /// No description provided for @retained.
  ///
  /// In en, this message translates to:
  /// **'Retained'**
  String get retained;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @fieldPayload.
  ///
  /// In en, this message translates to:
  /// **'Payload'**
  String get fieldPayload;

  /// No description provided for @retain.
  ///
  /// In en, this message translates to:
  /// **'Retain'**
  String get retain;

  /// No description provided for @connectToPublish.
  ///
  /// In en, this message translates to:
  /// **'Connect to publish'**
  String get connectToPublish;

  /// No description provided for @invalidJsonWarning.
  ///
  /// In en, this message translates to:
  /// **'Not valid JSON. It will be sent as typed.'**
  String get invalidJsonWarning;

  /// No description provided for @errPublishWildcard.
  ///
  /// In en, this message translates to:
  /// **'Topics you publish to can\'t contain + or #'**
  String get errPublishWildcard;

  /// No description provided for @errPayloadInvalid.
  ///
  /// In en, this message translates to:
  /// **'Not valid {format}'**
  String errPayloadInvalid(String format);

  /// No description provided for @publishFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not publish.'**
  String get publishFailed;

  /// No description provided for @sectionWill.
  ///
  /// In en, this message translates to:
  /// **'Last Will'**
  String get sectionWill;

  /// No description provided for @willHint.
  ///
  /// In en, this message translates to:
  /// **'The broker publishes this message if the app drops off without disconnecting. Leave the topic empty to turn it off.'**
  String get willHint;

  /// No description provided for @fieldWillTopic.
  ///
  /// In en, this message translates to:
  /// **'Will topic'**
  String get fieldWillTopic;

  /// No description provided for @fieldWillPayload.
  ///
  /// In en, this message translates to:
  /// **'Will payload'**
  String get fieldWillPayload;

  /// No description provided for @errWillTopic.
  ///
  /// In en, this message translates to:
  /// **'Enter a topic without + or #'**
  String get errWillTopic;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search topic or payload'**
  String get searchHint;

  /// No description provided for @directionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get directionAll;

  /// No description provided for @directionIn.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get directionIn;

  /// No description provided for @directionOut.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get directionOut;

  /// No description provided for @copyPayload.
  ///
  /// In en, this message translates to:
  /// **'Copy payload'**
  String get copyPayload;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @exportMessages.
  ///
  /// In en, this message translates to:
  /// **'Export messages'**
  String get exportMessages;

  /// No description provided for @exportAsJson.
  ///
  /// In en, this message translates to:
  /// **'Export as JSON'**
  String get exportAsJson;

  /// No description provided for @exportAsCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportAsCsv;

  /// No description provided for @savedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String savedTo(String path);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file.'**
  String get saveFailed;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No messages match.'**
  String get noMatches;

  /// No description provided for @payloadHistory.
  ///
  /// In en, this message translates to:
  /// **'Sent before'**
  String get payloadHistory;

  /// No description provided for @payloadHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing sent yet'**
  String get payloadHistoryEmpty;

  /// No description provided for @importConnections.
  ///
  /// In en, this message translates to:
  /// **'Import connections…'**
  String get importConnections;

  /// No description provided for @exportConnections.
  ///
  /// In en, this message translates to:
  /// **'Export connections…'**
  String get exportConnections;

  /// No description provided for @importedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No connections imported} =1{Imported 1 connection} other{Imported {count} connections}}'**
  String importedCount(int count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import: {detail}'**
  String importFailed(String detail);

  /// No description provided for @exportSecretsNote.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}. Passwords and client keys are not included.'**
  String exportSecretsNote(String path);

  /// No description provided for @connectionsMenu.
  ///
  /// In en, this message translates to:
  /// **'Import and export'**
  String get connectionsMenu;

  /// No description provided for @sectionMqtt5.
  ///
  /// In en, this message translates to:
  /// **'MQTT 5'**
  String get sectionMqtt5;

  /// No description provided for @fieldSessionExpiry.
  ///
  /// In en, this message translates to:
  /// **'Session expiry (s)'**
  String get fieldSessionExpiry;

  /// No description provided for @sessionExpiryHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = never expires, 0 = ends with the connection'**
  String get sessionExpiryHint;

  /// No description provided for @fieldReceiveMaximum.
  ///
  /// In en, this message translates to:
  /// **'Receive maximum'**
  String get fieldReceiveMaximum;

  /// No description provided for @fieldMaximumPacketSize.
  ///
  /// In en, this message translates to:
  /// **'Maximum packet size (bytes)'**
  String get fieldMaximumPacketSize;

  /// No description provided for @fieldTopicAliasMaximum.
  ///
  /// In en, this message translates to:
  /// **'Topic alias maximum'**
  String get fieldTopicAliasMaximum;

  /// No description provided for @fieldRequestResponseInfo.
  ///
  /// In en, this message translates to:
  /// **'Request response information'**
  String get fieldRequestResponseInfo;

  /// No description provided for @fieldRequestProblemInfo.
  ///
  /// In en, this message translates to:
  /// **'Request problem information'**
  String get fieldRequestProblemInfo;

  /// No description provided for @userProperties.
  ///
  /// In en, this message translates to:
  /// **'User properties'**
  String get userProperties;

  /// No description provided for @addUserProperty.
  ///
  /// In en, this message translates to:
  /// **'Add property'**
  String get addUserProperty;

  /// No description provided for @propertyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get propertyName;

  /// No description provided for @propertyValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get propertyValue;

  /// No description provided for @willProperties.
  ///
  /// In en, this message translates to:
  /// **'Will properties (MQTT 5)'**
  String get willProperties;

  /// No description provided for @fieldPayloadFormatIndicator.
  ///
  /// In en, this message translates to:
  /// **'Payload is UTF-8 text'**
  String get fieldPayloadFormatIndicator;

  /// No description provided for @fieldWillDelay.
  ///
  /// In en, this message translates to:
  /// **'Will delay (s)'**
  String get fieldWillDelay;

  /// No description provided for @fieldMessageExpiry.
  ///
  /// In en, this message translates to:
  /// **'Message expiry (s)'**
  String get fieldMessageExpiry;

  /// No description provided for @fieldContentType.
  ///
  /// In en, this message translates to:
  /// **'Content type'**
  String get fieldContentType;

  /// No description provided for @fieldResponseTopic.
  ///
  /// In en, this message translates to:
  /// **'Response topic'**
  String get fieldResponseTopic;

  /// No description provided for @fieldCorrelationData.
  ///
  /// In en, this message translates to:
  /// **'Correlation data'**
  String get fieldCorrelationData;

  /// No description provided for @fieldTopicAlias.
  ///
  /// In en, this message translates to:
  /// **'Topic alias'**
  String get fieldTopicAlias;

  /// No description provided for @subscriptionOptions.
  ///
  /// In en, this message translates to:
  /// **'MQTT 5 options'**
  String get subscriptionOptions;

  /// No description provided for @fieldSubscriptionId.
  ///
  /// In en, this message translates to:
  /// **'Subscription identifier'**
  String get fieldSubscriptionId;

  /// No description provided for @fieldNoLocal.
  ///
  /// In en, this message translates to:
  /// **'No Local: don\'t receive my own messages'**
  String get fieldNoLocal;

  /// No description provided for @fieldRetainAsPublished.
  ///
  /// In en, this message translates to:
  /// **'Retain as Published'**
  String get fieldRetainAsPublished;

  /// No description provided for @fieldRetainHandling.
  ///
  /// In en, this message translates to:
  /// **'Retain handling'**
  String get fieldRetainHandling;

  /// No description provided for @retainHandling0.
  ///
  /// In en, this message translates to:
  /// **'Send retained messages on subscribe'**
  String get retainHandling0;

  /// No description provided for @retainHandling1.
  ///
  /// In en, this message translates to:
  /// **'Only for a new subscription'**
  String get retainHandling1;

  /// No description provided for @retainHandling2.
  ///
  /// In en, this message translates to:
  /// **'Never send retained messages'**
  String get retainHandling2;

  /// No description provided for @hasUserProperties.
  ///
  /// In en, this message translates to:
  /// **'Has user properties'**
  String get hasUserProperties;

  /// No description provided for @metaButton.
  ///
  /// In en, this message translates to:
  /// **'Meta'**
  String get metaButton;

  /// No description provided for @metaTooltip.
  ///
  /// In en, this message translates to:
  /// **'MQTT 5 message properties'**
  String get metaTooltip;

  /// No description provided for @messageDetails.
  ///
  /// In en, this message translates to:
  /// **'Message details'**
  String get messageDetails;

  /// No description provided for @propertySubscriptionIds.
  ///
  /// In en, this message translates to:
  /// **'Subscription identifiers'**
  String get propertySubscriptionIds;

  /// No description provided for @responseInformation.
  ///
  /// In en, this message translates to:
  /// **'Response information'**
  String get responseInformation;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @bgConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String bgConnectedTitle(String name);

  /// No description provided for @bgReconnectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to {name}…'**
  String bgReconnectingTitle(String name);

  /// No description provided for @bgConnectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {name}…'**
  String bgConnectingTitle(String name);

  /// No description provided for @bgText.
  ///
  /// In en, this message translates to:
  /// **'Keeping the MQTT connection open in the background.'**
  String get bgText;

  /// No description provided for @bgChannelName.
  ///
  /// In en, this message translates to:
  /// **'MQTT connection'**
  String get bgChannelName;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Switch light or dark theme'**
  String get toggleTheme;

  /// No description provided for @unfiltered.
  ///
  /// In en, this message translates to:
  /// **'Unfiltered'**
  String get unfiltered;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @everyTopic.
  ///
  /// In en, this message translates to:
  /// **'Every topic on this connection'**
  String get everyTopic;

  /// No description provided for @pauseSubscription.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseSubscription;

  /// No description provided for @resumeSubscription.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeSubscription;

  /// No description provided for @fieldFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get fieldFormat;

  /// No description provided for @useTls.
  ///
  /// In en, this message translates to:
  /// **'Use TLS (switches protocol to mqtts:// or wss://)'**
  String get useTls;

  /// No description provided for @saveConnection.
  ///
  /// In en, this message translates to:
  /// **'Save connection'**
  String get saveConnection;

  /// No description provided for @stateOn.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get stateOn;

  /// No description provided for @stateOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get stateOff;

  /// No description provided for @fieldVersionShort.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get fieldVersionShort;

  /// No description provided for @fieldCleanStart.
  ///
  /// In en, this message translates to:
  /// **'Clean start'**
  String get fieldCleanStart;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @activeSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Active (subscribed)'**
  String get activeSubscribed;

  /// No description provided for @payloadDisplay.
  ///
  /// In en, this message translates to:
  /// **'Payload display'**
  String get payloadDisplay;

  /// No description provided for @qosAtMostOnce.
  ///
  /// In en, this message translates to:
  /// **'At most once'**
  String get qosAtMostOnce;

  /// No description provided for @qosAtLeastOnce.
  ///
  /// In en, this message translates to:
  /// **'At least once'**
  String get qosAtLeastOnce;

  /// No description provided for @qosExactlyOnce.
  ///
  /// In en, this message translates to:
  /// **'Exactly once'**
  String get qosExactlyOnce;

  /// No description provided for @fieldTopicFilter.
  ///
  /// In en, this message translates to:
  /// **'Topic filter'**
  String get fieldTopicFilter;

  /// No description provided for @topicFilterHint.
  ///
  /// In en, this message translates to:
  /// **'+ matches one level, # matches the rest (only at the end).'**
  String get topicFilterHint;

  /// No description provided for @sectionMqtt5Props.
  ///
  /// In en, this message translates to:
  /// **'MQTT 5 properties'**
  String get sectionMqtt5Props;

  /// No description provided for @propertyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove property'**
  String get propertyRemove;

  /// No description provided for @disconnectToEdit.
  ///
  /// In en, this message translates to:
  /// **'Disconnect to edit'**
  String get disconnectToEdit;

  /// No description provided for @prettyJson.
  ///
  /// In en, this message translates to:
  /// **'Format JSON'**
  String get prettyJson;

  /// No description provided for @showRawJson.
  ///
  /// In en, this message translates to:
  /// **'Show as received'**
  String get showRawJson;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'A cross-platform MQTT client for desktop and Android.'**
  String get appDescription;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @releaseNotes.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get releaseNotes;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source on GitHub'**
  String get sourceCode;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get openSourceLicenses;

  /// No description provided for @copyrightLine.
  ///
  /// In en, this message translates to:
  /// **'© {year} {author} · {license} License'**
  String copyrightLine(int year, String author, String license);

  /// No description provided for @madeBy.
  ///
  /// In en, this message translates to:
  /// **'Made by {author}'**
  String madeBy(String author);

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get linkOpenFailed;

  /// No description provided for @phoneListHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a connection to open it. Long-press to edit, duplicate or delete.'**
  String get phoneListHint;

  /// No description provided for @subscriptionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No subscriptions} =1{1 subscription} other{{count} subscriptions}}'**
  String subscriptionCount(int count);

  /// No description provided for @compactJson.
  ///
  /// In en, this message translates to:
  /// **'Put JSON on one line'**
  String get compactJson;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
