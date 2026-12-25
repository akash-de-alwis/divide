import 'dart:async';
import 'dart:io';

import 'package:divide/update/app_updater.dart';
import 'package:flutter/services.dart';

Future<void> loadFont() async {
  final bytes = File('assets/fonts/PlusJakartaSans.ttf').readAsBytesSync();
  final loader = FontLoader('PlusJakartaSans')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

/// Stands in for GitHub and Android. By default there is no update.
class FakeUpdater implements AppUpdater {
  AppUpdate? daily;
  AppUpdate? latest;
  UpdateException? checkProblem;
  bool allowed = true;
  bool allowWhenAsked = true;
  bool forgotten = false;
  int installs = 0;
  DownloadHandle? handle;
  void Function(int received)? progress;
  // Late, so they belong to the test's own clock.
  late Completer<File> downloading = Completer();
  late Completer<void> installing = Completer();

  @override
  Future<AppUpdate?> checkOncePerDay() async => daily;

  @override
  Future<AppUpdate?> check() async {
    if (checkProblem case final problem?) throw problem;
    return latest;
  }

  @override
  Future<void> cleanUp() async {}

  @override
  Future<void> forgetLastCheck() async => forgotten = true;

  @override
  Future<bool> canInstall() async => allowed;

  @override
  Future<bool> askToAllowInstalls() async => allowed = allowWhenAsked;

  @override
  Future<File> download(
    AppUpdate update, {
    required DownloadHandle handle,
    required void Function(int received) onProgress,
  }) {
    this.handle = handle;
    progress = onProgress;
    return downloading.future;
  }

  @override
  Future<void> install(File apk) {
    installs++;
    return installing.future;
  }
}
