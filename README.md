# Simpul

<img src="assets/icon/icon.png" alt="Simpul icon" width="96">

*Simpul* is Indonesian for "node". It's a cross-platform MQTT client for IoT on **Android, macOS, Windows and Linux**, built with Flutter. Save broker connections, subscribe to topics, watch messages arrive, and publish, with MQTT 3.1.1 and MQTT 5.

The interface is available in English and Bahasa Indonesia, with light and dark themes.

## Features

**Connections**
- Add, edit, duplicate and delete broker connections.
- Supports `mqtt://`, `mqtts://`, `ws://` and `wss://`.
- TLS options: CA certificate, client certificate and key, and the option to accept self-signed certificates.
- Passwords and client keys are kept in the system's secure storage (Keychain, Keystore, Credential Manager or libsecret), never in the database or in exports.
- Last Will, with topic, payload, QoS and retain.
- One active connection at a time, with clear status and readable errors.
- Auto-reconnect with back-off from the configured interval up to 60 s.
- Import and export connections as JSON, including their subscriptions but not their secrets.

**Subscriptions**
- Topic filters with `+` and `#` wildcards, QoS 0–2, a colour, an alias and a payload display format.
- Each can be switched on or off without deleting it.
- Changes reach the broker immediately while online, and everything is subscribed again after a reconnect.
- Subscriptions the broker refuses are marked.

**Messages**
- History is kept per connection and survives restarts.
- The history limit can be set from 1,000 to 100,000 messages; the default is 10,000.
- Show all messages, or only those matching one subscription.
- Search topics and payloads, and filter by received or sent.
- JSON is shown pretty-printed; binary payloads are shown as hex.
- Copy a payload, or export the current view to JSON or CSV.
- **Publish bar:** set topic, QoS, retain and format (JSON, text, hex, base64), and pick a payload you sent before. Send with ⌘/Ctrl+Enter.

**MQTT 5**
- **Connect options:** Clean Start, Session Expiry, Receive Maximum, Topic Alias Maximum, Maximum Packet Size, Request Response/Problem Information, and user properties.
- **Will properties:** delay, expiry, content type, response topic, correlation data, and user properties.
- **Subscription options:** Subscription Identifier, No Local, Retain as Published, Retain Handling, and user properties.
- **Publish properties** under **Meta**: content type, response topic, correlation data, payload format, expiry, topic alias, and user properties.
- **Message details** show the properties of received messages.
- **Broker responses:** reason codes and strings in errors, and the Response Information from CONNACK.

**Android**
- A foreground service keeps the connection open while the app is in the background, and shows a notification ("Connected to …").

## Download

Download the latest installers from the **[Releases page](https://github.com/izzxxyyy/simpul-mqtt/releases/latest)**. They are built by the [Release workflow](.github/workflows/release.yml) on every `v*` tag.

| Platform | File |
| --- | --- |
| Android | `Simpul-<version>.apk` |
| macOS (Apple Silicon and Intel) | `Simpul-<version>-macos.dmg` |
| Windows (x64) | `Simpul-<version>-windows-setup.exe` |
| Linux (x64) | `Simpul-<version>-linux-x64.tar.gz` |

The builds aren't code-signed yet, so each OS warns the first time:

- **Android:** allow "Install unknown apps" for your browser or file manager.
- **macOS:** drag the app to Applications, then right-click it → **Open** → **Open**.
- **Windows:** in the SmartScreen dialog, choose **More info** → **Run anyway**.
- **Linux:** unpack the archive and run `simpul/mqtt_client_app`. It needs `libgtk-3` and `libsecret-1`.

On phones that stop background apps aggressively (Xiaomi, Oppo, Vivo, Huawei, some Samsung), set the app's battery usage to **Unrestricted** to keep receiving messages in the background.

## Build from source

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer (Dart 3.14). Then fetch the dependencies:

```sh
flutter pub get
```

Run it on the current desktop OS, or on a connected Android device or emulator:

```sh
flutter run -d macos   # or windows, linux, or an Android device id
```

Each OS can only build its own desktop app. Android builds on any of them. For packaging, signing the APK and the release workflow, see [docs/RELEASE.md](docs/RELEASE.md).

| Target | Command |
| --- | --- |
| Android APK | `sh scripts/package_android.sh` |
| macOS DMG | `sh scripts/package_macos.sh` |
| Windows installer | `flutter build windows --release`, then `iscc windows\installer\mqtt_client.iss` |
| Linux tar.gz | `sh scripts/package_linux.sh` |

## Development

```sh
flutter analyze
flutter test
```

The test suite uses an in-memory database and a fake MQTT gateway, so it needs no broker. Tests that talk to a real broker are skipped by default; to run them:

```sh
MQTT_TEST_BROKER=test.mosquitto.org flutter test test/integration
```

After you change the database tables (`lib/core/db/app_database.dart`), regenerate the Drift code:

```sh
dart run build_runner build --delete-conflicting-outputs
```

To add or change UI text, edit `lib/l10n/app_en.arb` and `lib/l10n/app_id.arb`, then run:

```sh
flutter gen-l10n
```

### Project layout

```
lib/
  app/            app shell, router, theme
  core/
    db/           Drift database: settings, connections, subscriptions, messages
    mqtt/         MqttGateway interface; mqtt_client (3.1.1) and mqtt5_client (5) implementations
    secure/       secure storage for passwords and client keys
    files/        save/open dialogs
    widgets/      shared widgets
  features/
    connections/  connection list, form, validation, import/export
    session/      the active connection: connect, reconnect, status
    subscriptions/ subscription list and dialog; keeps the broker in sync
    messages/     history, filters, export, publish bar
    background/   Android foreground service
    settings/     theme, language, history limit, time format
  l10n/           English and Indonesian strings
test/             unit, widget and (opt-in) real-broker tests
docs/             PRD, release guide, UI mockups
```

All broker traffic goes through the `MqttGateway` interface, which has one implementation per protocol version. State is managed with [Riverpod](https://riverpod.dev) and stored with [Drift](https://drift.simonbinder.eu) (SQLite).

## Documentation

- [docs/PRD.md](docs/PRD.md): product requirements and milestones (in Indonesian).
- [docs/RELEASE.md](docs/RELEASE.md): packaging, signing and installing.
- [docs/mockup/](docs/mockup/): UI mockups.

## Known limitations

- Only one connection can be active at a time; several at once is planned for v1.1.
- Each message list shows the newest 2,000 messages; export includes the full history.
- MQTT 5 enhanced authentication (SCRAM) is not supported yet.
- The installers aren't code-signed.

## License

[MIT](LICENSE)
