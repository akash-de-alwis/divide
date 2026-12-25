import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_look.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/util/money.dart';
import 'package:divide/util/month.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const october = Month(2026, 10);
const november = Month(2026, 11);
const december = Month(2026, 12);

DivideDetails percent(int points) => DivideDetails(
  name: '$points',
  icon: DivideIcon.wallet,
  colour: DivideColour.grey,
  kind: DivideKind.spending,
  percentPoints: points,
);

/// Everything about a month's divides that must not change by itself.
List<Object?> snapshot(AppStore store, Month month) => [
  for (final divide in store.record(month).divides) ...[
    divide.saved,
    divide.cents,
    ...divide.items,
  ],
];

void main() {
  // One test opens many empty databases on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('unallocated is the income without the divides', () async {
    final store = await openStore();
    await store.addDivide(december, food);
    // Planning before the salary arrives is not a mistake.
    expect(store.record(december).unallocated, -30000);
    expect(store.record(december).overBy, 0);

    await store.saveSalary(december, 100000);
    await store.addDivide(december, savings);
    final record = store.record(december);
    expect(record.divides.last.cents, 20000);
    expect(record.unallocated, 50000);
    expect(record.divided(DivideKind.savings), 20000);
    expect(record.divided(DivideKind.spending), 30000);

    // Percentages follow all income.
    await store.addIncome(december, 50000, '');
    expect(store.record(december).divides.last.cents, 30000);

    await store.addDivide(december, percent(7000));
    expect(store.record(december).overBy, 15000);
  });

  test('100% is always all of the income, to the cent', () async {
    for (final parts in [
      [5000, 5000],
      [3333, 3333, 3334],
      [1250, 8750],
      [1, 9999],
    ]) {
      for (final income in [1, 2, 99, 101, 12345677, 99999999999]) {
        final store = await openStore();
        await store.saveSalary(december, income);
        for (final part in parts) {
          await store.addDivide(december, percent(part));
        }
        final record = store.record(december);
        expect(record.unallocated, 0, reason: '$parts of $income');

        final before = {for (final d in record.divides) d.id: d.cents};
        await store.orderDivides([
          for (final d in record.divides.reversed) d.id,
        ]);
        expect({
          for (final d in store.record(december).divides) d.id: d.cents,
        }, before);
      }
    }
  });

  test('sub-items are added up and may need too much', () async {
    final store = await openStore();
    await store.addDivide(december, food);
    DivideRecord divide() => store.record(december).divides.single;
    await store.addSubItem(divide().id, ' Rice ', 20000);
    await store.addSubItem(divide().id, 'Fruit', 10000);
    expect(divide().items.first.name, 'Rice');
    expect(divide().left, 0);
    expect(divide().overBy, 0);
    await store.updateSubItem(divide().items.last.id, 'Fruit', 10001);
    expect(divide().overBy, 1);
    await store.deleteSubItem(divide().items.first.id);
    expect(divide().itemsTotal, 10001);
  });

  test('an Auto divide is always the total of its sub-items', () async {
    final store = await openStore();
    await store.saveSalary(december, 100000);
    await store.addDivide(december, auto);
    DivideRecord divide() => store.record(december).divides.single;
    int unallocated() => store.record(december).unallocated;
    expect(divide().notSet, isTrue);
    expect(divide().remaining, isNull);
    expect(unallocated(), 100000);

    await store.addSubItem(divide().id, 'Bus', null);
    await store.addSubItem(divide().id, 'Train', null);
    expect(divide().notSet, isTrue);
    expect(divide().emptyItems, 2);
    expect(unallocated(), 100000);

    final [bus, train] = divide().items;
    await store.updateSubItem(bus.id, 'Bus', 3000);
    expect((divide().cents, divide().notSet), (3000, false));
    await store.setSubItemAmounts({bus.id: 1000, train.id: 4000});
    expect((divide().cents, unallocated()), (5000, 95000));
    expect((divide().left, divide().overBy), (0, 0));
    await store.updateSubItem(train.id, 'Train', null);
    expect(divide().cents, 1000);
    await store.deleteSubItem(bus.id);
    expect(divide().notSet, isTrue);
    expect(unallocated(), 100000);
  });

  test('costs on an empty sub-item never count as overspent', () async {
    final store = await openStore();
    await store.addDivide(december, auto);
    DivideRecord divide() => store.record(december).divides.single;
    await store.addSubItem(divide().id, 'Bus', null);
    await store.addSubItem(divide().id, 'Train', null);
    final [bus, train] = divide().items;
    Future<void> spend(int cents, SubItem? item) => store.addEntry(
      EntryDetails(
        month: december,
        day: testDay,
        cents: cents,
        divide: divide().id,
        item: item?.id,
      ),
    );
    await spend(700, bus);
    expect((divide().spent, divide().isOverspent), (700, false));
    await store.updateSubItem(train.id, 'Train', 500);
    expect(divide().spentUnplanned, 700);
    expect((divide().remaining, divide().isOverspent), (500, false));
    // The totals still have all of it.
    expect(store.record(december).spent, 700);

    // Money for the others can be overspent as before.
    await spend(400, train);
    await spend(101, null);
    expect((divide().remaining, divide().isOverspent), (-1, true));
    await store.updateSubItem(bus.id, 'Bus', 701);
    expect(divide().spentUnplanned, 0);
    expect(divide().remaining, 0);
  });

  test('a copy of an Auto divide is Auto, with its empty sub-items', () async {
    final store = await openStore();
    await store.addDivide(november, auto);
    final id = store.record(november).divides.single.id;
    await store.addSubItem(id, 'Bus', 3000);
    await store.addSubItem(id, 'Train', null);
    final past = snapshot(store, november);
    await store.copyDivides(november, december);
    final copy = store.record(december).divides.single;
    expect(copy.isAuto, isTrue);
    expect([for (final item in copy.items) item.cents], [3000, null]);
    await store.updateSubItem(copy.items.last.id, 'Train', 500);
    expect(store.record(december).divides.single.cents, 3500);
    expect(snapshot(store, november), past);
  });

  test('a divide can change between fixed and percentage', () async {
    final store = await openStore();
    await store.saveSalary(december, 100000);
    await store.addDivide(december, food);
    final id = store.record(december).divides.single.id;
    await store.updateDivide(id, savings);
    expect(store.record(december).divides.single.percent, 2000);
    expect(store.record(december).divides.single.cents, 20000);
    await store.updateDivide(id, food);
    expect(store.record(december).divides.single.percent, isNull);
    expect(store.record(december).divides.single.cents, 30000);
    await store.updateDivide(id, auto);
    expect(store.record(december).divides.single.notSet, isTrue);
    await store.updateDivide(id, savings);
    expect(store.record(december).divides.single.cents, 20000);
  });

  test('a copy follows the new salary and never touches the past', () async {
    final store = await openStore();
    await store.saveSalary(november, 100000);
    await store.addDivide(november, food);
    await store.addDivide(november, savings);
    final [first, second] = store.record(november).divides;
    await store.addSubItem(first.id, 'Rice', 100);
    await store.addSubItem(first.id, 'Fruit', 200);
    await store.orderDivides([second.id, first.id]);
    final past = snapshot(store, november);

    await store.saveSalary(december, 200000);
    await store.copyDivides(november, december);
    // A second copy must not double them.
    await store.copyDivides(november, december);
    final [copiedSavings, copiedFood] = store.record(december).divides;
    expect(copiedSavings.name, 'Savings');
    expect(copiedSavings.colour, savings.colour);
    expect(copiedSavings.icon, savings.icon);
    expect(copiedSavings.cents, 40000);
    expect(copiedFood.cents, 30000);
    expect([for (final i in copiedFood.items) i.name], ['Rice', 'Fruit']);
    expect(snapshot(store, november), past);

    // Every kind of change in the new month.
    await store.updateSubItem(copiedFood.items.first.id, 'Bread', 5);
    await store.deleteSubItem(copiedFood.items.last.id);
    await store.addSubItem(copiedFood.id, 'Tea', 9);
    await store.updateDivide(copiedSavings.id, percent(100));
    await store.orderDivides([copiedFood.id, copiedSavings.id]);
    await store.saveSalary(december, 5);
    await store.deleteDivide(copiedFood.id);
    await store.deleteDivide(copiedSavings.id);
    await store.removeSalary(december);
    expect(store.record(december).divides, isEmpty);
    expect(snapshot(store, november), past);
  });

  test('the newest earlier month is the one to copy', () async {
    final store = await openStore();
    expect(store.monthToCopy(december), isNull);
    await store.addDivide(const Month(2025, 3), food);
    await store.addDivide(october, food);
    await store.addDivide(const Month(2027, 1), food);
    expect(store.monthToCopy(december), october);
    expect(store.monthToCopy(october), const Month(2025, 3));
  });

  test('deleting a divide deletes its sub-items', () async {
    final db = memoryDatabase();
    final store = AppStore(open: () => db, now: () => testDay);
    await store.load();
    await store.addDivide(december, food);
    final id = store.record(december).divides.single.id;
    await store.addSubItem(id, 'Rice', 100);
    await store.deleteDivide(id);
    expect(await db.select(db.subItems).get(), isEmpty);
  });

  test('the database refuses divides that make no sense', () async {
    final store = await openStore();
    await expectLater(store.addDivide(december, percent(0)), throwsException);
    await expectLater(
      store.addDivide(december, percent(10001)),
      throwsException,
    );
    const both = DivideDetails(
      name: 'Both',
      icon: DivideIcon.wallet,
      colour: DivideColour.grey,
      kind: DivideKind.spending,
      fixedCents: 1,
      percentPoints: 1,
    );
    await expectLater(store.addDivide(december, both), throwsException);
    expect(store.record(december).divides, isEmpty);
  });

  test('percentages are written without needless zeros', () {
    expect(formatPercent(2500), '25%');
    expect(formatPercent(1250), '12.5%');
    expect(formatPercent(1205), '12.05%');
    expect(formatPercent(1), '0.01%');
    expect(formatPercent(10000), '100%');
  });
}
