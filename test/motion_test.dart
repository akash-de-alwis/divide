import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/theme/app_theme.dart';
import 'package:divide/util/month.dart';
import 'package:divide/widgets/animated_items.dart';
import 'package:divide/widgets/keypad.dart';
import 'package:divide/widgets/pressable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const december = Month(2026, 12);

/// Plays [milliseconds] at 100 frames per second, after a frame that starts it.
Future<void> play(WidgetTester tester, int milliseconds) async {
  await tester.pump();
  for (var i = 0; i < milliseconds; i += 10) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

void main() {
  setUpAll(loadFont);

  test('springs begin and end in place', () {
    for (final curve in [AppMotion.spring, AppMotion.bounce]) {
      expect(curve.transform(0), 0);
      expect(curve.transform(0.0001), closeTo(0, 0.001));
      expect(curve.transform(0.9999), closeTo(1, 0.001));
    }
    final path = [for (var i = 0; i <= 100; i++) i / 100];
    expect(path.map(AppMotion.spring.transform).every((v) => v <= 1), isTrue);
    expect(path.map(AppMotion.bounce.transform).any((v) => v > 1.02), isTrue);
  });

  testWidgets('screens, tabs and sheets are still within 350 ms', (
    tester,
  ) async {
    final store = await openStore();
    await store.saveSalary(december, 500000);
    await startApp(tester, store: store);
    for (final action in [
      () => tester.tap(find.bySemanticsLabel('Report')),
      () => tester.tap(find.bySemanticsLabel('Divides')),
      () => tester.tap(find.bySemanticsLabel('Home')),
      () => tester.tap(find.bySemanticsLabel('Month before').hitTestable()),
      () => tester.tap(find.text('Add cost').hitTestable()),
      () async => tester.state<NavigatorState>(find.byType(Navigator)).pop(),
      () => tester.tap(find.text('Add salary').hitTestable()),
    ]) {
      await action();
      await play(tester, 370);
      expect(tester.hasRunningAnimations, isFalse);
    }
  });

  testWidgets('with reduced motion everything is there at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final store = await startApp(tester);
    await tester.tap(find.text('Add salary'));
    await play(tester, 50);
    expect(tester.hasRunningAnimations, isFalse);
    // Pulled a little, the sheet goes back without a spring.
    final title = find.text('Salary');
    final top = tester.getTopLeft(title).dy;
    await tester.drag(title, const Offset(0, 60));
    await play(tester, 50);
    expect(tester.getTopLeft(title).dy, top);
    expect(tester.hasRunningAnimations, isFalse);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await play(tester, 50);

    await tester.tap(find.bySemanticsLabel('Month after').hitTestable());
    await play(tester, 50);
    expect(store.selected, const Month(2027, 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('a sheet', () {
    Future<Finder> open(WidgetTester tester) async {
      await startApp(tester);
      await tester.tap(find.text('Add salary'));
      await tester.pumpAndSettle();
      return find.text('Salary');
    }

    testWidgets('follows the finger and springs back', (tester) async {
      final title = await open(tester);
      final top = tester.getTopLeft(title).dy;
      final finger = await tester.startGesture(tester.getCenter(title));
      await finger.moveBy(const Offset(0, 30));
      await finger.moveBy(const Offset(0, 50));
      await tester.pump();
      final pulled = tester.getTopLeft(title).dy - top;
      expect(pulled, inInclusiveRange(50, 80));
      await finger.moveBy(const Offset(0, -20));
      await tester.pump();
      expect(tester.getTopLeft(title).dy - top, closeTo(pulled - 20, 0.1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(title).dy, top);
    });

    testWidgets('closes when it is thrown or pulled down', (tester) async {
      var title = await open(tester);
      await tester.fling(title, const Offset(0, 150), 1500);
      await tester.pumpAndSettle();
      expect(title, findsNothing);

      await tester.tap(find.text('Add salary'));
      await tester.pumpAndSettle();
      title = find.text('Salary');
      await tester.timedDrag(
        title,
        const Offset(0, 350),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(title, findsNothing);
    });

    testWidgets('scrolls first when its content is long', (tester) async {
      tester.view.physicalSize = const Size(360, 420);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final title = await open(tester);
      final top = tester.getTopLeft(title).dy;
      final save = find.text('Save salary');
      final middle = tester.getCenter(find.byType(AmountKeypad)).dx;
      Future<void> drag(double distance) async {
        await tester.timedDragFrom(
          Offset(middle, 200),
          Offset(0, distance),
          const Duration(seconds: 2),
        );
        await tester.pumpAndSettle();
      }

      await drag(-150);
      expect(tester.getTopLeft(title).dy, lessThan(top - 100));
      await drag(100);
      expect(save, findsOneWidget);
      await drag(200);
      // It reached the top, and the rest was too short to close it.
      if (title.evaluate().isNotEmpty) {
        expect(tester.getTopLeft(title).dy, top);
        await tester.flingFrom(Offset(middle, 200), const Offset(0, 150), 1500);
        await tester.pumpAndSettle();
      }
      expect(title, findsNothing);
    });
  });

  testWidgets('taps work while a screen or month is still moving', (
    tester,
  ) async {
    await startApp(tester);
    await tester.tap(find.bySemanticsLabel('Month before'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('Add cost').hitTestable().last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // The new screen has only just begun to stand still.
    await tester.tap(find.widgetWithText(Pressable, '7').hitTestable());
    await tester.pumpAndSettle();
    expect(find.textContaining('7'), findsWidgets);
    expect(find.text('Rs\u00A07'), findsOneWidget);

    // Going back, the screen below can be used at once.
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.bySemanticsLabel('Settings').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Screen speed').hitTestable(), findsOneWidget);
  });

  testWidgets('a removed entry closes smoothly and Undo opens it again', (
    tester,
  ) async {
    final store = await openStore();
    Future<int> add(String note) => store.addEntry(
      EntryDetails(month: december, day: testDay, cents: 100, note: note),
    );
    final first = await add('first');
    await add('second');
    await startApp(tester, store: store);
    final gone = store
        .record(december)
        .entries
        .firstWhere((entry) => entry.id == first);
    double height() => tester
        .getSize(find.byWidgetPredicate((widget) => widget is AnimatedItems))
        .height;
    final full = height();

    await store.deleteEntry(first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('first'), findsOneWidget);
    expect(height(), inExclusiveRange(full / 2, full));
    await tester.pumpAndSettle();
    expect(find.textContaining('first'), findsNothing);
    expect(height(), closeTo(full / 2, 2));

    await store.restoreEntry(gone);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(height(), inExclusiveRange(full / 2, full));
    await tester.pumpAndSettle();
    expect(height(), full);
  });

  testWidgets('hidden screens wait, then show what changed', (tester) async {
    final store = await openStore();
    var builds = 0;
    var dataBuilds = 0;
    Widget app({required bool active}) => Directionality(
      textDirection: TextDirection.ltr,
      child: StoreScope(
        store: store,
        active: active,
        child: Column(
          children: [
            Builder(
              builder: (context) {
                builds++;
                return Text(context.store.selected.label);
              },
            ),
            Builder(
              builder: (context) {
                dataBuilds++;
                return Text(context.money(5));
              },
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(app(active: true));
    store.select(const Month(2026, 11));
    await tester.pump();
    expect(find.text('November 2026'), findsOneWidget);
    // Amounts do not depend on the selected month.
    expect((builds, dataBuilds), (2, 1));

    await tester.pumpWidget(app(active: false));
    final before = builds;
    store.select(const Month(2026, 10));
    await store.saveCurrency('€');
    await tester.pump();
    expect(builds, before);
    await tester.pumpWidget(app(active: true));
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('€0.05'), findsOneWidget);
  });

  testWidgets('a key answers a quick tap with a press and a light buzz', (
    tester,
  ) async {
    final buzzes = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') buzzes.add(call.arguments);
        return null;
      },
    );
    await startApp(tester);
    await tester.tap(find.text('Add cost'));
    await tester.pumpAndSettle();
    final key = find.widgetWithText(Pressable, '5').hitTestable();
    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(of: key, matching: find.byType(ScaleTransition)),
        )
        .scale
        .value;
    await tester.tap(key);
    expect(buzzes, ['HapticFeedbackType.lightImpact']);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(scale(), lessThan(0.95));
    await tester.pumpAndSettle();
    expect(scale(), 1);
  });

  testWidgets('the back swipe moves the screen with the finger', (
    tester,
  ) async {
    await startApp(tester);
    await tester.tap(find.text('Add cost'));
    await tester.pumpAndSettle();
    Future<void> send(String method, [double? progress]) =>
        tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/backgesture',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(
              method,
              progress == null
                  ? null
                  : {
                      'touchOffset': [5.0, 300.0],
                      'progress': progress,
                      'swipeEdge': 0,
                    },
            ),
          ),
          (_) {},
        );
    final button = find.bySemanticsLabel('Back');
    final left = tester.getTopLeft(button).dx;
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;

    await send('startBackGesture', 0);
    await send('updateBackGestureProgress', 0.5);
    await tester.pump();
    expect(tester.getTopLeft(button).dx - left, closeTo(width * 0.3, 1));
    await send('cancelBackGesture');
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(button).dx, left);

    await send('startBackGesture', 0);
    await send('updateBackGestureProgress', 0.5);
    await send('commitBackGesture');
    await tester.pump();
    // It goes on from the finger, without a jump.
    expect(tester.getTopLeft(button).dx - left, closeTo(width * 0.3, 1));
    await tester.pumpAndSettle();
    expect(button, findsNothing);
    expect(find.text('Money remaining').hitTestable(), findsOneWidget);
  });

  testWidgets('Settings follows the speed Android reports', (tester) async {
    await startApp(tester);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    Future<void> report(double now) =>
        tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'com.akashdealwis.divide/screen',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('changed', {'now': now, 'highest': 120.00001}),
          ),
          (_) {},
        );
    await report(119.88);
    await tester.pump();
    expect(find.text('120 Hz'), findsOneWidget);
    expect(find.text('The fastest your phone offers'), findsOneWidget);
    await report(60);
    await tester.pump();
    expect(find.text('60 Hz'), findsOneWidget);
    expect(find.text('Your phone can do 120 Hz'), findsOneWidget);
  });
}
