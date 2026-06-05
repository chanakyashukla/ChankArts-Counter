# ChankArts Counter

ChankArts Counter is a lightweight Flutter tap counter with a neon-styled UI,
7-digit formatting, capped counting, reset confirmation, and AdMob banner support.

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
