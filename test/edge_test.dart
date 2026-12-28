import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/data/month_report.dart';
import 'package:divide/report/report_pdf.dart';
import 'package:divide/util/month.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const december = Month(2026, 12);
const january = Month(2027, 1);

Finder label(String text) => find.bySemanticsLabel(text).hitTestable().last;

Future<void> visitTabs(WidgetTester tester) async {
  for (final tab in ['Report', 'Add', 'Divides', 'Settings', 'Home']) {
    await tester.tap(label(tab));
    await tester.pumpAndSettle();
  }
}

/// Opens Report and goes through its weeks, months and years, then its end.
Future<void> readReport(WidgetTester tester) async {
  await tester.tap(label('Report'));
  await tester.pumpAndSettle();
  for (final period in ['Weeks', 'Years', 'Months']) {
    await tester.tap(label(period));
    await tester.pumpAndSettle();
  }
  for (var i = 0; i < 12; i++) {
    await tester.drag(
      find.byType(CustomScrollView).hitTestable(),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
  }
}

void main() {
  setUpAll(loadFont);

  testWidgets('December ends and January begins in a new year', (tester) async {
    var now = DateTime(2026, 12, 31, 23, 50);
    final db = memoryDatabase();
    final store = AppStore(open: () => db, now: () => now);
    await store.load();
    await store.finishWelcome('Nimal', month: december, salary: 10000000);
    await store.addDivide(december, food);
    await store.addDivide(december, savings);
    await store.addEntry(
      EntryDetails(
        month: december,
        day: store.todayDay,
        cents: 5000,
        divide: store.record(december).divides.first.id,
      ),
    );
    await startApp(tester, store: store);
    expect(find.text('December 2026'), findsOneWidget);

    now = DateTime(2027, 1, 1, 0, 10);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
    expect(store.record(january).isEmpty, isTrue);
    expect(shortDay(DateTime(2026, 12, 31), store.todayDay), 'Yesterday');

    // The new year starts with the plan of the old one, not with its costs.
    expect(store.monthToCopy(january), december);
    await store.copyDivides(december, january);
    await store.saveSalary(january, 12000000);
    expect(store.record(january).spent, 0);
    expect(store.record(january).divided(), 2430000);
    expect(store.record(december).divided(), 2030000);

    // The late December cost still counts for December.
    await store.addEntry(
      EntryDetails(
        month: december,
        day: store.todayDay,
        cents: 700,
        divide: store.record(december).divides.first.id,
      ),
    );
    expect(store.record(december).spent, 5700);
    final report = MonthReport.of(store, january);
    expect(report.previous.month, december);
    expect(report.changes.first.title, 'Income up 20%');
    expect(weeksOf(store.record(december)).last.long, 'After December');
    await tester.pumpAndSettle();
    await visitTabs(tester);
    await readReport(tester);
    expect(find.text('January 2027'), findsWidgets);
    await tester.tap(label('Month before'));
    await tester.pumpAndSettle();
    expect(store.selected, december);
  });

  testWidgets('a month without any salary works everywhere', (tester) async {
    final store = await openStore();
    await store.addDivide(december, food);
    await store.addDivide(december, savings);
    for (final divide in store.record(december).divides) {
      await store.addEntry(
        EntryDetails(
          month: december,
          day: testDay,
          cents: 40000,
          divide: divide.id,
        ),
      );
    }
    final record = store.record(december);
    expect(record.total, 0);
    expect(record.remaining, -80000);
    expect(record.divides.last.cents, 0, reason: '20% of nothing');
    expect(record.overBy, 0);
    await startApp(tester, store: store);
    await visitTabs(tester);
    await readReport(tester);
    final pdf = await tester.runAsync(
      () => buildReportPdf(
        MonthReport.of(store, december),
        currency: 'Rs',
        today: testDay,
      ),
    );
    expect(pdf, isNotEmpty);
  });

  testWidgets('years of the largest amounts still add up and fit', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    const largest = 99999999999;
    final store = await openStore();
    for (var i = 0; i < 12; i++) {
      final month = const Month(2026, 1) + i;
      await store.saveSalary(month, largest);
      await store.addIncome(month, largest, 'Bonus');
      await store.addDivide(month, savings);
      await store.addDivide(month, food);
      await store.addEntry(
        EntryDetails(
          month: month,
          day: DateTime(2026, i + 1, 15),
          cents: largest,
          divide: store.record(month).divides.first.id,
        ),
      );
    }
    final report = MonthReport.of(store, december);
    expect(report.savedInAll, largest * 12);
    expect(report.record.divides.first.cents, 39999999999);
    expect(report.record.remaining, largest);
    await startApp(tester, store: store);
    await visitTabs(tester);
    await readReport(tester);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 2.0),
    (const Size(412, 915), 1.0),
    (const Size(800, 1280), 1.3),
  ]) {
    testWidgets('lock, reminder and backup fit ${size.width} at $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 28, bottom: 24)
        ..viewPadding = const FakeViewPadding(top: 28, bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final messenger = tester.binding.defaultBinaryMessenger;
      var right = false;
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.akashdealwis.divide/lock'),
        (call) async => switch (call.method) {
          'available' => true,
          'ask' => right,
          _ => null,
        },
      );
      final db = memoryDatabase();
      await db.saveSetting('name', 'Nimal');
      await db.saveSetting('lock', 'on');
      await db.saveSalary(december, 100, testDay);
      final store = AppStore(open: () => db, now: () => testDay);
      await store.load();
      final backup = await tester.runAsync(store.makeBackup);
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.akashdealwis.divide/backup'),
        (call) async => backup,
      );
      await startApp(tester, store: store);
      expect(find.text('DIVIDE is locked'), findsOneWidget);
      right = true;
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('Time for a backup'), findsOneWidget);
      await tester.ensureVisible(find.text('Back up'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back up'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Choose where to save'));
      Navigator.of(tester.element(find.text('Choose where to save'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(label('Settings'));
      await tester.pumpAndSettle();
      // Between the clock and the navigation bar.
      await Scrollable.ensureVisible(
        tester.element(find.text('Restore a backup')),
        alignment: 0.4,
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Restore a backup'));
        final sheet = find.text('Replace with the backup');
        for (var i = 0; i < 500 && sheet.evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Replace with the backup'));
    });
  }
}
