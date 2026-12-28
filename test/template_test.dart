import 'package:divide/data/app_store.dart';
import 'package:divide/data/app_database.dart';
import 'package:divide/data/divide_look.dart';
import 'package:divide/data/divide_plan.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/screens/template_sheets.dart';
import 'package:divide/util/month.dart';
import 'package:divide/widgets/pressable.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const november = Month(2026, 11);
const december = Month(2026, 12);

DivideDetails fixed(String name, int cents) => DivideDetails(
  name: name,
  icon: DivideIcon.wallet,
  colour: DivideColour.grey,
  kind: DivideKind.spending,
  fixedCents: cents,
);

/// Rs 300.00, 20% and an Auto divide of Rs 50.00.
const normal = [
  DividePlan(food, [(name: 'Rice', cents: 20000)]),
  DividePlan(savings),
  DividePlan(auto, [(name: 'Bus', cents: 5000), (name: 'Tuk', cents: null)]),
];

/// Everything saved for a month that a template must never change by itself.
List<Object?> snapshot(AppStore store, Month month) => [
  store.record(month).salary,
  ...store.record(month).entries,
  for (final divide in store.record(month).divides) ...[
    divide.saved,
    divide.cents,
    ...divide.items,
  ],
];

List<String> names(AppStore store, [Month month = december]) => [
  for (final divide in store.record(month).divides) divide.name,
];

