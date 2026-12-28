import '../util/month.dart';
import 'app_database.dart';
import 'divide_record.dart';
import 'log_line.dart';

/// Everything saved for one month. Totals are always worked out from the
/// entries, never stored, so they cannot disagree with them.
class MonthRecord {
  MonthRecord(
    this.month, {
    this.salary,
    this.salaryAddedAt,
    this.template,
    this.incomes = const [],
    this.entries = const [],
    List<DivideRow> divides = const [],
  }) {
    this.divides = shareOut(total, divides);
  }

  final Month month;

  /// Whether nothing at all was added or planned.
  bool get isEmpty =>
      salary == null && incomes.isEmpty && entries.isEmpty && divides.isEmpty;

  /// Whole cents, or null when the salary has not been added.
  final int? salary;
  final DateTime? salaryAddedAt;

  /// Id of the template the divides came from.
  final int? template;

  /// Extra income, newest first.
  final List<Income> incomes;

  /// In the owner's order, with percentages worked out from [total].
  late final List<DivideRecord> divides;

  /// Everything spent or saved, including what belongs to no divide.
  final List<Entry> entries;

  /// Entries and income together, newest first.
  late final List<LogLine> lines = logLines(this);

  /// Money that went to savings, less what was taken out.
  int get saved =>
      divides.fold(0, (sum, d) => d.isSavings ? sum + d.spent : sum);

  /// Everything else that went out.
  int get spent => spentIn(entries) - saved;

  /// Income that was neither spent nor saved.
  int get remaining => total - spent - saved;

  int get extra => incomes.fold(0, (sum, income) => sum + income.cents);
  int get total => (salary ?? 0) + extra;

  /// Income given to divides, optionally only those of one [kind].
  int divided([DivideKind? kind]) => divides.fold(
    0,
    (sum, d) => kind == null || d.kind == kind ? sum + d.cents : sum,
  );

  /// Income not given to any divide. Below zero when too much was divided.
  int get unallocated => total - divided();

  /// How much more than the income was divided. Zero while there is no income,
  /// because a month may be planned before the salary arrives.
  int get overBy => total > 0 && unallocated < 0 ? -unallocated : 0;
}

/// The sums of several months.
class IncomeSummary {
  IncomeSummary(Iterable<MonthRecord> records)
    : salary = records.fold(0, (sum, r) => sum + (r.salary ?? 0)),
      extra = records.fold(0, (sum, r) => sum + r.extra),
      spent = records.fold(0, (sum, r) => sum + r.spent),
      saved = records.fold(0, (sum, r) => sum + r.saved),
      monthsWithIncome = records.where((r) => r.total > 0).length;

  final int salary;
  final int extra;
  final int spent;
  final int saved;
  final int monthsWithIncome;

  int get total => salary + extra;

  /// Income that was neither spent nor saved.
  int get remaining => total - spent - saved;

  /// Average of the months that have income, rounded to the nearest cent.
  int get average => monthsWithIncome == 0
      ? 0
      : (total + monthsWithIncome ~/ 2) ~/ monthsWithIncome;
}
