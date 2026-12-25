import 'dart:io';

import 'package:divide/app_version.dart';
import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_look.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/screens/log_row.dart';
import 'package:divide/theme/app_theme.dart';
import 'package:divide/util/month.dart';
import 'package:divide/widgets/pressable.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const november = Month(2026, 11);
const december = Month(2026, 12);

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text).hitTestable().last;
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Taps a divide in the quick row of Home, not an entry with the same name.
Future<void> tapQuick(WidgetTester tester, String divide) async {
  await tester.tap(find.text(divide).hitTestable().first);
  await tester.pumpAndSettle();
}

Future<void> tapLabel(WidgetTester tester, String label) async {
  await tester.tap(find.bySemanticsLabel(label).hitTestable().last);
  await tester.pumpAndSettle();
}

Future<void> typeAmount(WidgetTester tester, String keys) async {
  for (final key in keys.split('')) {
    await tester.tap(find.widgetWithText(Pressable, key).hitTestable());
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Scrolls the open report down to [finder]. Cards are only built once they
/// come near.
Future<void> showInReport(WidgetTester tester, Finder finder) async {
  final list = find.byType(CustomScrollView).hitTestable();
  for (var i = 0; finder.evaluate().isEmpty && i < 30; i++) {
    await tester.drag(list, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.3);
  await tester.pumpAndSettle();
}

/// Text as shown, where the symbol is followed by an unbreakable space.
Finder money(String text) => find.text(text.replaceAll('Rs ', 'Rs\u00A0'));

void usePhone(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 28, bottom: 24);
  tester.view.viewPadding = const FakeViewPadding(top: 28, bottom: 24);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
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
    final name = '${size.width}x${size.height}';

    testWidgets('every tab and sheet fits a $name phone', (tester) async {
      usePhone(tester, size, textScale);
      final store = await openStore();
      await store.saveName('A very long name that goes on');
      await startApp(tester, store: store);
      Future<void> visitTabs() async {
        for (final tab in ['Report', 'Add', 'Divides', 'Settings', 'Home']) {
          await tapLabel(tester, tab);
        }
      }

      await visitTabs();
      // The largest amount that can be typed.
      await store.saveSalary(const Month(2026, 9), 99999999999);
      await store.addIncome(
        const Month(2026, 9),
        99999999999,
        'A note that is as long as the app allows a note to be, 60 c',
      );
      for (final amount in [99999999999, 250000000000]) {
        await store.addDivide(
          const Month(2026, 9),
          DivideDetails(
            name: 'A long name for a divide, 30 c',
            icon: DivideIcon.bus,
            colour: DivideColour.blue,
            kind: DivideKind.spending,
            fixedCents: amount,
          ),
        );
      }
      final big = store.record(const Month(2026, 9)).divides.first;
      await store.addSubItem(big.id, big.name, 99999999999);
      await store.addSubItem(big.id, big.name, 99999999999);
      await tester.pumpAndSettle();
      await visitTabs();
      await tapText(tester, 'Edit salary');
      expect(find.text('Save salary'), findsOneWidget);
      await tapText(tester, 'September 2026');
      expect(find.text('Choose a month'), findsOneWidget);
      await tapText(tester, 'Nov');
      Navigator.of(tester.element(find.text('Save salary'))).pop();
      await tester.pumpAndSettle();
      await tapLabel(tester, 'Report');
      for (final period in ['Weeks', 'Months', 'Years']) {
        await tapLabel(tester, period);
      }

      await tapLabel(tester, 'Divides');
      await tapLabel(tester, 'New divide');
      await tapText(tester, 'Percentage');
      await tapLabel(tester, 'Choose icon and colour');
      expect(find.text('Icon and colour'), findsOneWidget);
      Navigator.of(tester.element(find.text('Icon and colour'))).pop();
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Percentage'))).pop();
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(CustomScrollView).hitTestable(),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      await tapText(tester, big.name);
      expect(find.text('Sub-items'), findsOneWidget);
      await tapText(tester, 'Add sub-item');
      expect(find.text('New sub-item in ${big.name}'), findsOneWidget);
      Navigator.of(tester.element(find.text('New sub-item in ${big.name}')))
          .pop();
      await tester.pumpAndSettle();
      await tapLabel(tester, 'Back');
      await tapLabel(tester, 'Home');
      await tapLabel(tester, 'Calculator');
      await typeAmount(tester, '999999999×9999+999999999');
      await tapText(tester, '% of salary');
      await tester.longPress(find.bySemanticsLabel('Delete last digit'));
      await typeAmount(tester, '999999999');
      await tapText(tester, 'Split equally');
      await tapText(tester, 'Clear');
      await tapText(tester, 'Select all');
      await tester.ensureVisible(find.text('Split between 2 sub-items'));
      await tapText(tester, 'Split between 2 sub-items');
      await tapLabel(tester, 'Back');
      await tapText(tester, 'Edit salary');
      await tapLabel(tester, 'Calculator');
      expect(find.text('Use this amount').hitTestable(), findsOneWidget);
      await tapLabel(tester, 'Back');
      Navigator.of(tester.element(find.text('Save salary'))).pop();
      await tester.pumpAndSettle();
      // Every state of the cost screen, in the tab and on its own.
      await store.addDivide(const Month(2026, 9), savings);
      final [wide, _, bank] = store.record(const Month(2026, 9)).divides;
      for (final (divide, item) in [
        (wide.id, wide.items.first.id),
        (bank.id, null),
        (null, null),
      ]) {
        for (var i = 0; i < 2; i++) {
          await store.addEntry(
            EntryDetails(
              month: const Month(2026, 9),
              day: DateTime(2025, 9, 30),
              cents: 99999999999,
              divide: divide,
              item: item,
              note:
                  'A note that is as long as the app allows a note to be, 60 c',
            ),
          );
        }
      }
      await tester.pumpAndSettle();
      // An Auto divide with and without amounts.
      const october = Month(2026, 10);
      await store.addDivide(october, auto);
      final open = store.record(october).divides.single.id;
      store.select(october);
      await tester.pumpAndSettle();
      await visitTabs();
      await store.addSubItem(open, big.name, null);
      await store.addSubItem(open, big.name, 99999999999);
      await store.addEntry(
        EntryDetails(
          month: october,
          day: testDay,
          cents: 99999999999,
          divide: open,
          item: store.record(october).divides.single.items.first.id,
        ),
      );
      await tester.pumpAndSettle();
      await tapLabel(tester, 'Divides');
      await tester.drag(
        find.byType(CustomScrollView).hitTestable(),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tapText(tester, auto.name);
      expect(find.text('No amount set'), findsOneWidget);
      await tapLabel(tester, 'Edit divide');
      expect(find.text('Auto: total of sub-items'), findsOneWidget);
      Navigator.of(tester.element(find.text('Edit divide'))).pop();
      await tester.pumpAndSettle();
      await tapLabel(tester, 'Back');
      await visitTabs();
      // The report with everything in it, and every divide opened.
      await store.saveSalary(const Month(2026, 8), 1);
      store.select(const Month(2026, 9));
      await tapLabel(tester, 'Report');
      await tapLabel(tester, 'Weeks');
      await showInReport(tester, find.text('Planned and spent'));
      final arrows = find.byIcon(Icons.expand_more_rounded);
      expect(arrows, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        await Scrollable.ensureVisible(
          tester.element(arrows.at(i)),
          alignment: 0.4,
        );
        await tester.pumpAndSettle();
        await tester.tap(arrows.at(i));
        await tester.pumpAndSettle();
      }
      expect(find.text('Without a sub-item'), findsNothing);
      // The cards below it.
      await showInReport(tester, find.text('Share as PDF'));
      await tapLabel(tester, 'Add');
      await tester.ensureVisible(find.text('No divide').last);
      await tester.pumpAndSettle();
      await tapText(tester, 'No divide');
      await typeAmount(tester, '999999999.99');
      await tapText(tester, 'Today, for Sep');
      expect(find.text('When was it?'), findsOneWidget);
      await tapText(tester, 'Yesterday');
      await tapText(tester, 'Extra income');
      await tapLabel(tester, 'Home');
      // Above the navigation bar.
      await Scrollable.ensureVisible(
        tester.element(find.text('See all')),
        alignment: 0.3,
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'See all');
      await tapText(tester, 'All divides');
      await tapText(tester, 'Savings');
      expect(find.textContaining('Put in •'), findsWidgets);
      await tester.tap(find.textContaining('Put in •').first);
      await tester.pumpAndSettle();
      expect(find.text('Take out').hitTestable(), findsOneWidget);
      await tapLabel(tester, 'Back');
      await tapLabel(tester, 'Back');

      await tapLabel(tester, 'Divides');
      // The empty month offers the copy.
      await store.addDivide(const Month(2026, 11), food);
      store.select(december);
      await tester.pumpAndSettle();
      expect(find.text('Copy from November 2026'), findsOneWidget);
    });

    testWidgets('the welcome screens fit a $name phone', (tester) async {
      usePhone(tester, size, textScale);
      final store = await startApp(tester, store: await openStore(name: null));
      await tapText(tester, 'Start');
      tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Nimal');
      await tester.pumpAndSettle();
      await tapText(tester, 'Continue');
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('I will add it later'));
      await tapText(tester, 'I will add it later');
      expect(store.name, 'Nimal');
      expect(find.text('Add salary'), findsOneWidget);
    });
  }

  testWidgets('the welcome saves the name and salary for the chosen month', (
    tester,
  ) async {
    final store = await startApp(tester, store: await openStore(name: null));
    await tapText(tester, 'Start');
    await tester.enterText(find.byType(TextField), ' Nimal ');
    await tester.pumpAndSettle();
    await tapText(tester, 'Continue');
    await tapLabel(tester, 'Month before');
    await tester.ensureVisible(find.text('Save and open DIVIDE'));
    await typeAmount(tester, '150000');
    await tapText(tester, 'Save and open DIVIDE');
    expect(store.name, 'Nimal');
    expect(store.record(november).salary, 15000000);
    expect(store.record(december).salary, isNull);
    expect(find.text('November 2026'), findsOneWidget);
    expect(money('Rs 150,000.00'), findsWidgets);
  });

  testWidgets('back goes through the welcome screens', (tester) async {
    await startApp(tester, store: await openStore(name: null));
    await tapText(tester, 'Start');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Welcome to DIVIDE'), findsOneWidget);
  });

  testWidgets('a salary can be added, then edited', (tester) async {
    final store = await startApp(tester);
    await tapText(tester, 'Add salary');
    await typeAmount(tester, '1000.5');
    await tapText(tester, 'Save salary');
    expect(store.record(december).salary, 100050);
    expect(find.text('Add salary'), findsNothing);
    expect(money('Rs 1,000.50'), findsWidgets);

    await tapText(tester, 'Edit salary');
    await tapLabel(tester, 'Delete last digit');
    expect(money('Rs 1,000.5'), findsOneWidget);
    await tester.longPress(find.bySemanticsLabel('Delete last digit'));
    await tester.pumpAndSettle();
    await typeAmount(tester, '2000');
    expect(money('Replaces Rs 1,000.50'), findsOneWidget);
    await tapText(tester, 'Save salary');
    expect(store.record(december).total, 200000);
    expect(money('+Rs 2,000.00'), findsOneWidget);
  });

  testWidgets('screen readers can press the button inside a card', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await startApp(tester);
    expect(
      tester.getSemantics(find.text('Add salary')),
      isSemantics(label: 'Add salary', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('a typed salary moves with the chosen month', (tester) async {
    final store = await startApp(tester);
    await tapText(tester, 'Add salary');
    await typeAmount(tester, '900');
    await tapLabel(tester, 'Month after');
    await tapText(tester, 'Save salary');
    expect(store.record(const Month(2027, 1)).salary, 90000);
    expect(store.record(december).salary, isNull);
    expect(find.text('January 2027').hitTestable(), findsOneWidget);
  });

  testWidgets('removing asks for a second tap', (tester) async {
    final store = await openStore();
    await store.saveSalary(december, 100);
    await startApp(tester, store: store);
    await tapText(tester, 'Edit salary');
    await tester.ensureVisible(find.text('Remove this salary'));
    await tapText(tester, 'Remove this salary');
    expect(store.record(december).salary, 100);
    await tapText(tester, 'Tap again to remove');
    expect(store.record(december).salary, isNull);
    expect(find.text('Add salary'), findsOneWidget);
  });

  testWidgets('swiping, arrows and the list move between months', (
    tester,
  ) async {
    final store = await startApp(tester);
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(store.selected, november);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Nothing added for November 2026 yet.'), findsOneWidget);

    // Fast taps must all count, even while the page is still moving.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel('Month after').hitTestable());
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(store.selected, const Month(2027, 2));
    expect(find.text('Nothing added for February 2027 yet.'), findsOneWidget);

    await tapLabel(tester, 'Choose month');
    await tapLabel(tester, 'Year before');
    await tapText(tester, 'Mar');
    expect(store.selected, const Month(2026, 3));
    expect(find.text('Nothing added for March 2026 yet.'), findsOneWidget);
  });

  testWidgets('extra income is added, changed and removed', (tester) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await startApp(tester);
    await tapLabel(tester, 'Add');
    await tapText(tester, 'Extra income');
    await typeAmount(tester, '1250');
    expect(money('Rs 1,250'), findsOneWidget);
    await tapText(tester, 'Note');
    await tester.enterText(find.byType(TextField), 'Bonus');
    await tapText(tester, 'Use this note');
    await tapText(tester, 'Add extra income');
    expect(store.record(december).total, 125000);
    expect(find.text('Bonus').hitTestable(), findsOneWidget);

    await tapText(tester, 'Bonus');
    await typeAmount(tester, '0');
    await tapText(tester, 'Save changes');
    expect(store.record(december).total, 1250000);
    await tapText(tester, 'Bonus');
    await tester.ensureVisible(find.text('Remove this income'));
    await tapText(tester, 'Remove this income');
    expect(store.record(december).total, 0);
    await tapText(tester, 'Undo');
    expect(store.record(december).total, 1250000);
    expect(find.text('Bonus').hitTestable(), findsOneWidget);
  });

  testWidgets('a divide with sub-items is created, changed and removed', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 10000000);
    await startApp(tester, store: store);
    await tapLabel(tester, 'Divides');
    await tapText(tester, 'Create a divide');
    await tapText(tester, 'Fixed amount');
    await typeAmount(tester, '200');
    expect(find.text('Type a name first'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Transport');
    await tapLabel(tester, 'Choose icon and colour');
    await tapLabel(tester, 'Bus');
    await tapLabel(tester, 'Teal');
    await tapText(tester, 'Use this look');
    await tapText(tester, 'Percentage');
    // The last 0 would make 250%, so it is ignored.
    await typeAmount(tester, '250');
    expect(find.text('25%'), findsOneWidget);
    expect(money('Rs 25,000.00 • Rs 75,000.00 left to divide'), findsOneWidget);
    await tapText(tester, 'Create divide');
    final saved = store.record(december).divides.single;
    expect(saved.icon, DivideIcon.bus);
    expect(saved.colour, DivideColour.teal);
    expect(saved.cents, 2500000);
    expect(find.text('Spending • 25%'), findsOneWidget);

    await tapText(tester, 'Transport');
    for (final (name, amount) in [('Bus', '15000'), ('Tuk', '12000')]) {
      await tapText(tester, 'Add sub-item');
      await tester.enterText(find.byType(TextField), name);
      await typeAmount(tester, amount);
      await tapText(tester, 'Add sub-item');
    }
    expect(money('Sub-items: Rs 27,000.00 of Rs 25,000.00'), findsOneWidget);
    final warning = money(
      'The sub-items are Rs 2,000.00 more than Transport has.',
    );
    expect(warning, findsOneWidget);
    await tapText(tester, 'Tuk');
    await tester.ensureVisible(find.text('Remove this sub-item'));
    await tapText(tester, 'Remove this sub-item');
    await tapText(tester, 'Tap again to remove');
    expect(warning, findsNothing);
    expect(money('Rs 10,000.00 not given to a sub-item'), findsOneWidget);

    await tapLabel(tester, 'Edit divide');
    await tapText(tester, 'Savings');
    await tapText(tester, 'Fixed amount');
    await typeAmount(tester, '120000');
    expect(money('Rs 20,000.00 more than you have left'), findsOneWidget);
    await tapText(tester, 'Save changes');
    await tapLabel(tester, 'Back');
    expect(store.record(december).divided(DivideKind.savings), 12000000);
    expect(money('−Rs 20,000.00').hitTestable(), findsOneWidget);
    expect(
      find.textContaining('more than your income').hitTestable(),
      findsOneWidget,
    );
    await tapLabel(tester, 'Home');
    expect(
      find.textContaining('more than your income').hitTestable(),
      findsOneWidget,
    );

    await tapLabel(tester, 'Divides');
    await tapText(tester, 'Transport');
    await tapLabel(tester, 'Edit divide');
    await tester.ensureVisible(find.text('Remove this divide'));
    await tapText(tester, 'Remove this divide');
    await tapText(tester, 'Tap again to remove');
    expect(store.record(december).divides, isEmpty);
    expect(find.text('Divide your income').hitTestable(), findsOneWidget);
  });

  testWidgets('a new divide is Auto and follows its sub-items', (tester) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 10000000);
    await startApp(tester, store: store);
    DivideRecord divide() => store.record(december).divides.single;
    await tapLabel(tester, 'Divides');
    await tapText(tester, 'Create a divide');
    expect(find.text('Auto: total of sub-items'), findsOneWidget);
    expect(find.bySemanticsLabel('Delete last digit'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Transport');
    await tester.pumpAndSettle();
    await tapText(tester, 'Create divide');
    expect(divide().isAuto, isTrue);
    expect(find.text('Not set yet').hitTestable(), findsOneWidget);
    expect(find.text('Spending • Auto'), findsOneWidget);
    expect(store.record(december).unallocated, 10000000);

    await tapText(tester, 'Transport');
    await tapText(tester, 'Add sub-item');
    await tester.enterText(find.byType(TextField), 'Train');
    await tester.pumpAndSettle();
    expect(find.textContaining('Leave it empty'), findsOneWidget);
    await tapText(tester, 'Add sub-item');
    expect(find.text('No amount set'), findsOneWidget);
    expect(find.text('1 sub-item has no amount yet'), findsOneWidget);
    expect(find.text('Not set yet'), findsOneWidget);

    // A cost on it is shown, but is not overspending.
    await tapText(tester, 'Add cost');
    await tapText(tester, 'Train');
    await typeAmount(tester, '70');
    expect(money('Rs 70.00 on Train • No amount set'), findsOneWidget);
    await tapText(tester, 'Add cost');
    expect(money('Rs 70.00 spent').hitTestable(), findsOneWidget);
    expect(find.text('Overspent'), findsNothing);

    await tapText(tester, 'Add sub-item');
    await tester.enterText(find.byType(TextField), 'Bus');
    await typeAmount(tester, '50');
    expect(money('Transport will be Rs 50.00'), findsOneWidget);
    await tapText(tester, 'Add sub-item');
    expect(money('Total of sub-items: Rs 50.00'), findsOneWidget);
    expect(money('Rs 70.00 spent with no amount set'), findsOneWidget);
    expect(find.text('Overspent'), findsNothing);
    expect(store.record(december).unallocated, 9995000);

    // The amount is filled in later, and taken out again.
    await tapText(tester, 'Train');
    await typeAmount(tester, '100');
    await tapText(tester, 'Save changes');
    expect(divide().cents, 15000);
    expect(money('Rs 30.00 left'), findsOneWidget);
    // An empty amount is saved as no amount.
    await tester.ensureVisible(find.text('Train').first);
    await tapQuick(tester, 'Train');
    await tester.longPress(find.bySemanticsLabel('Delete last digit'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save changes');
    expect(divide().items.first.cents, isNull);
    expect(divide().cents, 5000);

    await tapLabel(tester, 'Back');
    await tapLabel(tester, 'Report');
    await showInReport(tester, find.text('Planned and spent'));
    await tapText(tester, 'Transport');
    await showInReport(tester, money('Rs 70.00 • No amount set'));
    expect(find.text('Overspent'), findsNothing);
  });

  testWidgets('switching to Auto shows both amounts and asks first', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 10000000);
    await store.addDivide(december, food);
    DivideRecord divide() => store.record(december).divides.single;
    await store.addSubItem(divide().id, 'Rice', 12000);
    await startApp(tester, store: store);
    await tapLabel(tester, 'Divides');
    await tapText(tester, 'Food');
    Future<void> switchToAuto() async {
      await tapLabel(tester, 'Edit divide');
      await tapText(tester, 'Auto');
      await tapText(tester, 'Save changes');
    }

    await switchToAuto();
    expect(find.text('Switch to Auto?'), findsOneWidget);
    expect(find.text('The amount you typed'), findsOneWidget);
    expect(money('Rs 300.00').hitTestable(), findsOneWidget);
    expect(find.text('Total of its sub-items'), findsOneWidget);
    expect(money('Rs 120.00').hitTestable(), findsWidgets);
    await tapText(tester, 'Cancel');
    expect(divide().cents, 30000);
    await tapText(tester, 'Save changes');
    await tapText(tester, 'Switch to Auto');
    expect(divide().isAuto, isTrue);
    expect(divide().cents, 12000);

    // Nothing to ask when both are the same.
    await store.updateDivide(
      divide().id,
      DivideDetails(
        name: food.name,
        icon: food.icon,
        colour: food.colour,
        kind: food.kind,
        fixedCents: 12000,
      ),
    );
    await tester.pumpAndSettle();
    await switchToAuto();
    expect(find.text('Switch to Auto?'), findsNothing);
    expect(divide().isAuto, isTrue);

    // A percentage has a meaning even before its amount is known.
    await store.deleteSubItem(divide().items.single.id);
    await store.updateDivide(divide().id, savings);
    await store.removeSalary(december);
    await tester.pumpAndSettle();
    await switchToAuto();
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('Not set yet').hitTestable(), findsWidgets);
    await tapText(tester, 'Cancel');
    expect(divide().percent, 2000);
  });

  testWidgets('the calculator opens on its own from Home', (tester) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await startApp(tester, store: store);
    String shown() => tester
        .widget<Text>(find.byKey(const ValueKey('result')))
        .textSpan!
        .toPlainText()
        .replaceAll('\u00A0', ' ');
    await tapLabel(tester, 'Calculator');
    expect(find.text('Use this amount'), findsNothing);
    await typeAmount(tester, '2+3×4');
    expect(shown(), 'Rs 14.00');
    await typeAmount(tester, '÷0');
    expect(find.text('Nothing can be divided by 0'), findsOneWidget);
    await tester.longPress(find.bySemanticsLabel('Delete last digit'));
    await tester.pumpAndSettle();
    expect(shown(), 'Rs 0.00');

    await tapText(tester, '% of salary');
    expect(find.text('December has no salary yet'), findsOneWidget);
    await store.saveSalary(december, 10000000);
    await store.addDivide(december, food);
    await tester.pumpAndSettle();
    await tapText(tester, '% of salary');
    expect(find.text('Type the percentage first, such as 10'), findsOneWidget);
    await typeAmount(tester, '10');
    await tapText(tester, '% of salary');
    expect(find.text('10% of 100,000'), findsOneWidget);
    expect(shown(), 'Rs 10,000.00');
    await tester.longPress(find.bySemanticsLabel('Delete last digit'));
    await typeAmount(tester, '50');
    await tapText(tester, '% of unallocated');
    expect(shown(), 'Rs 49,850.00');

    await tapText(tester, 'Split equally');
    expect(
      find.text('There are no sub-items to split between yet'),
      findsOneWidget,
    );
    await tapLabel(tester, 'Back');
    expect(find.text('Money remaining').hitTestable(), findsOneWidget);
  });

  testWidgets('amount fields use the result of the calculator', (tester) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await startApp(tester);
    await tapText(tester, 'Add salary');
    await typeAmount(tester, '1000');
    await tapLabel(tester, 'Calculator');
    await typeAmount(tester, '÷3');
    await tapText(tester, 'Use this amount');
    expect(money('Rs 333.33'), findsOneWidget);
    // Closing the calculator changes nothing.
    await tapLabel(tester, 'Calculator');
    await typeAmount(tester, '×2');
    await tapLabel(tester, 'Back');
    await tapText(tester, 'Save salary');
    expect(store.record(december).salary, 33333);

    await tapLabel(tester, 'Add');
    await tapText(tester, 'Extra income');
    await tapLabel(tester, 'Calculator');
    await typeAmount(tester, '5-9'.replaceAll('-', '−'));
    expect(find.text('Only an amount above 0 can be used'), findsOneWidget);
    await tapText(tester, 'Use this amount');
    expect(find.text('Use this amount'), findsOneWidget);
    await typeAmount(tester, '+10');
    await tapText(tester, 'Use this amount');
    await tapText(tester, 'Add extra income');
    expect(store.record(december).extra, 600);

    await tapLabel(tester, 'Divides');
    await tapText(tester, 'Create a divide');
    await tapText(tester, 'Percentage');
    await tapLabel(tester, 'Calculator');
    expect(find.text('% of salary'), findsNothing);
    await typeAmount(tester, '101');
    expect(find.text('A percentage can be 100% at most'), findsOneWidget);
    await typeAmount(tester, '÷8');
    await tapText(tester, 'Use this percentage');
    expect(find.text('12.63%'), findsOneWidget);
  });

  testWidgets('an amount is split equally between ticked sub-items', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 10000000);
    await store.addDivide(december, food);
    await store.addDivide(december, savings);
    final [first, second] = store.record(december).divides;
    for (final name in ['Rice', 'Fruit', 'Tea']) {
      await store.addSubItem(first.id, name, 500);
    }
    await store.addSubItem(second.id, 'Bank', 500);
    List<int?> amounts() => [
      for (final divide in store.record(december).divides)
        for (final item in divide.items) item.cents,
    ];
    await startApp(tester, store: store);
    await tapLabel(tester, 'Calculator');
    await tapText(tester, 'Split equally');
    expect(find.text('Type the amount to split first'), findsOneWidget);
    await typeAmount(tester, '100');
    await tapText(tester, 'Split equally');
    expect(find.text('Choose sub-items first'), findsOneWidget);
    // The last in the list gets the extra cent, not the last ticked.
    await tapText(tester, 'Bank');
    await tapText(tester, 'Rice');
    await tapText(tester, 'Tea');
    expect(money('Rs 33.33'), findsNWidgets(2));
    expect(money('Rs 33.34'), findsOneWidget);
    await tapText(tester, 'Split between 3 sub-items');
    expect(amounts(), [3333, 500, 3333, 3334]);
    expect(money('Rs 100.00 split between 3 sub-items'), findsOneWidget);
    await tapLabel(tester, 'Back');

    // From a sub-item, only its own divide is offered, and the open sheet
    // shows the new amount.
    await tapLabel(tester, 'Divides');
    await tapText(tester, 'Food');
    await tapText(tester, 'Fruit');
    await tapLabel(tester, 'Calculator');
    await typeAmount(tester, '400');
    await tapText(tester, 'Split equally');
    expect(find.text('Bank'), findsNothing);
    expect(
      money('The sub-items would be Rs 100.00 more than Food has.'),
      findsOneWidget,
    );
    await tapText(tester, 'Split between 3 sub-items');
    expect(amounts(), [13333, 13333, 13334, 3334]);
    await tapLabel(tester, 'Back');
    expect(money('Rs 133.33').hitTestable(), findsWidgets);
    expect(money('Rs 100.00 more than Food has'), findsOneWidget);
    await tapText(tester, 'Save changes');
    expect(amounts(), [13333, 13333, 13334, 3334]);
  });

  testWidgets('divides are copied in one tap and dragged into order', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.addDivide(november, food);
    await store.addDivide(november, savings);
    await store.saveSalary(december, 10000000);
    await startApp(tester, store: store);
    await tapLabel(tester, 'Divides');
    await tapText(tester, 'Copy from November 2026');
    List<String> names(Month month) => [
      for (final divide in store.record(month).divides) divide.name,
    ];
    expect(names(december), ['Food', 'Savings']);
    expect(money('Rs 20,000.00'), findsWidgets);

    final handle = find.byIcon(Icons.drag_handle_rounded).first;
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, 15));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(names(december), ['Savings', 'Food']);
    expect(names(november), ['Food', 'Savings']);
    expect(
      tester.getTopLeft(find.text('Food').last).dy,
      greaterThan(tester.getTopLeft(find.text('Savings').last).dy),
    );
  });

  testWidgets('the currency symbol changes everywhere', (tester) async {
    final store = await openStore();
    await store.saveSalary(december, 100000);
    await startApp(tester, store: store);
    await tapLabel(tester, 'Settings');
    await tapText(tester, 'Currency');
    await tapText(tester, '€');
    await tapText(tester, 'Save symbol');
    await tapLabel(tester, 'Home');
    expect(find.text('+€1,000.00'), findsOneWidget);
    expect(find.textContaining('Rs'), findsNothing);
  });

  testWidgets('chart bars stand on the same line, sized by amount', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(november, 300000);
    await store.saveSalary(december, 400000);
    Future<void> spend(Month month, int cents) => store.addEntry(
      EntryDetails(month: month, day: DateTime(2026, 12, 9), cents: cents),
    );
    await spend(december, 100000);
    // More than came in, so the income must stay visible in front.
    await spend(november, 400000);
    await startApp(tester, store: store);
    await tapLabel(tester, 'Report');
    Rect bar(String name, Color color) =>
        tester.getRect(find.byKey(ValueKey((name, color))));
    final income = bar('Dec', AppColors.accent);
    final spent = bar('Dec', AppColors.ink);
    expect(spent.bottom, closeTo(income.bottom, 0.01));
    expect(bar('Nov', AppColors.accent).bottom, closeTo(income.bottom, 0.01));
    expect(spent.height / income.height, closeTo(0.25, 0.001));
    final order = [
      for (final widget in tester.widgetList(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<(String, Color)> &&
              (w.key! as ValueKey<(String, Color)>).value.$1 == 'Nov',
        ),
      ))
        (widget.key! as ValueKey<(String, Color)>).value.$2,
    ];
    expect(order, [AppColors.ink, AppColors.accent]);

    // Weeks of December: the salary was added on the 25th.
    await tapLabel(tester, 'Weeks');
    expect(find.text('22–28 December'), findsOneWidget);
    await tapText(tester, '8–14');
    expect(find.text('8–14 December'), findsOneWidget);
    await tapLabel(tester, 'Years');
    expect(find.text('Year 2026'), findsOneWidget);
    expect(find.text('Average income'), findsOneWidget);

    // Tapping a bar also moves Home to that month.
    await tapLabel(tester, 'Months');
    await tester.tap(find.text('Nov'));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Home');
    expect(store.selected, november);
    expect(find.text('November 2026').hitTestable(), findsOneWidget);
    expect(money('+Rs 3,000.00').hitTestable(), findsOneWidget);
  });

  testWidgets('a divide in the report opens to its sub-items and entries', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 100000);
    await store.addDivide(december, food);
    final id = store.record(december).divides.single.id;
    await store.addSubItem(id, 'Rice', 10000);
    final rice = store.record(december).divides.single.items.single.id;
    for (final (cents, item) in [(12000, rice), (500, null)]) {
      await store.addEntry(
        EntryDetails(
          month: december,
          day: testDay,
          cents: cents,
          divide: id,
          item: item,
        ),
      );
    }
    await startApp(tester, store: store);
    await tapLabel(tester, 'Report');
    Future<void> show(Finder finder) => showInReport(tester, finder);

    await show(find.text('How it was divided'));
    await tapText(tester, 'Unallocated');
    expect(find.text('70%'), findsNWidgets(3));

    await show(find.text('Planned and spent'));
    expect(find.text('Rice'), findsNothing);
    await tapText(tester, 'Food');
    await show(find.text('Rice'));
    expect(money('Rs 120.00 of Rs 100.00'), findsOneWidget);
    expect(find.text('Without a sub-item'), findsOneWidget);
    expect(money('−Rs 120.00'), findsWidgets);
    expect(find.text('Food • Rice'), findsWidgets);
    await show(find.text('Planned and spent'));
    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Rice'), findsNothing);

    // An empty month says so and offers the salary.
    store.select(const Month(2026, 10));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in October 2026'), findsOneWidget);
    expect(find.bySemanticsLabel('Share report'), findsNothing);
  });

  testWidgets('a cost needs one tap on Home, the amount and save', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 10000000);
    await store.addDivide(december, food);
    await startApp(tester, store: store);
    await tapQuick(tester, 'Food');
    await typeAmount(tester, '100');
    expect(money('Rs 200.00 left for Food'), findsOneWidget);
    await tapText(tester, 'Add cost');
    expect(money('Rs 100.00 added to Food.'), findsOneWidget);
    expect(money('−Rs 100.00').hitTestable(), findsOneWidget);
    expect(
      money('Rs 100.00 spent\nfrom Rs 100,000.00 income').hitTestable(),
      findsOneWidget,
    );
    final entry = store.record(december).entries.single;
    expect(entry.day, 20261225);

    // More than planned.
    await tapQuick(tester, 'Food');
    await typeAmount(tester, '250');
    expect(money('Rs 50.00 over the plan for Food'), findsOneWidget);
    await tapText(tester, 'Add cost');
    await tapLabel(tester, 'Divides');
    expect(find.text('Overspent').hitTestable(), findsOneWidget);
    expect(money('Rs 50.00').hitTestable(), findsOneWidget);
    await tapText(tester, 'Undo');
    expect(store.record(december).entries.single, entry);
    expect(find.text('Overspent'), findsNothing);
  });

  testWidgets('the Add tab waits for a divide and offers its sub-items', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.addDivide(december, food);
    final id = store.record(december).divides.single.id;
    await store.addSubItem(id, 'Rice', 5000);
    await startApp(tester, store: store);
    await tapLabel(tester, 'Add');
    await typeAmount(tester, '60');
    await tapText(tester, 'Choose a divide');
    expect(store.record(december).entries, isEmpty);
    await tapText(tester, 'Food');
    await tapText(tester, 'Rice');
    expect(money('Rs 10.00 over the plan for Rice'), findsOneWidget);
    await tapText(tester, 'Note');
    await tester.enterText(find.byType(TextField), ' Market ');
    await tapText(tester, 'Use this note');
    await tapText(tester, 'Today');
    await tapText(tester, 'Yesterday');
    expect(find.text('Yesterday'), findsOneWidget);
    await tapText(tester, 'Add cost');
    final entry = store.record(december).entries.single;
    expect(entry.item, store.record(december).divides.single.items.single.id);
    expect(entry.note, 'Market');
    expect(entry.day, 20261224);
    expect(find.text('Food • Rice').hitTestable(), findsOneWidget);
    expect(find.text('Thu, 24 Dec • Market').hitTestable(), findsOneWidget);

    // The tab starts empty again.
    await tapLabel(tester, 'Add');
    expect(money('Rs 0').hitTestable(), findsOneWidget);
    expect(find.text('Today').hitTestable(), findsOneWidget);
  });

  testWidgets('the month follows the day, unless another one was chosen', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.addDivide(november, food);
    await store.addDivide(december, food);
    await startApp(tester, store: store);
    await tapQuick(tester, 'Food');
    await typeAmount(tester, '5');
    await tapText(tester, 'Today');
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tapText(tester, '30');
    await tapText(tester, 'Add cost');
    // The divide of the same name in November was used.
    expect(store.record(december).entries, isEmpty);
    expect(store.record(november).divides.single.spent, 500);
    expect(store.selected, november);

    // Paid from November's money, but today.
    await tapQuick(tester, 'Food');
    await typeAmount(tester, '7');
    expect(find.text('Today, for Nov'), findsOneWidget);
    await tapText(tester, 'Add cost');
    expect(store.record(november).entries.last.day, 20261225);
    expect(store.record(november).spent, 1200);
  });

  testWidgets('money goes into savings and comes out again', (tester) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 100000);
    await store.addDivide(december, savings);
    await startApp(tester, store: store);
    await tapQuick(tester, 'Savings');
    await typeAmount(tester, '300');
    await tapText(tester, 'Put money in');
    expect(store.record(december).remaining, 70000);
    await tapQuick(tester, 'Savings');
    await tapText(tester, 'Take out');
    await typeAmount(tester, '50');
    expect(money('Rs 250.00 saved in December'), findsOneWidget);
    await tapText(tester, 'Take money out');
    expect(store.record(december).saved, 25000);
    expect(store.record(december).spent, 0);
    expect(store.record(december).remaining, 75000);
    expect(money('+Rs 50.00').hitTestable(), findsOneWidget);
    expect(find.text('Taken out • Fri, 25 Dec'), findsOneWidget);
    await tapLabel(tester, 'Divides');
    // Saving more than planned is not a problem.
    expect(find.text('Extra saved').hitTestable(), findsOneWidget);
    expect(find.text('Overspent'), findsNothing);
  });

  testWidgets('an entry is changed and removed, and both can be undone', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.addDivide(december, food);
    await store.addEntry(
      EntryDetails(month: december, day: testDay, cents: 1200),
    );
    final before = store.record(december).entries.single;
    await startApp(tester, store: store);
    await tapText(tester, 'No divide');
    expect(find.text('Edit entry'), findsOneWidget);
    await typeAmount(tester, '5');
    await tapText(tester, 'No divide');
    await tapText(tester, 'Food');
    await tapText(tester, 'Save changes');
    expect(store.record(december).divides.single.spent, 12500);
    await tapText(tester, 'Undo');
    expect(store.record(december).entries.single, before);

    await tapText(tester, 'No divide');
    await tapLabel(tester, 'Remove this entry');
    expect(store.record(december).entries, isEmpty);
    await tapText(tester, 'Undo');
    expect(store.record(december).entries.single, before);
  });

  testWidgets('a message with Undo goes away by itself', (tester) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.addEntry(
      EntryDetails(month: december, day: testDay, cents: 1200),
    );
    await startApp(tester, store: store);
    await tapText(tester, 'No divide');
    await tapLabel(tester, 'Remove this entry');
    expect(find.text('Undo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('the full list is searched and filtered', (tester) async {
    usePhone(tester, const Size(412, 915), 1);
    final store = await openStore();
    await store.saveSalary(december, 10000000);
    for (final month in [november, december]) {
      await store.addDivide(month, food);
      await store.addDivide(month, savings);
      final [first, second] = store.record(month).divides;
      await store.addEntry(
        EntryDetails(
          month: month,
          day: DateTime(2026, month.month, 5),
          cents: 125000,
          divide: first.id,
          note: 'Market ${month.name}',
        ),
      );
      await store.addEntry(
        EntryDetails(
          month: month,
          day: DateTime(2026, month.month, 6),
          cents: 700,
          divide: second.id,
        ),
      );
    }
    await startApp(tester, store: store);
    await tester.ensureVisible(find.text('See all'));
    await tapText(tester, 'See all');
    int rows() => find.byType(LogRow).hitTestable().evaluate().length;
    expect(rows(), 3);
    await tapQuick(tester, 'Savings');
    expect(rows(), 1);
    await tapText(tester, 'Income');
    expect(rows(), 1);
    expect(find.text('Salary').hitTestable(), findsOneWidget);
    await tapText(tester, 'All');
    await tester.enterText(find.byType(TextField), 'market 1,250');
    await tester.pumpAndSettle();
    expect(rows(), 1);
    await tapText(tester, 'Show 1 more in another month');
    expect(rows(), 2);
    await tester.enterText(find.byType(TextField), 'nothing like this');
    await tester.pumpAndSettle();
    expect(rows(), 0);
    await tapText(tester, 'Show everything');
    expect(rows(), 5);
    await tapText(tester, 'All divides');
    await tapText(tester, 'Food');
    expect(rows(), 2);
    await tapText(tester, 'Costs');
    expect(rows(), 2);
    expect(money('−Rs 1,250.00').hitTestable(), findsNWidgets(4));
  });

  testWidgets('the phone back button returns to Home', (tester) async {
    await startApp(tester);
    await tapLabel(tester, 'Settings');
    expect(find.text('Money remaining').hitTestable(), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Money remaining').hitTestable(), findsOneWidget);
  });

  testWidgets('an update can still be installed when the data does not open', (
    tester,
  ) async {
    final old = FlutterError.onError;
    FlutterError.onError = (_) {};
    var broken = true;
    final store = AppStore(
      open: () {
        if (broken) throw const FileSystemException('Locked');
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        return db;
      },
    );
    await store.load();
    FlutterError.onError = old;
    final updater = FakeUpdater();
    await startApp(tester, store: store, updater: updater);
    await tapText(tester, 'Check for updates');
    expect(find.text('You have the newest version.'), findsOneWidget);
    broken = false;
    await tapText(tester, 'Try again');
    expect(find.text('Welcome to DIVIDE'), findsOneWidget);
  });
}
