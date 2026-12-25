import '../util/month.dart';
import 'app_database.dart';
import 'divide_record.dart';
import 'month_record.dart';

/// One line in the list of everything that came in and went out.
sealed class LogLine {
  const LogLine(this.month, this.day);

  /// The month it is counted in.
  final Month month;

  /// The day it happened.
  final DateTime day;

  /// What it adds to the money remaining, so costs are below zero.
  int get change;
  String get title;
  String get note;
}

/// A cost, or money moved into or out of savings.
class EntryLine extends LogLine {
  EntryLine(this.entry, this.divide)
    : super(Month.fromId(entry.month), dayFromId(entry.day));

  final Entry entry;

  /// Null when it belongs to none.
  final DivideRecord? divide;

  bool get isSavings => divide?.isSavings ?? false;

  @override
  int get change => entry.isReturn ? entry.cents : -entry.cents;

  @override
  String get title {
    final divide = this.divide;
    if (divide == null) return 'No divide';
    for (final item in divide.items) {
      if (item.id == entry.item) return '${divide.name} • ${item.name}';
    }
    return divide.name;
  }

  @override
  String get note => entry.note;
}

class IncomeLine extends LogLine {
  IncomeLine(this.income)
    : super(Month.fromId(income.month), _dateOnly(income.addedAt.toLocal()));

  final Income income;

  @override
  int get change => income.cents;

  @override
  String get title => income.note.isEmpty ? 'Extra income' : income.note;

  /// Already the title.
  @override
  String get note => '';
}

class SalaryLine extends LogLine {
  SalaryLine(Month month, this.cents, DateTime addedAt)
    : super(month, _dateOnly(addedAt));

  final int cents;

  @override
  int get change => cents;

  @override
  String get title => 'Salary';

  @override
  String get note => '';
}

DateTime _dateOnly(DateTime time) => DateTime(time.year, time.month, time.day);

/// Everything saved for one month, newest day first. On the same day, what
/// was added last comes first and income comes after the entries.
List<LogLine> logLines(MonthRecord record) {
  final divides = {for (final divide in record.divides) divide.id: divide};
  final lines = <LogLine>[
    for (final entry in record.entries.reversed)
      EntryLine(entry, divides[entry.divide]),
    for (final income in record.incomes) IncomeLine(income),
    if (record.salary case final salary?)
      SalaryLine(record.month, salary, record.salaryAddedAt!),
  ];
  // Equal days keep the order above, which sorting alone does not promise.
  final order = lines.indexed.toList()
    ..sort((a, b) {
      final byDay = b.$2.day.compareTo(a.$2.day);
      return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
    });
  return [for (final (_, line) in order) line];
}

/// Which lines of the list to show.
enum LogKind {
  all('All'),
  costs('Costs'),
  savings('Savings'),
  income('Income');

  const LogKind(this.label);
  final String label;

  bool includes(LogLine line) => switch (this) {
    all => true,
    costs => line is EntryLine && !line.isSavings,
    savings => line is EntryLine && line.isSavings,
    income => line is! EntryLine,
  };
}

/// Whether [line] has every word of [search] in its title, note, date or
/// amount. Amounts are found with or without commas.
bool matchesSearch(LogLine line, String search) {
  final words = search.toLowerCase().split(RegExp(r'\s+'));
  if (words.every((word) => word.isEmpty)) return true;
  final cents = line.change.abs();
  final text = [
    line.title,
    line.note,
    formatDay(line.day),
    '${line.day.year}',
    '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}',
  ].join(' ').toLowerCase();
  return words.every(
    (word) => text.contains(word) || text.contains(word.replaceAll(',', '')),
  );
}
