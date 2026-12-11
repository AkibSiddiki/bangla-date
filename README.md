# Bangla Date

A minimal, single-screen Android app that displays today's Bengali calendar date using the revised Bangladesh calendar (Bangla Academy 2019 revision), built to implement and test **direct GitHub Releases self-updating and mandatory force-updates** without relying on Google Play Store APIs.

## Purpose

- **Minimal Bangla Date Display:** Shows today's revised Bangladesh Bangla date (e.g., `২৬ অগ্রহায়ণ ১৪৩৩`) centered in a frosted-glass card over an animated ambient Light/Dark UI, with the installed app version (`vX.Y.Z`) at the bottom for easy verification.
- **Self-Hosted App Distribution & Force Update:** On launch, the app checks the public GitHub Releases API (`https://api.github.com/repos/AkibSiddiki/bangla-date/releases/latest`). If a newer semantic version exists, a non-dismissible modal blocks usage until the user downloads the `.apk` with live progress, grants `REQUEST_INSTALL_PACKAGES` if needed, and installs the update via Android's `FileProvider`.
- **Consistent Release Signing:** Uses a dedicated release keystore (`android/key.properties` + `android/app/upload-keystore.jks`, gitignored) so every new release APK shares the same signature and overwrites previous versions cleanly in place.

## Building a New Release

1. Update the version in `pubspec.yaml` (e.g., `version: 1.0.2+3`).
2. Build the signed release APK:
   ```powershell
   flutter build apk --release
   ```
   This outputs `build/app/outputs/flutter-apk/bangla-date-v<versionName>.apk`.
3. Create a new GitHub Release with the matching tag (e.g., `v1.0.2`) and attach the generated `.apk` file.

## Running Tests

```powershell
flutter analyze
flutter test
```
