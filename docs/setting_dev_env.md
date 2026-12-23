# Setting up the development environment

The following instructions outline how to set up your development environment for starting development on Lishogi Mobile.

If you get stuck during the installation process you can ask for help on [Discord](https://discord.gg/YFtpMGg3rR).

## Installing Flutter

This project uses the latest **Flutter stable** release. The minimum required version is defined in `pubspec.yaml`.

1. Follow [the flutter install guide](https://docs.flutter.dev/get-started/install).
   This project is meant to run on iOS and Android, so you need to follow the "Platform setup" section of that guide to
   install the iOS and/or Android platform.
   Make sure to install the latest Flutter stable release.

> [!WARNING]
> Installing on Linux using `snapd` might cause some [problems](https://github.com/lichess-org/mobile/issues/123) building stockfish.
> Installing flutter manually is a known workaround.

2. Ensure Flutter is correctly configured by running `flutter doctor`

Note that this application is not meant to be run on web platform.

### Flutter Version Management

If you want to use FVM to manage your Flutter versions effectively, please consult the [FVM (Flutter Version Management) guide](https://fvm.app/documentation/getting-started/installation) for comprehensive instructions on installing Flutter on your specific operating system.

This project is currently using FVM 3.x.

**Pro Tip:** Remember to prepend the 'flutter' prefix when using FVM commands, like this: `fvm flutter [command]`.

## dartshogi and shogiground

The app takes these two packages from the directories next to this one:

```bash
cd ..
git clone https://github.com/WandererXII/dartshogi
git clone https://github.com/WandererXII/flutter-shogiground
```

## Server

By default, the app talks to [lishogi.org](https://lishogi.org), the production server. Use one of these for development.

### Mock server

The simplest is the mock server of this repository, which plays games, serves puzzles, studies, tournaments and so on
from made up data. It needs nothing but Dart:

```bash
dart run tool/mock_server/main.dart
```

See [its README](../tool/mock_server/README.md).

### Local lishogi server

To run the real one, see the [lishogi repository](https://github.com/WandererXII/lishogi). You will also need to set up
its websocket server, [lila-ws](https://github.com/WandererXII/lila-ws).

## Setting up a device

### Real device

#### Android

To use a real device you will need to [enable developer options](https://developer.android.com/studio/debug/dev-options) on it and have [adb](https://developer.android.com/tools/adb) installed on your computer.

Once that done, you can [connect your device](https://developer.android.com/studio/run/device) either with USB or with Wi-Fi.

##### Connect with USB

Enable USB debugging and connect your phone with USB.

Run `adb devices` to check that your device is connected.

##### Connect with Wi-Fi

On your Android phone:

1. Connect your phone to the same wifi network as your host machine
2. In Developer Options, toggle Wireless Debugging to ON
3. Tap "Wireless Debugging" to enter its menu
4. Select **Pair device with pairing code**

On your computer:

1. Pair your phone with `adb pair [phone_ip_address]:[pair_port] [pairing_code]`.
2. Connect your phone with `adb connect [phone_ip_address]:[connection_port]`.
   Your phone IP address and connection port should be written on the wireless debugging menu.
3. Check that your device is connected with `adb devices`

### Emulators

#### iOS

Simply follow the instructions in the flutter guide to install Xcode and the iOS
simulator.

#### Android

##### Troubleshooting

- If Chrome crashes, it is likely you need to disable Vulkan in emulator settings:

  ```bash
  $ emulator -avd <YourAVD> -feature -Vulkan
  ```

  You can read more about this issue [here](https://issuetracker.google.com/issues/277651135).

- If you cannot access internet you can try launching the emulator with a DNS address:

  ```bash
  $ emulator -avd <YourAVD> -dns-server 1.1.1.1
  ```

  If you are on Linux it seems that the emulator will try to read `/etc/resolv.conf` to find DNS servers.
  You might want to check that your `/etc/resolv.conf` is configured properly rather than using the emulator `dns-server` flag first.
  If you use systemd-resolved, the recommended mode of handling `/etc/resolv.conf` is to symlink `/etc/resolv.conf` to `/run/systemd/resolve/stub-resolv.conf`.

- If you experience high lags or freezes, check the memory settings and be sure to enable hardware acceleration (`-gpu host`).

  Also disabling the snapshot storage may help:

  ```bash
  $ emulator -avd <YourAVD> -no-snapshot-load -no-snapstorage -no-snapshot -no-snapshot-save
  ```

- If you use Wayland, the emulator will not work. You can try to use Xwayland instead. The issue is tracked [here](https://issuetracker.google.com/issues/378421876).

## Code generation

This project uses code generation to generate data classes with [freezed](https://pub.dev/packages/freezed) among other things.

We don't commit generated code to the repository, so you need to run it before anything else otherwise the project won't
compile:

```bash
flutter pub get
dart run build_runner build
```

While developing you can use the watch command:

```bash
dart run build_runner watch
```

## Static analysis

Flutter comes with an `analyze` command to run static analysis. While developing you can run:

```bash
flutter analyze --watch
```

It will run analysis continuously, watching the filesystem for changes. It is important to always check for analysis errors.

## Run

Use the `flutter run` command to run the app on an emulator or a real device. If you need to change the server you can do it like so:

```bash
flutter run --dart-define=LISHOGI_HOST=example.org
```

The websocket hosts are given by the server (`/api/mobile/sockets`). Only pass
`--dart-define=LISHOGI_WS_HOST=...` to force one, such as a local development server.

> [!WARNING]
> Do not use any scheme (https:// or ws://) in url in host, since it's already handled by URI helper method

### iOS

#### When building from Xcode

Some plugins require a higher iOS version than Flutter's default. Flutter regenerates
`ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Package.swift` with its default iOS version on
every `flutter pub get`, and only raises it to the project's deployment target during `flutter run` or
`flutter build ios`. This file is generated and ignored by git, so there is nothing to commit.

If you build from Xcode after a `flutter pub get`, the build can fail with an error like:

```
The package product 'some-plugin' requires minimum platform version 16.0 for the iOS platform, but this
target supports 15.0 (in target 'FlutterGeneratedPluginSwiftPackage')
```

To fix it, run this command before building from Xcode:

```bash
flutter build ios --config-only --debug
```

Using `flutter run` instead of Xcode avoids the problem, since it raises the version on every launch.

### Android

#### When using a server on your computer

If you are working with a local server, you need to map some ports from the remote device to the local server.
Once your device is available, you can do this by running the following command (you can check if your device is available with `adb devices`):

```bash
adb reverse tcp:9663 tcp:9663
adb reverse tcp:9664 tcp:9664
```

This will allow the app to communicate with the local server. 9663 is for `http`
and 9664 is for `websocket`.

To run the application with the local server, you can use the following command:

```bash
flutter run \
  --dart-define=LISHOGI_HOST=localhost:9663 \
  --dart-define=LISHOGI_WS_HOST=localhost:9664
```

> [!NOTE]
> The ports above are the default ones of lishogi, if you have changed them, you
will need to adjust the commands accordingly.

### Logging

```bash
dart devtools
```

Then run the app with the `flutter run` command above, and a link to the logging page will be printed in the console.

## Device preview

The app has three designs: Android (Material), iOS 26+ (liquid glass) and iOS before 26. With
[device_preview](https://github.com/aloisdeniel/flutter_device_preview)
([pub.dev](https://pub.dev/packages/device_preview)), you can check all of them on any device or
emulator, without owning an iPhone. It runs the app inside a simulated device: screen size, safe
areas, orientation, target platform, locale, text scale, dark mode, accessibility settings...

If you don't own an iOS device, use it to test every change you submit, especially UI changes.

### Running the preview

Start the preview entry point (debug builds only):

```bash
flutter run -t lib/device_preview_main.dart
```

A tablet, or an emulator with a large screen, gives the most room for the simulated device.

Then open Flutter DevTools (press `v` in the terminal where `flutter run` is running) and select
the **device_preview** tab. The extension is enabled in `devtools_options.yaml`. From there, pick
a device to switch designs:

- **Any iPhone or iPad**: the iOS 26+ liquid glass design.
- **Lishogi iOS <26 (iPhone 16)** or **Lishogi iPadOS <26 (iPad 10th gen)**: the iOS design before
  26, with plain controls and opaque bars.
- **Any Android device**: the Android design.
- **Real device**: no simulation, the app looks as it does on the device it runs on.

The app's platform follows the selected device. You can also change it with the **Target
platform** setting of the same panel.

### Limitations

The preview changes how the app looks, not the OS it runs on. It does not replace testing on a
real device before a release:

- **Native features follow the real OS.** Push notifications, sounds, home screen widgets, Live
  Activities, quick actions and the app badge behave as on the device running the preview. iOS
  only features (widgets, Live Activities) can only be tested on an iPhone.
- **Fonts follow the real OS.** On an Android device, the iOS design is drawn with the Android
  system font instead of San Francisco, so text sizes and line breaks differ slightly.
- **Some glass effects render differently.** The app is scaled down to fit the simulated screen,
  which some liquid glass shaders don't account for: for instance, the blur under the status bar
  can have a hard bottom edge instead of fading out.
- **Performance is not representative**: the preview adds work to every frame, and runs in debug
  mode.
