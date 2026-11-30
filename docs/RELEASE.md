# Release

Installers for v1.0. Every one is unsigned or self-signed for now (see the PRD).

| Platform | Command | Output | Builds on |
| --- | --- | --- | --- |
| Android | `sh scripts/package_android.sh` | `dist/MQTT-Client-<version>.apk` | macOS, Linux, Windows |
| macOS | `sh scripts/package_macos.sh` | `dist/MQTT-Client-<version>-macos.dmg` | macOS only |
| Windows | `flutter build windows --release`, then `iscc /DAppVersion=<version> windows\installer\mqtt_client.iss` | `dist\MQTT-Client-<version>-windows-setup.exe` | Windows only (Inno Setup 6) |
| Linux | `sh scripts/package_linux.sh` | `dist/MQTT-Client-<version>-linux-x64.tar.gz` | Linux only |

The version comes from `version:` in `pubspec.yaml`.

`.github/workflows/release.yml` builds all four on GitHub Actions: run it from the Actions tab, or push a tag such as `v1.0.0`. The installers are attached to the run as artifacts.

## Android signing

Without a key the APK is signed with the debug key. That is fine for trying the app, but every machine has a different debug key, and Android refuses to update an app signed with another key. Before the first real release, make one key and keep it (losing it means users must uninstall to update):

```sh
keytool -genkey -v -keystore ~/mqtt-client-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mqtt-client
```

Then create `android/key.properties` (never commit it):

```properties
storeFile=/Users/<you>/mqtt-client-release.jks
storePassword=<password>
keyAlias=mqtt-client
keyPassword=<password>
```

`android/app/build.gradle.kts` uses it when it exists.

## Installing unsigned builds

- **Android:** allow installing from the browser or file manager when asked ("Install unknown apps").
- **macOS:** open the DMG and drag MQTT Client to Applications. The first time, right-click the app → Open → Open (Gatekeeper blocks unsigned apps on a double-click).
- **Windows:** SmartScreen shows "Windows protected your PC": click More info → Run anyway.
- **Linux:** unpack the tar.gz and run `mqtt-client/mqtt_client_app`. Needs `libgtk-3` and `libsecret-1` (passwords are kept in the system keyring).

## Android in the background

While a connection is open the app runs a foreground service with a notification ("Connected to …"), so Android doesn't freeze the connection when the app is in the background. Some phones (Xiaomi, Oppo, Vivo, Huawei, Samsung) still stop background apps; if messages stop arriving, set the app's battery usage to "Unrestricted". Swiping the app away from recent apps ends the service and the connection.
