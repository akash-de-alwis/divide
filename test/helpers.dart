import 'dart:async';
import 'dart:io';

import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_look.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/main.dart';
import 'package:divide/update/app_updater.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Christmas 2026, so tests do not depend on the day they run.
final testDay = DateTime(2026, 12, 25, 10);

/// A fixed Rs 300.00.
const food = DivideDetails(
  name: 'Food',
  icon: DivideIcon.food,
  colour: DivideColour.green,
  kind: DivideKind.spending,
  fixedCents: 30000,
);

/// 20% of the income.
const savings = DivideDetails(
  name: 'Savings',
  icon: DivideIcon.savings,
  colour: DivideColour.blue,
  kind: DivideKind.savings,
  percentPoints: 2000,
);

/// The total of its sub-items.
const auto = DivideDetails(
  name: 'Transport',
  icon: DivideIcon.bus,
  colour: DivideColour.teal,
  kind: DivideKind.spending,
);

AppDatabase memoryDatabase() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

/// A store on an empty database that lives only during the test.
Future<AppStore> openStore({String? name = 'Nimal'}) async {
  final store = AppStore(open: memoryDatabase, now: () => testDay);
  await store.load();
  if (name != null) await store.finishWelcome(name);
  return store;
}

/// Starts the whole app, by default with the welcome screens finished.
Future<AppStore> startApp(
  WidgetTester tester, {
  AppStore? store,
  AppUpdater? updater,
}) async {
  store ??= await openStore();
  await tester.pumpWidget(
    DivideApp(store: store, updater: updater ?? FakeUpdater()),
  );
  await tester.pumpAndSettle();
  return store;
}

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
