import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/data/log_line.dart';
import 'package:divide/util/month.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const november = Month(2026, 11);
const december = Month(2026, 12);

EntryDetails cost(
  int cents, {
  int? divide,
  int? item,
  int day = 25,
  bool isReturn = false,
  String note = '',
  Month month = december,
}) => EntryDetails(
  month: month,
  day: DateTime(2026, 12, day),
  cents: cents,
  divide: divide,
  item: item,
  isReturn: isReturn,
  note: note,
);

void main() {
  late AppStore store;
  DivideRecord divide(int i) => store.record(december).divides[i];

  setUp(() async {
    store = await openStore();
    await store.saveSalary(december, 100000);
    await store.addDivide(december, food);
    await store.addDivide(december, savings);
  });

  test('planned, spent and left follow every entry', () async {
    await store.addSubItem(divide(0).id, 'Rice', 10000);
    final rice = divide(0).items.single;
    await store.addEntry(cost(4000, divide: divide(0).id, item: rice.id));
    await store.addEntry(cost(1000, divide: divide(0).id));
    await store.addEntry(cost(500));
    expect(divide(0).spent, 5000);
    expect(divide(0).spentOn(rice), 4000);
    expect(divide(0).remaining, 25000);
    expect(divide(0).isOverspent, isFalse);
    expect(store.record(december).spent, 5500);
    expect(store.record(december).remaining, 94500);

    await store.addEntry(cost(25000, divide: divide(0).id));
    expect(divide(0).remaining, 0);
    expect(divide(0).isOverspent, isFalse);
    await store.addEntry(cost(1, divide: divide(0).id));
    expect(divide(0).remaining, -1);
    expect(divide(0).isOverspent, isTrue);
  });

  test('savings go in and out, and are never overspent', () async {
    await store.addEntry(cost(50000, divide: divide(1).id));
    expect(divide(1).remaining, -30000);
    expect(divide(1).isOverspent, isFalse);
    await store.addEntry(cost(60000, divide: divide(1).id, isReturn: true));
    expect(divide(1).spent, -10000);
    expect(store.record(december).saved, -10000);
    expect(store.record(december).spent, 0);
    expect(store.record(december).remaining, 110000);
  });

  test('a percentage without income is not overspent', () async {
    await store.addDivide(november, savings);
    final id = store.record(november).divides.single.id;
    await store.updateDivide(
      id,
      DivideDetails(
        name: food.name,
        icon: food.icon,
        colour: food.colour,
        kind: food.kind,
        isPercent: true,
        amount: 1000,
      ),
    );
    await store.addEntry(cost(500, divide: id, month: november));
    final record = store.record(november).divides.single;
    expect(record.remaining, isNull);
    expect(record.isOverspent, isFalse);
  });

  test('undo brings back exactly what was there', () async {
    await store.addSubItem(divide(0).id, 'Rice', 10000);
    final full = await store.addEntry(
      cost(
        700,
        divide: divide(0).id,
        item: divide(0).items.single.id,
        note: 'x',
      ),
    );
    final empty = await store.addEntry(cost(900));
    final before = store.record(december).entries;

    // Columns that were empty must become empty again.
    await store.updateEntry(empty, cost(1, divide: divide(0).id, note: 'y'));
    await store.restoreEntry(before.last);
    expect(store.record(december).entries, before);

    await store.deleteEntry(full);
    await store.restoreEntry(before.first);
    expect(store.record(december).entries, before);
  });

  test(
    'removing a divide or sub-item keeps the money that was spent',
    () async {
      await store.addSubItem(divide(0).id, 'Rice', 10000);
      await store.addEntry(
        cost(700, divide: divide(0).id, item: divide(0).items.single.id),
      );
      await store.deleteSubItem(divide(0).items.single.id);
      expect(divide(0).spent, 700);
      expect(store.record(december).entries.single.item, isNull);
      await store.addSubItem(divide(0).id, 'Tea', 10000);
      await store.updateEntry(
        store.record(december).entries.single.id,
        cost(700, divide: divide(0).id, item: divide(0).items.single.id),
      );
      await store.deleteDivide(divide(0).id);
      final entry = store.record(december).entries.single;
      expect((entry.divide, entry.item, entry.cents), (null, null, 700));
      expect(store.record(december).remaining, 99300);
    },
  );

  test('a cost can be the first thing in a month, and is not copied', () async {
    await store.addEntry(cost(5, month: const Month(2027, 1)));
    expect(store.record(const Month(2027, 1)).remaining, -5);
    await store.addEntry(cost(5, divide: divide(0).id));
    await store.copyDivides(december, const Month(2027, 1));
    expect(store.record(const Month(2027, 1)).divides.first.spent, 0);
    expect(store.record(const Month(2027, 1)).entries, hasLength(1));
  });

  test('the database refuses an entry without money', () async {
    await expectLater(store.addEntry(cost(0)), throwsException);
    await expectLater(store.addEntry(cost(-5)), throwsException);
    expect(store.record(december).entries, isEmpty);
  });

  test('the divides used most come first, also from last month', () async {
    List<String> names() => [for (final d in store.mostUsed(december)) d.name];
    expect(names(), ['Food', 'Savings']);
    await store.copyDivides(december, november);
    await store.addDivide(november, savings);
    final old = store.record(november).divides;
    if (old.isNotEmpty) {
      await store.addEntry(cost(5, divide: old.last.id, month: november));
    }
    expect(names(), ['Savings', 'Food']);
    await store.addEntry(cost(5, divide: divide(0).id));
    expect(names(), ['Food', 'Savings']);
  });

  test('the list is newest day first, then newest added', () async {
    await store.addIncome(december, 10, 'Bonus');
    await store.addEntry(cost(1, day: 3));
    await store.addEntry(cost(2));
    await store.addEntry(cost(3));
    await store.addEntry(cost(4, day: 24));
    expect(
      [for (final line in store.record(december).lines) line.change],
      [-3, -2, 10, 100000, -4, -1],
    );
  });

  test('search finds names, notes, days and amounts', () async {
    await store.addEntry(
      cost(125050, divide: divide(0).id, note: 'Lunch with Amma'),
    );
    final line = store.record(december).lines.first;
    for (final search in [
      '', ' ', 'food', 'LUNCH', 'amma food', '1250', '1,250.50', '25 dec', //
      '2026',
    ]) {
      expect(matchesSearch(line, search), isTrue, reason: search);
    }
    expect(matchesSearch(line, 'food dinner'), isFalse);
    expect(matchesSearch(line, '1251'), isFalse);
  });

  test('days are saved as numbers and written short', () {
    expect(dayId(DateTime(2026, 2, 3)), 20260203);
    expect(dayFromId(20260203), DateTime(2026, 2, 3));
    final today = DateTime(2027, 1, 1);
    expect(shortDay(today, today), 'Today');
    expect(shortDay(DateTime(2026, 12, 31), today), 'Yesterday');
    expect(shortDay(DateTime(2026, 12, 30), today), '30 Dec 2026');
    expect(shortDay(DateTime(2027, 3, 2), today), '2 Mar');
  });
}
