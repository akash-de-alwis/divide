import 'dart:math';

import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_look.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/data/month_record.dart';
import 'package:divide/data/month_report.dart';
import 'package:divide/report/report_pdf.dart';
import 'package:divide/util/month.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const november = Month(2026, 11);
const december = Month(2026, 12);

DivideDetails details(
  String name, {
  DivideKind kind = DivideKind.spending,
  int? fixedCents,
  int? percentPoints,
}) => DivideDetails(
  name: name,
  icon: DivideIcon.wallet,
  colour: DivideColour.blue,
  kind: kind,
  fixedCents: fixedCents,
  percentPoints: percentPoints,
);

/// Fills two months with chance amounts, down to single cents.
Future<AppStore> randomStore(int seed) async {
  final random = Random(seed);
  final store = await openStore();
  int cents() => 1 + random.nextInt(random.nextBool() ? 99 : 9999999);
  for (final month in [november, december]) {
    if (random.nextInt(5) > 0) await store.saveSalary(month, cents() * 7);
    for (var i = random.nextInt(3); i > 0; i--) {
      await store.addIncome(month, cents(), 'Bonus');
    }
    for (var i = 0; i < 1 + random.nextInt(4); i++) {
      final mode = random.nextInt(3);
      await store.addDivide(
        month,
        details(
          // Names repeat on purpose.
          'Divide ${random.nextInt(4)}',
          kind: random.nextInt(3) == 0
              ? DivideKind.savings
              : DivideKind.spending,
          fixedCents: mode == 1 ? cents() : null,
          percentPoints: mode == 2 ? 1 + random.nextInt(4000) : null,
        ),
      );
      final id = store.record(month).divides.last.id;
      for (var j = random.nextInt(3); j > 0; j--) {
        await store.addSubItem(
          id,
          'Item $j',
          random.nextInt(3) == 0 ? null : cents(),
        );
      }
    }
    for (var i = 0; i < 25; i++) {
      final divides = store.record(month).divides;
      final divide = random.nextInt(5) == 0
          ? null
          : divides[random.nextInt(divides.length)];
      final items = divide?.items ?? [];
      await store.addEntry(
        EntryDetails(
          month: month,
          // Also days before and after the month.
          day: DateTime(2026, month.month, random.nextInt(45) - 6),
          cents: cents(),
          divide: divide?.id,
          item: items.isEmpty || random.nextBool()
              ? null
              : items[random.nextInt(items.length)].id,
          isReturn: random.nextInt(4) == 0,
        ),
      );
    }
    // Removing a divide or a sub-item keeps its entries in the totals.
    if (random.nextBool()) {
      await store.deleteDivide(store.record(month).divides.first.id);
    }
    for (final divide in store.record(month).divides) {
      if (divide.items.isNotEmpty && random.nextBool()) {
        await store.deleteSubItem(divide.items.first.id);
      }
    }
  }
  return store;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFont);

  test('report totals match the entries exactly', () async {
    for (var seed = 0; seed < 40; seed++) {
      final store = await randomStore(seed);
      var savedInAll = 0;
      for (final month in [november, december]) {
        final report = MonthReport.of(store, month);
        final record = report.record;

        // Added up here from the saved rows alone, one by one.
        final savingsIds = {
          for (final divide in record.divides)
            if (divide.saved.kind == DivideKind.savings) divide.saved.id,
        };
        var spent = 0;
        var saved = 0;
        for (final entry in record.entries) {
          final cents = entry.isReturn ? -entry.cents : entry.cents;
          savingsIds.contains(entry.divide) ? saved += cents : spent += cents;
        }
        savedInAll += saved;
        var income = record.salary ?? 0;
        for (final extra in record.incomes) {
          income += extra.cents;
        }
        expect(record.entries, hasLength(25));
        expect(record.total, income);
        expect(record.spent, spent);
        expect(record.saved, saved);
        expect(record.remaining, income - spent - saved);
        var planned = 0;
        for (final divide in record.divides) {
          planned += divide.cents;
          if (!divide.isAuto) continue;
          var total = 0;
          for (final item in divide.items) {
            total += item.cents ?? 0;
          }
          expect(divide.cents, total);
        }
        expect(record.divided(), planned);
        expect(record.unallocated, income - planned);

        // Every entry is in the list of divides exactly once.
        final shown = [
          for (final divide in report.divides)
            for (final item in divide.items)
              for (final line in item.lines) line.entry.id,
        ];
        expect(shown, hasLength(25));
        expect(shown.toSet(), {for (final e in record.entries) e.id});
        expect(
          report.divides.fold(0, (sum, d) => sum + d.spent),
          spent + saved,
        );
        for (final divide in report.divides) {
          if (divide.divide case final own?) expect(divide.spent, own.spent);
          for (final ItemReport(:item, :lines, :spent) in divide.items) {
            expect(lines.every((l) => l.entry.item == item?.id), isTrue);
            if (item != null) expect(spent, divide.divide!.spentOn(item));
          }
        }

        final weeks = weeksOf(record);
        expect(weeks.fold(0, (sum, w) => sum + w.income), income);
        expect(weeks.fold(0, (sum, w) => sum + w.spent), spent);
      }
      expect(MonthReport.of(store, december).savedInAll, savedInAll);
      final year = IncomeSummary(store.records);
      expect(year.saved, savedInAll);
      expect(year.remaining, year.total - year.spent - year.saved);

      // Changes and their old amounts are the two months, name by name.
      final changes = MonthReport.of(store, december).changes;
      final own = changes.where((c) => !c.name.startsWith(RegExp('Total|Inc')));
      final (now, before) = (store.record(december), store.record(november));
      expect(own.fold(0, (s, c) => s + c.now), now.spent + now.saved);
      expect(own.fold(0, (s, c) => s + c.before), before.spent + before.saved);
    }
  });

  test('weeks cover the whole month and days outside it', () async {
    final store = await openStore();
    List<String> shorts(Month month) => [
      for (final week in weeksOf(store.record(month))) week.short,
    ];
    expect(shorts(december), ['1–7', '8–14', '15–21', '22–28', '29–31']);
    expect(shorts(const Month(2027, 2)), hasLength(4));
    expect(shorts(const Month(2028, 2)).last, '29');

    Future<void> spend(DateTime day) =>
        store.addEntry(EntryDetails(month: december, day: day, cents: 100));
    await spend(DateTime(2026, 12, 7));
    await spend(DateTime(2026, 12, 8));
    await spend(DateTime(2026, 12, 31));
    expect(
      [for (final week in weeksOf(store.record(december))) week.spent],
      [100, 100, 0, 0, 100],
    );
    await spend(DateTime(2026, 11, 30));
    await spend(DateTime(2027, 1, 1));
    final weeks = weeksOf(store.record(december));
    expect((weeks.first.short, weeks.first.spent), ('Before', 100));
    expect((weeks.last.long, weeks.last.spent), ('After December', 100));
  });

  test('changes are written in words', () {
    String title(int before, int now) =>
        Change('Transport', before: before, now: now).title;
    expect(title(10000, 11200), 'Transport up 12%');
    expect(title(10000, 7500), 'Transport down 25%');
    expect(title(10000, 10000), 'Transport unchanged');
    expect(title(10000, 0), 'Transport down 100%');
    expect(title(100000, 1), 'Transport down 99%');
    expect(title(100000, 100001), 'Transport up less than 1%');
    expect(title(1, 100001), 'Transport up 10,000,000%');
    // A percentage of nothing, or below it, would mean nothing.
    expect(title(0, 500), 'Transport up');
    expect(title(-500, 500), 'Transport up');
    expect(title(500, -500), 'Transport down');
  });

  test('an unused month has an empty report', () async {
    final store = await openStore();
    final report = MonthReport.of(store, december);
    expect(report.record.isEmpty, isTrue);
    expect(report.divides, isEmpty);
    expect(report.changes, isEmpty);
    await store.addDivide(december, food);
    expect(MonthReport.of(store, december).record.isEmpty, isFalse);
  });

  group('the PDF', () {
    Future<List<int>> make(AppStore store) => buildReportPdf(
      MonthReport.of(store, december),
      currency: store.currency,
      today: testDay,
    );

    test('is made for full, bare and very long months', () async {
      final store = await randomStore(1);
      expect(String.fromCharCodes((await make(store)).take(5)), '%PDF-');

      final bare = await openStore();
      await bare.addDivide(december, savings);
      await bare.addDivide(december, auto);
      final empty = bare.record(december).divides.last.id;
      await bare.addSubItem(empty, 'Bus', null);
      expect(await make(bare), isNotEmpty);

      final many = await openStore();
      await many.saveSalary(december, 99999999999);
      await many.addDivide(december, details('Food', fixedCents: 99999999999));
      await many.addDivide(december, details('More', fixedCents: 99999999999));
      for (var i = 0; i < 400; i++) {
        await many.addEntry(
          EntryDetails(
            month: december,
            day: testDay,
            cents: 99999999999,
            divide: many.record(december).divides.first.id,
            note: 'A note that is as long as the app allows a note to be, 60 c',
          ),
        );
      }
      expect(await make(many), isNotEmpty);
    });

    test('takes names, notes and symbols in any script', () async {
      final store = await openStore();
      await store.saveCurrency('රු');
      await store.saveSalary(december, 5000000);
      await store.addDivide(december, details('ප්‍රවාහන 🚌'));
      await store.addEntry(
        EntryDetails(
          month: december,
          day: testDay,
          cents: 1234,
          divide: store.record(december).divides.single.id,
          note: 'பேருந்து\nand\ttrain',
        ),
      );
      expect(await make(store), isNotEmpty);
    });
  });

  test('entries of a removed divide are listed without one', () async {
    final store = await openStore();
    await store.addDivide(december, food);
    final id = store.record(december).divides.single.id;
    await store.addEntry(
      EntryDetails(month: december, day: testDay, cents: 700, divide: id),
    );
    await store.deleteDivide(id);
    final loose = MonthReport.of(store, december).divides.single;
    expect(loose.divide, isNull);
    expect(loose.spent, 700);
  });
}
