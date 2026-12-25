import '../util/money.dart';
import '../util/month.dart';
import 'app_database.dart';
import 'app_store.dart';
import 'divide_record.dart';
import 'log_line.dart';
import 'month_record.dart';

/// The entries of a divide that belong to one sub-item, or to none.
class ItemReport {
  ItemReport(this.item, this.lines);

  final SubItem? item;

  /// Newest first.
  final List<EntryLine> lines;

  late final int spent = spentIn(lines.map((line) => line.entry));
}

/// A divide with its entries sorted into its sub-items.
class DivideReport {
  DivideReport(this.divide, List<EntryLine> lines) {
    final items = divide?.items ?? const <SubItem>[];
    final known = {for (final item in items) item.id};
    final rest = [
      for (final line in lines)
        if (!known.contains(line.entry.item)) line,
    ];
    this.items = [
      for (final item in items)
        ItemReport(item, [
          for (final line in lines)
            if (line.entry.item == item.id) line,
        ]),
      if (rest.isNotEmpty) ItemReport(null, rest),
    ];
  }

  /// Null for the entries that belong to no divide.
  final DivideRecord? divide;

  /// Every sub-item, then the entries without one if there are any.
  late final List<ItemReport> items;

  late final int spent = items.fold(0, (sum, item) => sum + item.spent);
  bool get hasEntries => items.any((item) => item.lines.isNotEmpty);
}

/// How one amount moved since the month before.
class Change {
  const Change(this.name, {required this.before, required this.now});

  final String name;
  final int before;
  final int now;

  /// For example "Transport up 12%".
  String get title {
    if (now == before) return '$name unchanged';
    final way = now > before ? 'up' : 'down';
    // A percentage of nothing, or of money that came back, means nothing.
    if (before <= 0 || now < 0) return '$name $way';
    final percent = percentOf((now - before).abs(), before);
    if (percent == 0) return '$name $way less than 1%';
    // Rounding must not claim that everything is gone.
    final shown = percent == 100 && now > 0 && now < before ? 99 : percent;
    return '$name $way ${groupDigits('$shown')}%';
  }
}

/// Everything the report of one month shows, on the screen and in the PDF.
class MonthReport {
  MonthReport(this.record, this.previous, {required this.savedInAll});

  factory MonthReport.of(AppStore store, Month month) => MonthReport(
    store.record(month),
    store.record(month + -1),
    savedInAll: store.records.fold(0, (sum, r) => sum + r.saved),
  );

  final MonthRecord record;

  /// The month before.
  final MonthRecord previous;

  /// Savings of every month together.
  final int savedInAll;

  Month get month => record.month;

  /// Every divide in the owner's order, then the entries without a divide if
  /// there are any.
  late final List<DivideReport> divides = () {
    final lines = <int?, List<EntryLine>>{};
    for (final line in record.lines) {
      if (line is EntryLine) (lines[line.divide?.id] ??= []).add(line);
    }
    return [
      for (final divide in record.divides)
        DivideReport(divide, lines[divide.id] ?? const []),
      if (lines[null] case final rest?) DivideReport(null, rest),
    ];
  }();

  /// What the shares of the divides are measured against: the income, or the
  /// whole plan when that is larger.
  int get whole {
    final planned = record.divided();
    return planned > record.total ? planned : record.total;
  }

  /// Income, spent, saved and every divide against the month before. Divides
  /// are matched by name, because every month has its own.
  late final List<Change> changes = () {
    Map<String, int> byName(MonthRecord record) {
      final sums = <String, int>{};
      for (final divide in record.divides) {
        sums[divide.name] = (sums[divide.name] ?? 0) + divide.spent;
      }
      return sums;
    }

    int loose(MonthRecord record) =>
        spentIn(record.entries.where((entry) => entry.divide == null));

    final now = byName(record);
    final before = byName(previous);
    return [
      Change('Income', before: previous.total, now: record.total),
      Change('Total spent', before: previous.spent, now: record.spent),
      Change('Total saved', before: previous.saved, now: record.saved),
      for (final name in {...now.keys, ...before.keys})
        Change(name, before: before[name] ?? 0, now: now[name] ?? 0),
      Change('No divide', before: loose(previous), now: loose(record)),
    ].where((change) => change.before != 0 || change.now != 0).toList();
  }();
}

/// Income and spending of one week of a month.
typedef WeekSums = ({String short, String long, int income, int spent});

/// Splits a month into weeks: days 1–7, 8–14 and so on.
///
/// Money can count for a month although its day is outside it, such as a
/// salary that came early. Those days get a bar of their own at the start or
/// end, so the bars always add up to the month.
List<WeekSums> weeksOf(MonthRecord record) {
  final month = record.month;
  final days = DateTime(month.year, month.month + 1, 0).day;
  final weeks = (days + 6) ~/ 7;
  // Place 0 is before the month and the last place is after it.
  final income = List.filled(weeks + 2, 0);
  final spent = List.filled(weeks + 2, 0);
  final used = List.filled(weeks + 2, false);
  for (final line in record.lines) {
    final place = switch (Month.of(line.day).compareTo(month)) {
      < 0 => 0,
      > 0 => weeks + 1,
      _ => (line.day.day + 6) ~/ 7,
    };
    if (line is! EntryLine) {
      income[place] += line.change;
    } else if (!line.isSavings) {
      spent[place] -= line.change;
    } else {
      continue;
    }
    used[place] = true;
  }
  String range(int week) {
    final first = week * 7 - 6;
    final last = week * 7 > days ? days : week * 7;
    return first == last ? '$first' : '$first–$last';
  }

  return [
    for (var i = 0; i < weeks + 2; i++)
      if (i > 0 && i <= weeks || used[i])
        (
          short: switch (i) {
            0 => 'Before',
            _ when i > weeks => 'After',
            _ => range(i),
          },
          long: switch (i) {
            0 => 'Before ${month.name}',
            _ when i > weeks => 'After ${month.name}',
            _ => '${range(i)} ${month.name}',
          },
          income: income[i],
          spent: spent[i],
        ),
  ];
}
