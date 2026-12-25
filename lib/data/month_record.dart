import '../util/month.dart';
import 'app_database.dart';

/// Everything saved for one month. Totals are always worked out from the
/// entries, never stored, so they cannot disagree with them.
class MonthRecord {
  const MonthRecord(
    this.month, {
    this.salary,
    this.salaryAddedAt,
    this.incomes = const [],
  });

  final Month month;

  /// Whole cents, or null when the salary has not been added.
  final int? salary;
  final DateTime? salaryAddedAt;

  /// Extra income, newest first.
  final List<Income> incomes;

  int get extra => incomes.fold(0, (sum, income) => sum + income.cents);
  int get total => (salary ?? 0) + extra;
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
