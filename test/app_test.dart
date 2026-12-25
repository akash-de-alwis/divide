import 'dart:io';

import 'package:divide/app_version.dart';
import 'package:divide/main.dart';
import 'package:divide/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> loadFont() async {
  final bytes = File('assets/fonts/PlusJakartaSans.ttf').readAsBytesSync();
  final loader = FontLoader('PlusJakartaSans')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.bySemanticsLabel(label).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFont);

  test('the version in the app matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('\nversion: $appVersion+'));
  });

  // Layout overflows fail a widget test, so this covers small and large phones.
  for (final (size, textScale) in [
    (const Size(320, 640), 1.3),
    (const Size(360, 740), 1.0),
    (const Size(412, 915), 1.3),
  ]) {
    testWidgets('every tab fits a ${size.width}x${size.height} phone', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 28, bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(const DivideApp());
      await tester.pumpAndSettle();
      for (final tab in ['Report', 'Add', 'Divides', 'Settings', 'Home']) {
        await openTab(tester, tab);
      }
      await tester.tap(find.text('Salary').first);
      await tester.pumpAndSettle();
      expect(find.text('Save salary'), findsOneWidget);
    });
  }

  testWidgets('typing on the keypad shows the amount', (tester) async {
    await tester.pumpWidget(const DivideApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'Add');
    for (final key in ['1', '2', '5', '0']) {
      await tester.tap(find.widgetWithText(GestureDetector, key));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text(r'$1,250'), findsOneWidget);
  });

  testWidgets('chart bars stand on the same line, sized by amount', (
    tester,
  ) async {
    await tester.pumpWidget(const DivideApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'Report');
    Rect bar(String month, Color color) =>
        tester.getRect(find.byKey(ValueKey((month, color))));
    final salary = bar('Dec', AppColors.accent);
    final spent = bar('Dec', AppColors.ink);
    expect(spent.bottom, closeTo(salary.bottom, 0.01));
    expect(bar('Mar', AppColors.accent).bottom, closeTo(salary.bottom, 0.01));
    expect(spent.height / salary.height, closeTo(398697 / 485000, 0.001));
  });

  testWidgets('the phone back button returns to Home', (tester) async {
    await tester.pumpWidget(const DivideApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'Settings');
    expect(find.text('Left to spend').hitTestable(), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Left to spend').hitTestable(), findsOneWidget);
  });
}
