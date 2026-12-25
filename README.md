# DIVIDE

An Android app that tracks how a monthly salary is divided and spent.

Version 0.1.0 is a design preview. It shows sample data and does not save anything yet.

## Install

Download the `.apk` file from the [latest release](https://github.com/akash-de-alwis/divide/releases/latest) on an Android phone (Android 7 or newer) and open it.

## Publish a new version

1. Change `version` in `pubspec.yaml` and `lib/app_version.dart`. The build number is major × 10000 + minor × 100 + patch, so 0.2.0 is `0.2.0+200`.
2. Commit, then push a matching tag such as `v0.2.0`. GitHub Actions tests, builds, signs and publishes the APK.

## Font

Plus Jakarta Sans, under the [SIL Open Font License](assets/fonts/OFL.txt).
