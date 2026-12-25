import 'dart:async';

import 'package:divide/data/app_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFont);

  const channel = MethodChannel('com.akashdealwis.divide/lock');
  late bool available;
  late Completer<bool> answer;
  late List<String> asked;
  late DateTime now;
  bool? hidden;

  Future<AppStore> start(WidgetTester tester, {bool on = true}) async {
    now = testDay;
    available = true;
    answer = Completer();
    asked = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      switch (call.method) {
        case 'available':
          return available;
        case 'hideInRecents':
          hidden = call.arguments as bool;
          return null;
        default:
          asked.add(call.arguments as String);
          return answer.future;
      }
    });
    final db = memoryDatabase();
    final store = AppStore(open: () => db, now: () => now);
    await store.load();
    await store.finishWelcome('Nimal');
    await store.saveLock(on: on);
    return startApp(tester, store: store);
  }

  Future<void> reply(WidgetTester tester, {required bool right}) async {
    answer.complete(right);
    await tester.pumpAndSettle();
    answer = Completer();
  }

  Future<void> leave(WidgetTester tester, Duration time) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    now = now.add(time);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  final cover = find.text('DIVIDE is locked');

  testWidgets('starts locked and opens with the right answer', (tester) async {
    await start(tester);
    expect(cover, findsOneWidget);
    expect(hidden, isTrue);
    expect(asked, ['Unlock DIVIDE']);
    // Nothing behind it can be tapped, read aloud or closed.
    expect(find.text('Add salary').hitTestable(), findsNothing);
    expect(find.bySemanticsLabel('Add salary'), findsNothing);
    await tester.binding.handlePopRoute();
    await reply(tester, right: false);
    expect(cover, findsOneWidget);
    expect(asked, hasLength(1), reason: 'it does not ask in a loop');
    await tester.tap(find.text('Unlock'));
    await tester.pump();
    await reply(tester, right: true);
    expect(cover, findsNothing);
    expect(find.text('Add salary').hitTestable(), findsOneWidget);
  });

  testWidgets('locks after a while away, not after a moment', (tester) async {
    await start(tester);
    await reply(tester, right: true);
    await leave(tester, const Duration(seconds: 50));
    expect(cover, findsNothing);
    await leave(tester, const Duration(minutes: 2));
    expect(cover, findsOneWidget);
    expect(asked, hasLength(2));
    await reply(tester, right: true);
    // Setting the clock back does not help.
    await leave(tester, const Duration(days: -1));
    expect(cover, findsOneWidget);
    await reply(tester, right: true);
  });

  testWidgets('does not shut out an owner without a phone lock', (
    tester,
  ) async {
    await start(tester);
    await reply(tester, right: true);
    available = false;
    await leave(tester, const Duration(hours: 1));
    expect(cover, findsNothing);
  });

  testWidgets('is switched only with the fingerprint or PIN', (tester) async {
    final store = await start(tester, on: false);
    expect(cover, findsNothing);
    await leave(tester, const Duration(hours: 1));
    expect(cover, findsNothing);
    await tester.tap(find.bySemanticsLabel('Settings').hitTestable().last);
    await tester.pumpAndSettle();
    Future<void> toggle() async {
      await tester.ensureVisible(find.text('App lock'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('App lock'));
      await tester.pump();
    }

    available = false;
    await toggle();
    await tester.pumpAndSettle();
    expect(find.textContaining('Set a fingerprint or PIN'), findsOneWidget);
    available = true;
    await toggle();
    await reply(tester, right: false);
    expect(store.lockOn, isFalse);
    await toggle();
    await reply(tester, right: true);
    expect(store.lockOn, isTrue);
    expect(hidden, isTrue);
    expect(cover, findsNothing);
    await toggle();
    await reply(tester, right: true);
    expect(store.lockOn, isFalse);
  });
}
