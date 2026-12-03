<h4 align="right"><strong>English</strong> | <a href="README.zh-CN.md">简体中文</a></h4>
<p align="center">
    <img src=assets/icon/app_icon.png width=138/>
</p>
<h1 align="center">Tether</h1>
<p align="center"><strong>Tether turns an Android phone into a wireless keyboard and mouse for macOS over the Classic Bluetooth HID profile. The phone appears to macOS as a standard Bluetooth keyboard/trackpad pair — no companion app, no driver, and no network connection is required on the Mac side.</strong></p>

<p align="center"><strong>**Platform:** Android 9 (API 28) and above</strong></p>
<p align="center"><strong>**Target host:** macOS 12 and above</strong></p>


## Overview

The application registers a composite HID device (mouse, keyboard, and consumer
control) through the Android `BluetoothHidDevice` API and streams input reports to the
paired Mac. All input processing happens on the phone; the Mac only receives standard
HID reports, which means it requires no software installation and keeps working across
OS updates.

## Screenshots

| Touchpad | Keyboard |
| --- | --- |
| <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-01-28-538_com tether-edit" src="https://github.com/user-attachments/assets/0223575d-82c0-44a4-9b49-6e1a721a9a20" /> | <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-03-01-948_com tether-edit" src="https://github.com/user-attachments/assets/43a7e53d-4a47-41be-b347-93486700b960" /> |

| Devices | Settings |
| --- | --- |
| <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-02-17-643_com tether-edit" src="https://github.com/user-attachments/assets/f2bbb953-5e29-44ad-b4c9-d73e1bf3683a" /> | <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-02-26-376_com tether-edit" src="https://github.com/user-attachments/assets/4beec5cd-266f-422e-824e-15587c1aa938" /> |

## Features

| Area | Capability |
| --- | --- |
| Pointer | 8-bit boot-mouse reports, sub-pixel accumulation, 16 ms report throttling, adjustable gain (0.2×–8×) with a velocity-based acceleration curve |
| Gestures | Single-finger move, tap for left click, double tap for double click, two-finger scroll, two-finger tap for right click |
| Keyboard | 21 macOS shortcuts, free-text input, dedicated Return key |
| Chinese input | Unicode Hex Input fallback (requires the macOS input source of the same name) |
| Media | Volume up/down, play/pause, mute, with an F-key compatibility fallback |
| Calibration | Guided four-direction wizard that detects and corrects axis order and direction automatically |
| Diagnostics | In-app event log (last 100 entries) with one-tap copy, covering pointer input, outgoing reports, and connection events |
| Connection | Foreground service keeps the HID registration alive across screen lock; exponential-backoff recovery; manual disconnect is never overridden |

## Requirements

**Phone**

- Android 9 (API 28) or later, with a Bluetooth stack that supports the HID Device role
- Bluetooth permissions: `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN` (Android 12+)
- Notification permission (Android 13+), used by the foreground service that maintains
  the connection while the screen is locked

**Mac**

- macOS 12 or later
- Bluetooth enabled

## Installation

### Option A — Install a published build