Future<void> spend(AppStore store, int cents, {int? divide, int? item}) =>
    store.addEntry(
      EntryDetails(
        month: december,
        day: testDay,
        cents: cents,
        divide: divide,
        item: item,
      ),
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('a template keeps everything about its divides', () async {
    final store = await openStore();
    await store.saveTemplate(' Normal month ', normal);
    final template = store.templates.single;
    expect(template.name, 'Normal month');
    expect(samePlans(template.divides, normal), isTrue);
    expect(template.isDefault, isFalse);
    expect(store.records, isEmpty, reason: 'it belongs to no month');
  });

  test('percentages follow the income of the month it is used in', () async {
    final store = await openStore();
    await store.saveTemplate('Normal', normal);
    final template = store.templates.single;
    await store.saveSalary(november, 100000);
    await store.saveSalary(december, 200000);
    await store.addIncome(december, 50000, '');
    for (final month in [november, december]) {
      await store.usePlans(
        month,
        template.divides,
        use: TemplateUse.start,
        template: template.id,
      );
    }
    List<int> cents(Month month) => [
      for (final divide in store.record(month).divides) divide.cents,
    ];
    expect(cents(november), [30000, 20000, 5000]);
    expect(cents(december), [30000, 50000, 5000]);
    expect(store.record(december).divides.last.isAuto, isTrue);
    expect(store.record(december).divides.last.emptyItems, 1);

    // A second start, such as by a quick second tap, must not double them.
    await store.usePlans(
      december,
      template.divides,
      use: TemplateUse.start,
      template: template.id,
    );
    expect(store.record(december).divides, hasLength(3));
  });

  test('a month becomes a template without salary or costs', () async {
    final store = await openStore();
    await store.saveSalary(december, 100000);
    await store.addDivide(december, food);
    final divide = store.record(december).divides.single;
    await store.addSubItem(divide.id, 'Rice', null);
    await spend(store, 700, divide: divide.id);
    final before = snapshot(store, december);
    await store.saveMonthAsTemplate(december, 'Normal');
    expect(snapshot(store, december), before);
    await store.usePlans(
      november,
      store.templates.single.divides,
      use: TemplateUse.start,
      template: store.templates.single.id,
    );
    final other = store.record(november);
    expect((other.salary, other.spent), (null, 0));
    expect(other.divides.single.items.single.cents, isNull);
  });

  test('adding the missing ones leaves the others as they are', () async {
    final store = await openStore();
    await store.saveTemplate('Normal', normal);
    final template = store.templates.single;
    await store.addDivide(december, fixed('Rent', 9));
    await store.addDivide(december, fixed(' food', 5));
    await spend(store, 700, divide: store.record(december).divides.last.id);
    final before = snapshot(store, december);
    final missing = missingPlans(
      template.divides,
      store.record(december).divides,
    );
    expect([for (final p in missing) p.details.name], ['Savings', 'Transport']);
    await store.usePlans(
      december,
      missing,
      use: TemplateUse.add,
      template: template.id,
    );
    expect(names(store), ['Rent', 'food', 'Savings', 'Transport']);
    expect(snapshot(store, december).take(before.length), before);
  });

  test('two divides with one name each need their own', () async {
    final store = await openStore();
    await store.addDivide(december, food);
    const plans = [DividePlan(food), DividePlan(food), DividePlan(savings)];
    expect(missingPlans(plans, store.record(december).divides), hasLength(2));
  });

  test('replacing never removes costs or a divide that has some', () async {
    final store = await openStore();
    await store.saveTemplate('Normal', normal);
    final template = store.templates.single;
    await store.addDivide(december, fixed('Rent', 900));
    await store.addDivide(december, fixed('Gym', 800));
    await store.addDivide(december, fixed('Food', 700));
    await store.addDivide(november, fixed('Gym', 1));
    final [rent, gym, own] = store.record(december).divides;
    await store.addSubItem(gym.id, 'Shoes', 5);
    await store.addSubItem(own.id, 'Tea', 6);
    final tea = store.record(december).divides.last.items.single.id;
    await spend(store, 100, divide: rent.id);
    await spend(store, 200, divide: own.id, item: tea);
    await spend(store, 300);
    final entries = store.record(december).entries;
    final saved = store.record(december).divides.last;
    final other = snapshot(store, november);

    final kept = [rent, saved];
    // Even a list that says otherwise cannot remove them.
    await store.usePlans(
      december,
      missingPlans(template.divides, kept),
      use: TemplateUse.replace,
      template: template.id,
    );
    expect(names(store), ['Food', 'Savings', 'Transport', 'Rent']);
    final record = store.record(december);
    expect(record.entries, entries);
    final stayed = record.divides.first;
    expect(stayed.saved.copyWith(position: saved.saved.position), saved.saved);
    expect(stayed.items, saved.items);
    expect(stayed.spent, 200);
    expect(snapshot(store, november), other);
  });

  test('divides that stay go where the template has them', () async {
    final store = await openStore();
    await store.saveTemplate('Normal', normal);
    final template = store.templates.single;
    Future<void> use(TemplateUse use, List<DivideRecord> kept) =>
        store.usePlans(
          december,
          missingPlans(template.divides, kept),
          use: use,
          template: template.id,
        );
    await use(TemplateUse.start, const []);
    final transport = store.record(december).divides.last;
    await spend(store, 700, divide: transport.id);
    await use(TemplateUse.replace, [transport]);
    expect(names(store), ['Food', 'Savings', 'Transport']);
    expect(store.templateToUpdate(december), isNull);

    expect(
      mergeOrder(
        ['A', 'B', 'a', 'C'],
        [(id: 1, name: 'x'), (id: 2, name: 'B'), (id: 3, name: 'A')],
        [(id: 8, name: 'C'), (id: 9, name: 'A')],
      ),
      [3, 2, 8, 9, 1],
      reason: 'the order the owner dragged them into stays',
    );
  });

  test(
    'when a template is refused halfway, the month has not changed',
    () async {
      final store = await openStore();
      await store.saveTemplate('Normal', normal);
      await store.addDivide(december, food);
      final before = snapshot(store, december);
      await expectLater(
        store.usePlans(
          december,
          [const DividePlan(savings), DividePlan(fixed('Broken', -1))],
          use: TemplateUse.replace,
          template: store.templates.single.id,
        ),
        throwsException,
      );
      // Any change reads everything again.
      await store.saveCurrency('€');
      expect(snapshot(store, december), before);
    },
  );

  test('months and templates only change each other when asked', () async {
    final store = await openStore();
    await store.saveSalary(december, 100000);
    await store.saveTemplate('Normal', normal);
    TemplateRecord template() => store.templates.single;
    await store.usePlans(
      december,
      template().divides,
      use: TemplateUse.start,
      template: template().id,
    );
    expect(store.templateToUpdate(december), isNull);

    // Costs are no change to the plan.
    final [first, second, _] = store.record(december).divides;
    await spend(store, 700, divide: first.id);
    expect(store.templateToUpdate(december), isNull);

    await store.updateSubItem(first.items.single.id, 'Rice', 20001);
    expect(store.templateToUpdate(december)?.name, 'Normal');
    await store.deleteDivide(second.id);
    expect(samePlans(template().divides, normal), isTrue);

    // A copy of the month still knows the template.
    const january = Month(2027, 1);
    await store.copyDivides(december, january);
    expect(store.templateToUpdate(january)?.name, 'Normal');

    final month = snapshot(store, december);
    await store.updateTemplate(template(), december);
    expect(store.templateToUpdate(december), isNull);
    expect(template().divides, hasLength(2));
    expect(snapshot(store, december), month);

    await store.renameTemplate(template().id, 'Other');
    await store.saveTemplate('Other', const [
      DividePlan(savings),
    ], id: template().id);
    expect(snapshot(store, december), month);
    await store.deleteTemplate(template().id);
    expect(store.templates, isEmpty);
    expect(snapshot(store, december), month);
    expect(store.templateToUpdate(december), isNull);
  });

  test('one template at most is the default, and it comes first', () async {
    final db = memoryDatabase();
    final store = AppStore(open: () => db, now: () => testDay);
    await store.load();
    for (final name in ['A', 'B', 'C']) {
      await store.saveTemplate(name, normal);
    }
    List<(String, bool)> all() => [
      for (final t in store.templates) (t.name, t.isDefault),
    ];
    await store.setDefaultTemplate(store.templates[1].id);
    await store.setDefaultTemplate(store.templates.last.id);
    expect(all(), [('C', true), ('A', false), ('B', false)]);
    // Editing keeps it the default.
    await store.saveTemplate('C2', normal, id: store.templates.first.id);
    expect(all().first, ('C2', true));
    await store.setDefaultTemplate(null);
    expect(all().map((t) => t.$2), everyElement(isFalse));

    for (final template in store.templates) {
      await store.deleteTemplate(template.id);
    }
    expect(await db.select(db.templateDivides).get(), isEmpty);
    expect(await db.select(db.templateItems).get(), isEmpty);
  });

  test('the check before saving shows exactly what is saved', () async {
    final store = await openStore();
    await store.saveSalary(december, 10001);
    const third = DivideDetails(
      name: 'Third',
      icon: DivideIcon.wallet,
      colour: DivideColour.grey,
      kind: DivideKind.spending,
      percentPoints: 3333,
    );
    await store.addDivide(december, third);
    await store.saveTemplate('Thirds', const [
      DividePlan(third),
      DividePlan(third),
      DividePlan(auto, [(name: 'Bus', cents: 20000)]),
    ]);
    final template = store.templates.single;
    final shown = planMonth(
      december,
      template.divides,
      income: 10001,
      kept: store.record(december).divides,
    );
    await store.usePlans(
      december,
      template.divides,
      use: TemplateUse.add,
      template: template.id,
    );
    final saved = store.record(december);
    expect(
      [for (final d in shown.divides) d.cents],
      [for (final d in saved.divides) d.cents],
    );
    expect(shown.overBy, saved.overBy);
    expect(shown.overBy, greaterThan(0));
  });

  test('names are written as a short list', () {
    expect(namesOf(['A']), 'A');
    expect(namesOf(['A', 'B', 'C', 'D']), 'A, B, C and D');
    expect(namesOf(['A', 'B', 'C', 'D', 'E']), 'A, B, C and 2 more');
  });

  group('on the screens', () {
    setUpAll(loadFont);

    Future<void> tapText(WidgetTester tester, String text) async {
      final finder = find.text(text);
      if (finder.hitTestable().evaluate().isEmpty) {
        await tester.ensureVisible(finder.last);
        await tester.pumpAndSettle();
      }
      await tester.tap(finder.hitTestable().last);
      await tester.pumpAndSettle();
    }

    Future<void> tapLabel(WidgetTester tester, String label) async {
      await tester.tap(find.bySemanticsLabel(label).hitTestable().last);
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String keys) async {
      for (final key in keys.split('')) {
        await tester.tap(find.widgetWithText(Pressable, key).hitTestable());
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    Finder money(String text) =>
        find.textContaining(text.replaceAll('Rs ', 'Rs\u00A0'));

    void usePhone(WidgetTester tester, Size size, double textScale) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 28, bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 28, bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
    }

    testWidgets('a template is made from scratch and starts a month', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 915), 1);
      final store = await openStore();
      await store.saveSalary(december, 10000000);
      await startApp(tester, store: store);
      await tapLabel(tester, 'Divides');
      await tapText(tester, 'Templates');
      expect(find.text('Make your first template'), findsOneWidget);
      await tapText(tester, 'Create from scratch');
      expect(find.text('Type a name first'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Normal month');
      await tester.pumpAndSettle();
      expect(find.text('Add a divide first'), findsOneWidget);

      await tapText(tester, 'Add a divide');
      await tester.enterText(find.byType(TextField).last, 'Savings');
      await tapText(tester, 'Percentage');
      expect(find.textContaining("each month's income"), findsOneWidget);
      // The calculator must not reach the divides of a real month.
      await tapLabel(tester, 'Calculator');
      expect(find.text('Split equally'), findsNothing);
      await tapLabel(tester, 'Back');
      await type(tester, '20');
      await tapText(tester, 'Create divide');
      await tapLabel(tester, 'New divide');
      await tester.enterText(find.byType(TextField).last, 'Transport');
      await tester.pumpAndSettle();
      await tapText(tester, 'Create divide');
      await tapText(tester, 'Add sub-item');
      await tester.enterText(find.byType(TextField).last, 'Bus');
      await type(tester, '50');
      await tapText(tester, 'Add sub-item');
      expect(money('Rs 50.00'), findsWidgets);
      expect(store.templates, isEmpty, reason: 'nothing is saved yet');
      await tapText(tester, 'Save template');
      expect(find.text('2 divides'), findsOneWidget);

      await tapText(tester, 'Normal month');
      await tapText(tester, 'Make default');
      expect(find.text('2 divides • Default'), findsOneWidget);
      await tapLabel(tester, 'Back');
      await tapText(tester, 'Use Normal month');
      expect(names(store), ['Savings', 'Transport']);
      expect(store.record(december).divides.first.cents, 2000000);
      expect(find.text('Update template'), findsNothing);
      expect(find.text('Save this month as template'), findsOneWidget);
    });

    testWidgets('leaving the editor asks first when something changed', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 915), 1);
      final store = await openStore();
      await store.saveTemplate('Normal', normal);
      await startApp(tester, store: store);
      await tapLabel(tester, 'Divides');
      await tapText(tester, 'Templates');
      await tapText(tester, 'Normal');
      await tapText(tester, 'Edit');
      await tapLabel(tester, 'Back');
      expect(find.text('Edit template'), findsNothing);

      await tapText(tester, 'Normal');
      await tapText(tester, 'Edit');
      await tapText(tester, 'Rice');
      await tapText(tester, 'Remove this sub-item');
      await tapText(tester, 'Tap again to remove');
      expect(find.text('Rice'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tapText(tester, 'Keep editing');
      await tapLabel(tester, 'Back');
      await tapText(tester, 'Leave without saving');
      expect(find.text('Edit template'), findsNothing);
      expect(samePlans(store.templates.single.divides, normal), isTrue);
    });

    testWidgets('templates are renamed, duplicated and deleted', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 915), 1);
      final store = await openStore();
      await store.saveTemplate('Normal', normal);
      await store.saveTemplate('Festival', const [DividePlan(food)]);
      await startApp(tester, store: store);
      await tapLabel(tester, 'Divides');
      await tapText(tester, 'Templates');
      await tapText(tester, 'Normal');
      await tapText(tester, 'Rename');
      await tester.enterText(find.byType(TextField), 'festival ');
      await tester.pumpAndSettle();
      await tapText(tester, 'Another template has this name');
      expect(store.templates.first.name, 'Normal');
      await tester.enterText(find.byType(TextField), 'Every month');
      await tester.pumpAndSettle();
      await tapText(tester, 'Save name');
      for (var i = 0; i < 2; i++) {
        await tapText(tester, 'Every month');
        await tapText(tester, 'Duplicate');
      }
      expect(
        [for (final t in store.templates) t.name],
        ['Every month', 'Festival', 'Every month copy', 'Every month copy 2'],
      );
      expect(samePlans(store.templates.last.divides, normal), isTrue);
      await tapText(tester, 'Festival');
      await tapText(tester, 'Delete this template');
      await tapText(tester, 'Tap again to remove');
      expect(find.text('Festival'), findsNothing);
      expect(store.templates, hasLength(3));
    });

    testWidgets('too much is shown and can be changed before saving', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 915), 1);
      final store = await openStore();
      await store.saveSalary(december, 50000);
      await store.saveTemplate('Big', [
        DividePlan(fixed('Rent', 60000)),
        const DividePlan(savings),
      ]);
      await startApp(tester, store: store);
      await tapLabel(tester, 'Divides');
      await tapText(tester, 'Use Big');
      expect(find.text('Check December'), findsOneWidget);
      expect(money('The fixed amounts are Rs 100.00 more'), findsOneWidget);
      expect(find.text('Save anyway'), findsOneWidget);
      expect(store.record(december).divides, isEmpty);
      // Going back saves nothing.
      await tapLabel(tester, 'Back');
      expect(store.record(december).divides, isEmpty);

      await tapText(tester, 'Use Big');
      await tapText(tester, 'Rent');
      await tester.longPress(find.bySemanticsLabel('Delete last digit'));
      await type(tester, '450');
      await tapText(tester, 'Save changes');
      expect(money('The divides are Rs 50.00 more'), findsOneWidget);
      await tapText(tester, 'Savings');
      await tester.ensureVisible(find.text('Remove this divide'));
      await tapText(tester, 'Remove this divide');
      await tapText(tester, 'Tap again to remove');
      expect(find.textContaining('more than the income'), findsNothing);
      await tapText(tester, 'Save to December');
      expect(names(store), ['Rent']);
      expect(store.record(december).unallocated, 5000);
      expect(store.templates.single.divides, hasLength(2));
      // The month is different now, so the template can follow it.
      await tapText(tester, 'Update template');
      await tapText(tester, 'Update template');
      expect(store.templates.single.divides.single.details.fixedCents, 45000);
      expect(find.text('Update template'), findsNothing);
    });

    testWidgets('a month with divides asks to add or replace', (tester) async {
      usePhone(tester, const Size(412, 915), 1);
      final store = await openStore();
      await store.addDivide(december, food);
      await store.addDivide(december, fixed('Gym', 100));
      await spend(store, 700, divide: store.record(december).divides.first.id);
      await store.saveTemplate('Normal', normal);
      await startApp(tester, store: store);
      await tapLabel(tester, 'Divides');
      Future<void> use() async {
        await tapText(tester, 'Templates');
        await tapText(tester, 'Normal');
        await tapText(tester, 'Use for December 2026');
      }

      await use();
      expect(
        find.text('Adds Savings and Transport. The others stay as they are.'),
        findsOneWidget,
      );
      expect(
        find.text('Removes Gym. Food has costs and will stay.'),
        findsOneWidget,
      );
      await tapText(tester, 'Cancel');
      expect(names(store), ['Food', 'Gym']);
      await tapLabel(tester, 'Back');
      await use();
      await tapText(tester, 'Add only the missing ones');
      expect(names(store), ['Food', 'Gym', 'Savings', 'Transport']);
      await use();
      expect(find.text('Nothing is missing'), findsOneWidget);
      await tapText(tester, 'Replace them');
      expect(names(store), ['Food', 'Savings', 'Transport']);
      expect(store.record(december).spent, 700);
      expect(find.text('December now uses Normal.'), findsOneWidget);
    });

    testWidgets('a new month offers a template, a copy or nothing', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 915), 1);
      final store = await openStore();
      await store.addDivide(november, food);
      await store.saveTemplate('Normal', normal);
      await store.saveTemplate('Festival', const [DividePlan(savings)]);
      await startApp(tester, store: store);
      await tapLabel(tester, 'Divides');
      expect(find.text('Choose a template'), findsOneWidget);
      expect(find.text('Copy from November 2026'), findsOneWidget);
      expect(find.text('Start empty'), findsOneWidget);
      await store.setDefaultTemplate(store.templates.last.id);
      await tester.pumpAndSettle();
      expect(find.text('Use Festival'), findsOneWidget);
      await tapLabel(tester, 'Add');
      expect(find.text('Use Festival').hitTestable(), findsOneWidget);
      await tapLabel(tester, 'Divides');
      await tapText(tester, 'Choose another template');
      await tapText(tester, 'Normal');
      expect(names(store), ['Food', 'Savings', 'Transport']);

      await tapText(tester, 'Save this month as template');
      await tester.enterText(find.byType(TextField), 'Mine');
      await tester.pumpAndSettle();
      await tapText(tester, 'Save template');
      expect(store.templates.last.name, 'Mine');
      expect(samePlans(store.templates.last.divides, normal), isTrue);
    });

    for (final (size, scale) in [
      (const Size(320, 640), 1.3),
      (const Size(360, 740), 1.0),
      (const Size(412, 915), 1.3),
    ]) {
      testWidgets('templates fit a ${size.width} phone at $scale', (
        tester,
      ) async {
        usePhone(tester, size, scale);
        final store = await openStore();
        const long = 'A long name of a template, 30 ';
        final divides = [
          for (final amount in [99999999999, 250000000000])
            DividePlan(fixed('A long name for a divide, 30 c', amount), const [
              (name: 'A long name for a sub-item, 30', cents: 99999999999),
              (name: 'A long name for a sub-item, 30', cents: null),
            ]),
          const DividePlan(savings),
        ];
        await store.saveSalary(december, 100);
        await store.addDivide(november, food);
        await store.saveTemplate(long, divides);
        await store.saveTemplate('${long.substring(0, 28)}2', divides);
        await store.setDefaultTemplate(store.templates.first.id);
        final name = store.templates.first.name;
        await startApp(tester, store: store);
        await tapLabel(tester, 'Divides');
        await tapText(tester, 'Choose another template');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tapText(tester, 'Use $name');
        await tapText(tester, 'Save anyway');
        final first = store.record(december).divides.first;
        await spend(store, 5, divide: first.id);
        await store.updateDivide(first.id, food);
        await tester.pumpAndSettle();
        await tapText(tester, 'Update template');
        await tapText(tester, 'Cancel');
        await tapText(tester, 'Save this month as template');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tapText(tester, 'Templates');
        await tapText(tester, name);
        await tapText(tester, 'Edit');
        await tapText(tester, 'Add sub-item');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tapLabel(tester, 'Back');
        await tapText(tester, name);
        await tapText(tester, 'Use for December 2026');
        await tapText(tester, 'Replace them');
        expect(find.text('Check December'), findsOneWidget);
      });
    }
  });
}
