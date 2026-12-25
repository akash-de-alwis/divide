# DIVIDE

An Android app that tracks how a monthly salary is divided and spent.

The current version is a design preview. It shows sample data and does not save anything yet.

## Install

Download the `.apk` file from the [latest release](https://github.com/akash-de-alwis/divide/releases/latest) on an Android phone (Android 7 or newer) and open it. After that, the app offers new versions itself.

## Publish a new version

Commit all other work on `main`, then run:

```
dart run tool/release.dart 0.3.0 "First change" "Second change"
```

GitHub Actions tests, builds, signs and publishes the APK. Past changes are in [CHANGELOG.md](CHANGELOG.md).

## Font

Plus Jakarta Sans, under the [SIL Open Font License](assets/fonts/OFL.txt).
