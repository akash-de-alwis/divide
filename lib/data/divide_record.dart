import 'package:drift/drift.dart' show Value;

import '../util/money.dart';
import '../util/month.dart';
import 'app_database.dart';
import 'divide_look.dart';

/// What the owner chooses for a divide. Without [fixedCents] and
/// [percentPoints] it is Auto, the total of its sub-items.
class DivideDetails {
  const DivideDetails({
    required this.name,
    required this.icon,
    required this.colour,
    required this.kind,
    this.fixedCents,
    this.percentPoints,
  });

  final String name;
  final DivideIcon icon;
  final DivideColour colour;
  final DivideKind kind;

  /// Whole cents.
  final int? fixedCents;

  /// Hundredths of a percent.
  final int? percentPoints;

  DivideDetails trimmed() => DivideDetails(
    name: name.trim(),
    icon: icon,
    colour: colour,
    kind: kind,
    fixedCents: fixedCents,
    percentPoints: percentPoints,
  );

  DividesCompanion toColumns() => DividesCompanion(
    name: Value(name.trim()),
    icon: Value(icon),
    colour: Value(colour),
    kind: Value(kind),
    fixedCents: Value(fixedCents),
    percentPoints: Value(percentPoints),
  );
}

/// What the owner chooses for a cost, or for money moved into or out of
/// savings.
class EntryDetails {
  const EntryDetails({
    required this.month,
    required this.day,
    required this.cents,
    this.divide,
    this.item,
    this.isReturn = false,
    this.note = '',
  });

  /// The month whose money it is.
  final Month month;

  /// The day it happened.
  final DateTime day;

  /// Whole cents, above zero.
  final int cents;

  /// Ids of the divide and its sub-item, or null for none.
  final int? divide;
  final int? item;

  /// Whether the money came back, such as out of savings.
  final bool isReturn;
  final String note;
}

/// Adds up money that went out, less the money that came back.
int spentIn(Iterable<Entry> entries) =>
    entries.fold(0, (sum, e) => e.isReturn ? sum - e.cents : sum + e.cents);

/// Adds up the sub-items that have an amount.
int totalOf(Iterable<SubItem> items) =>
    items.fold(0, (sum, item) => sum + (item.cents ?? 0));

extension AutoDivide on Divide {
  bool get isAuto => fixedCents == null && percentPoints == null;
}

/// A divide as saved, with its sub-items and entries.
typedef DivideRow = ({Divide divide, List<SubItem> items, List<Entry> entries});

/// A saved divide with its amount for the month.
class DivideRecord {
  DivideRecord(this.saved, this.cents, this.items, this.entries);

  final Divide saved;

  /// Whole cents, worked out from the income when it is a percentage and from
  /// the sub-items when it is Auto. Zero while it is unknown.
  final int cents;

  /// Oldest first.
  final List<SubItem> items;

  /// What was really spent or saved.
  final List<Entry> entries;

  /// Spent, or put into savings less what was taken out. Below zero when more
  /// came back than went out.
  late final int spent = spentIn(entries);

  /// The same for one sub-item.
  int spentOn(SubItem item) => spentIn(entries.where((e) => e.item == item.id));

  /// Spent on sub-items of an Auto divide that have no amount yet. The plan
  /// does not include them, so they never use up what the others need.
  late final int spentUnplanned = isAuto
      ? items.fold(0, (sum, i) => i.cents == null ? sum + spentOn(i) : sum)
      : 0;

  /// The part of [spent] that the plan is for.
  int get spentOfPlan => spent - spentUnplanned;

  /// Whether [entry] of this divide is part of [spentOfPlan].
  bool isOfPlan(Entry entry) =>
      !isAuto || !items.any((i) => i.cents == null && i.id == entry.item);

  bool get isSavings => kind == DivideKind.savings;

  /// Planned money not spent yet, below zero when more was spent. Null while
  /// the plan is unknown: a percentage of a month without income, or an Auto
  /// divide that is [notSet].
  int? get remaining => cents == 0 ? null : cents - spentOfPlan;

  /// Saving more than planned is never a problem.
  bool get isOverspent => !isSavings && (remaining ?? 0) < 0;

  int get id => saved.id;
  String get name => saved.name;
  DivideIcon get icon => saved.icon;
  DivideColour get colour => saved.colour;
  DivideKind get kind => saved.kind;

  /// Hundredths of a percent, or null when it is not a percentage.
  int? get percent => saved.percentPoints;

  /// Whether the amount is always the total of the sub-items.
  bool get isAuto => saved.isAuto;

  /// Whether it is Auto and no sub-item has an amount yet.
  bool get notSet => isAuto && cents == 0;

  int get itemsTotal => totalOf(items);

  /// How many sub-items have no amount yet.
  int get emptyItems => items.where((item) => item.cents == null).length;

  /// Money not given to a sub-item. Below zero when they need too much.
  int get left => cents - itemsTotal;

  /// How much more than the divide its sub-items need. Zero while the amount
  /// is unknown, which is a percentage of a month without income.
  int get overBy => cents > 0 && left < 0 ? -left : 0;
}

/// Works out the amount of every divide from the month's [income], or from its
/// sub-items when it is Auto.
///
/// Each percentage is rounded down, then the cents this drops are handed back
/// one by one, largest dropped part first. So 100% of an income is always all
/// of it, and never a cent more.
List<DivideRecord> shareOut(int income, List<DivideRow> divides) {
  final percents = [
    for (final (:divide, items: _, entries: _) in divides)
      if (divide.percentPoints case final percent?)
        (
          id: divide.id,
          share: percentShare(income, percent),
          dropped: income * percent % 10000,
          percent: percent,
        ),
  ];
  final all = percents.fold(0, (sum, p) => sum + p.percent);
  final shared = percents.fold(0, (sum, p) => sum + p.share);
  final spare = percentShare(income, all) - shared;
  // Equal parts go by id, so changing the order never moves a cent.
  percents.sort((a, b) {
    final byDropped = b.dropped.compareTo(a.dropped);
    return byDropped != 0 ? byDropped : a.id.compareTo(b.id);
  });
  final shares = {
    for (final (i, p) in percents.indexed) p.id: p.share + (i < spare ? 1 : 0),
  };
  return [
    for (final (:divide, :items, :entries) in divides)
      DivideRecord(
        divide,
        divide.fixedCents ?? shares[divide.id] ?? totalOf(items),
        items,
        entries,
      ),
  ];
}
