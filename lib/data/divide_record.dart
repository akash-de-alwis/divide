import '../util/money.dart';
import 'app_database.dart';
import 'divide_look.dart';

/// What the owner chooses for a divide.
class DivideDetails {
  const DivideDetails({
    required this.name,
    required this.icon,
    required this.colour,
    required this.kind,
    required this.isPercent,
    required this.amount,
  });

  final String name;
  final DivideIcon icon;
  final DivideColour colour;
  final DivideKind kind;
  final bool isPercent;

  /// Whole cents, or hundredths of a percent when [isPercent].
  final int amount;
}

/// A saved divide with its amount for the month.
class DivideRecord {
  const DivideRecord(this.saved, this.cents, this.items);

  final Divide saved;

  /// Whole cents, worked out from the income when it is a percentage.
  final int cents;

  /// Oldest first.
  final List<SubItem> items;

  int get id => saved.id;
  String get name => saved.name;
  DivideIcon get icon => saved.icon;
  DivideColour get colour => saved.colour;
  DivideKind get kind => saved.kind;

  /// Hundredths of a percent, or null for a fixed amount.
  int? get percent => saved.percentPoints;

  int get itemsTotal => items.fold(0, (sum, item) => sum + item.cents);

  /// Money not given to a sub-item. Below zero when they need too much.
  int get left => cents - itemsTotal;

  /// How much more than the divide its sub-items need. Zero while the amount
  /// is unknown, which is a percentage of a month without income.
  int get overBy => cents > 0 && left < 0 ? -left : 0;
}

/// Works out the amount of every divide from the month's [income].
///
/// Each percentage is rounded down, then the cents this drops are handed back
/// one by one, largest dropped part first. So 100% of an income is always all
/// of it, and never a cent more.
List<DivideRecord> shareOut(int income, List<(Divide, List<SubItem>)> divides) {
  final percents = [
    for (final (divide, _) in divides)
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
    for (final (divide, items) in divides)
      DivideRecord(divide, divide.fixedCents ?? shares[divide.id]!, items),
  ];
}
