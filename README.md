# ChankArts Counter

ChankArts Counter is a lightweight Flutter tap counter with a neon-styled UI,
7-digit formatting, capped counting, reset confirmation, and AdMob banner support.

## Overview

This app was built as a compact cross-platform test project for ChankArts Digital
Labs and VividMind Softwares. It is optimized for lightweight Android-focused
development while still keeping the Flutter structure clean enough for future iOS
work.

## Features

- 7-digit counter display with leading zeroes
- Maximum count cap at `9,999,999`
- Tap-anywhere increment flow
- Reset confirmation dialog
- Session stats view
- Theme switcher with amber and cyan modes
- Haptic feedback toggle
- AdMob banner integration with test ads in debug mode

## Project Structure

- `lib/main.dart`
  Main app entry point, UI, counter logic, ad slot, theme handling, and settings.
- `android/app/build.gradle.kts`
  Android package config, Java 17 setup, and release-signing configuration.
- `android/app/src/main/AndroidManifest.xml`
  Android app label, launcher config, and AdMob app ID metadata.
- `test/widget_test.dart`
  Widget test covering counter increment, tabs, and reset flow.
- `PLAY_RELEASE.md`
  Play Store checklist and publishing notes.

## Build Notes

- Package ID: `com.chankarts.counter`
- Flutter uses Java 17
- Release builds expect a real upload keystore
- Android Play artifact output is:
  `build/app/outputs/bundle/release/app-release.aab`

## Local Development

Common commands:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build appbundle --release
```

## Release Notes

Android release builds now expect a real upload keystore instead of the default
debug key.

1. Copy `android/key.properties.example` to `android/key.properties`.
2. Create or place your upload keystore outside version control, for example:
   `keystores/chankarts-counter-upload.jks`
3. Update `android/key.properties` with the real passwords, alias, and file path.
4. Build the Play-ready artifact:
   `flutter build appbundle --release`

See `PLAY_RELEASE.md` for the full store checklist.
