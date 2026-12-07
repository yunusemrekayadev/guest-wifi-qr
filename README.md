# Guest Wi-Fi QR

[![Flutter CI](https://github.com/yunusemrekayadev/guest-wifi-qr/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/guest-wifi-qr/actions/workflows/ci.yml)

Create a Wi-Fi QR code on your device so a guest can scan it to join. This Flutter app is project 03 in the portfolio.

## Screenshots

<table>
  <tr>
    <th></th>
    <th>Network details</th>
    <th>Guest QR code</th>
    <th>Settings</th>
  </tr>
  <tr>
    <th>Light</th>
    <td><img src="docs/screenshots/en_light_1form.png" alt="Network details form with SSID, security, password, and hidden network controls (English, light theme)" width="240"></td>
    <td><img src="docs/screenshots/en_light_2qr.png" alt="Generated guest QR code with the secure save option and the saved network card (English, light theme)" width="240"></td>
    <td><img src="docs/screenshots/en_light_3settings.png" alt="Settings screen with appearance and language choices (English, light theme)" width="240"></td>
  </tr>
  <tr>
    <th>Dark</th>
    <td><img src="docs/screenshots/en_dark_1form.png" alt="Network details form with SSID, security, password, and hidden network controls (English, dark theme)" width="240"></td>
    <td><img src="docs/screenshots/en_dark_2qr.png" alt="Generated guest QR code with the secure save option and the saved network card (English, dark theme)" width="240"></td>
    <td><img src="docs/screenshots/en_dark_3settings.png" alt="Settings screen with appearance and language choices (English, dark theme)" width="240"></td>
  </tr>
</table>

<details>
<summary>Turkish (Türkçe) interface</summary>

<table>
  <tr>
    <th></th>
    <th>Network details</th>
    <th>Guest QR code</th>
    <th>Settings</th>
  </tr>
  <tr>
    <th>Light</th>
    <td><img src="docs/screenshots/tr_light_1form.png" alt="Network details form with SSID, security, password, and hidden network controls (Turkish, light theme)" width="200"></td>
    <td><img src="docs/screenshots/tr_light_2qr.png" alt="Generated guest QR code with the secure save option and the saved network card (Turkish, light theme)" width="200"></td>
    <td><img src="docs/screenshots/tr_light_3settings.png" alt="Settings screen with appearance and language choices (Turkish, light theme)" width="200"></td>
  </tr>
  <tr>
    <th>Dark</th>
    <td><img src="docs/screenshots/tr_dark_1form.png" alt="Network details form with SSID, security, password, and hidden network controls (Turkish, dark theme)" width="200"></td>
    <td><img src="docs/screenshots/tr_dark_2qr.png" alt="Generated guest QR code with the secure save option and the saved network card (Turkish, dark theme)" width="200"></td>
    <td><img src="docs/screenshots/tr_dark_3settings.png" alt="Settings screen with appearance and language choices (Turkish, dark theme)" width="200"></td>
  </tr>
</table>

</details>

The screenshots use a fictitious network and demonstration credentials.

## Features

- Generate a code for WPA/WPA2 Personal or an open network, including hidden SSIDs.
- Enter the exact SSID and validate the password before generating a code. Editing the form hides the previous code.
- Save one network on the device by choice. Restore it with the password masked, replace it with confirmation, or forget it.
- Choose English or Türkçe and Light, Dark, or System appearance from **Settings**.
- Generate and present the QR code offline.
- Use a refreshed Material 3 interface with a blue–cyan brand theme in matching light and dark variants.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Provide accessible form controls and responsive single-column and two-column layouts. A shared theme in `lib/core/theme.dart` defines the light and dark color schemes. |
| Provider | Shares the saved-network and QR preview state through a small `ChangeNotifier`. |
| get_it and go_router | Inject the repository and preferences at startup and connect the generator and Settings routes. |
| qr_flutter | Renders a high-contrast QR code from the validated payload. |
| flutter_secure_storage | Stores the optional network profile using platform secure storage. |
| SharedPreferencesAsync | Stores the interface language and appearance independently of credentials. |
| Flutter localization and ARB | Generate typed English and Turkish interface strings. |

## Architecture

```mermaid
flowchart TD
    UI["Wi-Fi form, QR preview, and Settings"] --> STATE["Provider controllers"]
    STATE --> RULES["Pure Dart validation and QR payload"]
    STATE --> REPO["NetworkRepository and typed results"]
    SECURE["SecureNetworkRepository"] -. implements .-> REPO
    SECURE --> VAULT[("Platform secure storage")]
    STATE --> PREFS[("SharedPreferencesAsync")]
    START["get_it composition root"] --> SECURE
    START --> STATE
```

```text
.
├── .github/workflows/ci.yml
├── android/
├── ios/
├── docs/screenshots/
├── integration_test/guest_network_flow_test.dart
├── lib/
│   ├── core/
│   ├── features/wifi/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   ├── main.dart
│   └── wifi_app.dart
├── test/
├── tool/check_coverage.dart
├── pubspec.yaml
└── pubspec.lock
```

## QR format and storage

The encoder uses the ZXing `WIFI:` format. It escapes delimiter characters, preserves the SSID exactly as entered, quotes hex-looking text, and leaves a raw 64-digit key unquoted. Open-network codes omit the password field. The generator supports SSIDs of 1–32 UTF-8 bytes and WPA/WPA2 passphrases of 8–63 printable ASCII characters or a 64-digit hex key. [ZXing Wi-Fi encoding](https://github.com/zxing/zxing/wiki/Barcode-Contents#wi-fi-network-config-android-ios-11) · [WPA/WPA2 key formats](https://w1.fi/wpa_supplicant/devel/structwpa__ssid.html)

No database server or API key is needed. The app creates the optional network record when the user taps **Save on this device**.

| Store | Key | Record |
| --- | --- | --- |
| Platform secure storage | `guest_network_v1` | Versioned record with SSID, security type, password, and hidden flag. |
| SharedPreferencesAsync | `appearance` | `system`, `light`, or `dark`. |
| SharedPreferencesAsync | `language` | `en` or `tr`. |

The QR code contains the network credentials, so display it to the intended guests. The app's current security options are WPA/WPA2 Personal and open networks. WPA3-only and enterprise modes are outside this version's supported options.

## Install and run

Use Flutter **3.47.7** and Dart **3.13.5**. Set up an Android SDK and device or emulator. For iOS, use macOS with Xcode and select your Runner signing team for a physical device.

```bash
git clone https://github.com/yunusemrekayadev/guest-wifi-qr.git
cd guest-wifi-qr
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter devices
flutter run
```

## Tests and CI

```bash
dart format --output=none --set-exit-if-changed lib/core lib/features lib/main.dart lib/wifi_app.dart test integration_test tool
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart
flutter test integration_test -d emulator-5554
flutter build apk --debug
```

Use the ID reported by `flutter devices`. Tests cover QR escaping, SSID byte limits, password rules, corrupted storage, replacement confirmation, localization, and appearance. The Android integration suite exercises the secure-storage round trip and deletion.

GitHub Actions checks formatting, analysis, tests, a **60%** line coverage gate, and the Android debug build. Successful pushes or manual runs on portfolio branches register a preview in the corresponding GitHub Environment. The debug APK is available in the run's **Artifacts** section.

| Branch and environment | Role |
| --- | --- |
| `dev` | Integrate feature changes. |
| `test` | Verify a candidate build. |
| `main` | Keep the verified portfolio baseline. |

Use Conventional Commits such as `fix: preserve escaped SSID characters`.

## Engineering skills demonstrated

Protocol encoding, byte-level validation, opt-in handling of credentials, secure storage boundaries, Provider state management, and an Android integration test through the platform storage API.

## Roadmap

- Verify WPA3-only compatibility across supported phone scanners.
- Add an optional large QR presentation mode for tablets.

## License

[MIT](LICENSE)
