# DIVIDE

An Android app that tracks how a monthly salary is divided and spent.

It saves the salary and extra income of each month in a database on the phone. The salary can be divided into parts such as Food and Transport, with a built-in calculator, and spending is recorded against those parts. Every month has a full report, everything can be backed up to a file, and the app can be locked with the phone's fingerprint or PIN.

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
