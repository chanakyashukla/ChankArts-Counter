# ChankArts Counter Play Release Checklist

This app is prepared for Play Store publishing, but the final store submission
still needs a few owner-managed steps.

## 1. Release Signing

1. Copy `android/key.properties.example` to `android/key.properties`.
2. Create an upload keystore, or point to an existing one.
3. Fill in:
   - `storePassword`
   - `keyPassword`
   - `keyAlias`
   - `storeFile`
4. Keep the keystore and `key.properties` private.

Recommended location:
- `keystores/chankarts-counter-upload.jks`

Build command:
- `flutter build appbundle --release`

Output:
- `build/app/outputs/bundle/release/app-release.aab`

## 2. Versioning

Update the app version in `pubspec.yaml` before each store upload:
- `version: 1.0.0+1`

Use:
- `1.0.0` as the user-facing version
- `1` as the Android version code

Increment the build number for every Play upload.

## 3. Play Console Assets

Prepare these before submission:
- App name: `ChankArts Counter`
- Short description
- Full description
- App icon
- Feature graphic
- Phone screenshots
- Support email
- Privacy policy URL

## 4. AdMob / Policy Notes

This app includes Google Mobile Ads banner integration.

Before publishing:
- confirm the production app ID is correct
- confirm the production banner unit ID is correct
- complete Play Console Data safety
- complete Ads declaration in Play Console
- provide a privacy policy that covers AdMob usage

## 5. Local Validation

Run before release:
- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `flutter build appbundle --release`

## 6. Current Project State

Already prepared:
- Android package ID: `com.chankarts.counter`
- AdMob app ID wired in Android manifest
- Real Android banner unit wired for release builds
- Flutter configured for Java 17
- Release builds blocked unless a real keystore is configured

Still owner-managed:
- upload keystore creation
- privacy policy hosting
- Play Console listing text
- Play Console screenshots and graphics
- Data safety / ads disclosure
