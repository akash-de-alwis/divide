import '../util/month.dart';
import 'app_database.dart';
import 'divide_record.dart';

/// Everything saved for one month. Totals are always worked out from the
/// entries, never stored, so they cannot disagree with them.
class MonthRecord {
  MonthRecord(
    this.month, {
    this.salary,
    this.salaryAddedAt,
    this.incomes = const [],
    List<(Divide, List<SubItem>)> divides = const [],
  }) {
    this.divides = shareOut(total, divides);
  }

  final Month month;

  /// Whole cents, or null when the salary has not been added.
  final int? salary;
  final DateTime? salaryAddedAt;

  /// Extra income, newest first.
  final List<Income> incomes;

  /// In the owner's order, with percentages worked out from [total].
  late final List<DivideRecord> divides;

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
      monthsWithIncome = records.where((r) => r.total > 0).length;

  final int salary;
  final int extra;
  final int monthsWithIncome;

  int get total => salary + extra;

  /// Average of the months that have income, rounded to the nearest cent.
  int get average => monthsWithIncome == 0
      ? 0
      : (total + monthsWithIncome ~/ 2) ~/ monthsWithIncome;
}