1. Open the [Releases](https://github.com/PurBlu/Tether/releases) page.
2. Download `Tether-1.0.0.apk` and transfer it to the phone.
3. Allow installation from unknown sources when prompted, then install.
4. Grant the Bluetooth and notification permissions on first launch.

### Option B — Build from source

```bash
git clone https://github.com/PurBlu/Tether.git
cd Tether
flutter pub get
flutter build apk --release
```

The output is written to `build/app/outputs/flutter-apk/app-release.apk`.

### Option C — Download a CI artifact

Every push to `main` triggers the `Build Tether APK` workflow. Open the latest run under
the **Actions** tab and download the `Tether-APK` artifact.

## Pairing

The Mac initiates the connection; the phone only advertises itself.

1. In Tether, open **Devices** and tap **Enable pairing mode**.
2. Allow the system prompt *Allow Bluetooth device discovery*.
3. On the Mac, open **System Settings → Bluetooth**.
4. Select **Tether** in the device list.
5. Accept the pairing request on the Mac; if a pairing prompt appears on the phone,
   accept it as well.

Once paired, the Mac reconnects automatically after a screen lock or sleep cycle, as
long as the foreground service is running.

## Usage

### Touchpad

| Gesture | Action |
| --- | --- |
| Single-finger drag | Move the pointer |
| Single-finger tap | Left click |
| Tap twice in succession | Double click |
| Two-finger drag | Scroll |
| Two-finger tap | Right click |

### Keyboard

The text field sends free-form text as HID key sequences. The shortcut grid covers
copy, paste, cut, undo, redo, select all, save, find, close window, quit, hide, app
switcher, window switcher, Spotlight, input-source switch, lock screen, force quit,
screenshots, and line navigation. The dedicated **Return** button is placed below the
text field for rapid confirmation.

### Chinese input

HID keyboard reports cannot carry arbitrary Unicode text, so Chinese input relies on a
macOS input source:

1. On the Mac, open **System Settings → Keyboard → Input Sources → Edit**.
2. Add **Unicode Hex Input**.
3. Switch to that input source.
4. In Tether, enable **Unicode Hex mode** on the Keyboard tab.
5. Type the text and send. Each character takes roughly 0.2 seconds.

Characters outside the Basic Multilingual Plane (for example most emoji) are not
supported by this input source.

### Media keys

Media buttons send Consumer Control reports by default. If the Mac does not respond,
enable **Media keys use F-keys** in Settings, which sends F10/F11/F12/F14 instead.

### Pointer calibration

Open **Settings → Pointer calibration**. The wizard moves the pointer by a fixed
40 pixels in each of four directions and asks which direction the pointer actually
moved. When a mismatch is detected, the corresponding axis switch is applied
automatically and the test is repeated to confirm the correction. If automatic
correction does not converge after two attempts, the switches can be adjusted manually.

## Configuration

| Setting | Range / default | Description |
| --- | --- | --- |
| Pointer gain | 0.2×–8×, default 1.6× | Base multiplier. The slider is exponential: fine control at the low end, up to 8× at the high end |
| Pointer acceleration | 0–2, default 1.0 | Velocity-dependent gain. Movement below 500 px/s is unaccelerated; above 2000 px/s the gain reaches `1 + acceleration` |
| Scroll speed | 0.3–3.0, default 1.0 | Scroll distance per unit of finger movement |
| Invert scroll | off | Reverses the scroll direction |
| Swap X/Y axes | off | For devices that report a transposed coordinate system |
| Invert X / Y axis | off | For inverted horizontal or vertical movement |
| Keep connection while locked | on | Runs a foreground service and holds a partial wake lock while connected |
| Keep screen on | off | Prevents the phone from sleeping during use |
| Reconnect on launch | on | Attempts one reconnection on cold start only; manual disconnects are never restored |
| Unicode Hex mode | off | Enables Chinese input through the macOS Unicode Hex Input source |
| Media keys use F-keys | off | Compatibility fallback for media buttons |

## Architecture

```
lib/
├─ main.dart                 Application entry, providers, theme, localization
├─ core/
│  ├─ pointer_engine.dart    16 ms throttling, sub-pixel accumulation, clicks, scrolling
│  ├─ hid_channel.dart       MethodChannel / EventChannel wrappers
│  ├─ keycodes.dart          HID usage tables, shortcut definitions, Unicode Hex encoding
│  ├─ sender.dart            Shortcut, media, and text dispatch
│  ├─ settings.dart          Persisted settings model
│  └─ app_log.dart           Bounded event log
├─ state/link_state.dart     Single source of truth for connection state
└─ ui/                       Theme, navigation shell, four pages, wizard, shared widgets

_native/                     Kotlin sources copied into the generated Android project
android/                     Android host project (HID controller, foreground service)
tool/patch_android.py        Idempotent post-generation patch for the Android project
```

### HID report descriptors

A single composite device exposes three report IDs:

| Report ID | Type | Payload |
| --- | --- | --- |
| 1 | Mouse (boot-compatible) | `buttons(1) x(1) y(1) wheel(1)`, relative, −127…127 |
| 2 | Keyboard | `modifiers(1) reserved(1) keys(6)` |
| 3 | Consumer control | `usage(2)`, little-endian, 0…1023 |

### Pointer pipeline

1. Touch events accumulate into `double` values; nothing is transmitted at this stage.
2. A 16 ms timer extracts the integer part and leaves the remainder in the accumulator,
   so slow movement is not truncated and fast movement is not rounded up.
3. Axis mapping (swap, invert) is applied before accumulation; clamping to ±127 is
   applied after extraction, and any excess is returned to the accumulator.
4. A single tick may emit up to three reports so that high gain values remain
   responsive without exceeding the 8-bit report range.
5. The accumulator is cleared on pointer release to prevent post-release drift.

### Connection lifecycle

The HID registration is owned by a foreground service rather than an activity, so it
survives screen lock and activity recreation. When the link drops, the application
re-registers with exponential backoff (0.8 s to 20 s, six attempts) and never calls
`unregisterApp`, because unregistering invalidates the SDP cache on the Mac and forces
a full re-pair. Manual disconnection is the only path that unregisters the application,
and it is protected by a flag that suppresses all automatic recovery.

## Development

**Toolchain**

- Flutter 3.35 or later (stable channel)
- JDK 17
- Android SDK with `compileSdk 36`

**Commands**

```bash
flutter pub get          # resolve dependencies
flutter analyze          # static analysis
flutter build apk --release
```

**Signing**

Release builds read signing material from `android/key.properties`, which is excluded
from version control:

```properties
storeFile=/absolute/path/to/tether-release.p12
storePassword=********
keyAlias=tether
keyPassword=********
storeType=PKCS12
```

If the file is absent, the release build falls back to the debug keystore. Such an APK
is intended for local verification only.

**Continuous integration**

`.github/workflows/build.yml` builds a release APK on every push to `main` and uploads
it as an artifact. Signing material is provided through repository secrets:
`TETHER_KEYSTORE_B64`, `TETHER_STORE_PASSWORD`, `TETHER_KEY_ALIAS`,
`TETHER_KEY_PASSWORD`.

## Troubleshooting

| Symptom | Resolution |
| --- | --- |
| The Mac does not list the device | Enable pairing mode in the app and confirm the system prompt was accepted; the phone must be discoverable, not scanning |
| Connection stalls at "Paired, not connected" | Remove the existing entry from the Mac Bluetooth list and pair again |
| Pointer does not move | Confirm the Devices tab reports a connection, then run the calibration wizard |
| Pointer moves in an unexpected direction | Run the calibration wizard; axis order and direction are corrected automatically |
| Media keys do nothing | Enable **Media keys use F-keys** in Settings |
| Chinese characters are not typed | Add and select the Unicode Hex Input source on the Mac, then enable Unicode Hex mode in the app |
| Connection drops after locking the screen | Keep **Keep connection while locked** enabled and allow notifications for the app |

## Localization

The interface ships in English and Simplified Chinese. Strings live in
`lib/l10n/app_en.arb` and `lib/l10n/app_zh.arb`; Dart bindings are generated by
`flutter gen-l10n` during `flutter pub get` and `flutter build`.

```bash
flutter gen-l10n    # regenerate lib/l10n/app_localizations*.dart
```

`app_en.arb` is the template: every key must exist there first. To add a language, drop a
new `app_<code>.arb` file in `lib/l10n` and add the locale to `supportedLocales` in
`lib/main.dart`. The foreground service notification follows the in-app language setting
as well.

## Contributing

Issues and pull requests are welcome. Please run `flutter analyze` before submitting and
keep changes scoped to a single concern. For behavioural changes, describe the affected
gesture, setting, or connection path in the pull request.

## License

Released under the [MIT License](LICENSE).

## Disclaimer

Tether is an independent project. It is not affiliated with, endorsed by, or sponsored
by Apple Inc. macOS is a trademark of Apple Inc. Bluetooth is a registered trademark of
the Bluetooth SIG.
