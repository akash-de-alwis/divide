import 'package:flutter/foundation.dart' show listEquals;

import '../util/month.dart';
import 'app_database.dart';
import 'divide_record.dart';
import 'month_record.dart';

/// A sub-item without a month. Without [cents] its cost is not known yet.
typedef ItemPlan = ({String name, int? cents});

/// A divide that belongs to no month yet: one of a template, or one that is
/// still being looked over.
class DividePlan {
  const DividePlan(this.details, [this.items = const []]);

  final DivideDetails details;

  /// Oldest first.
  final List<ItemPlan> items;

  bool isSameAs(DividePlan other) {
    final (a, b) = (details, other.details);
    return a.name == b.name &&
        a.icon == b.icon &&
        a.colour == b.colour &&
        a.kind == b.kind &&
        a.fixedCents == b.fixedCents &&
        a.percentPoints == b.percentPoints &&
        listEquals(items, other.items);
  }
}

/// Whether both would make the same divides in the same order.
bool samePlans(List<DividePlan> a, List<DividePlan> b) =>
    a.length == b.length &&
    a.indexed.every((plan) => plan.$2.isSameAs(b[plan.$1]));

/// The divides of a month without what was spent on them.
List<DividePlan> plansOf(List<DivideRecord> divides) => [
  for (final divide in divides)
    DividePlan(
      DivideDetails(
        name: divide.name,
        icon: divide.icon,
        colour: divide.colour,
        kind: divide.kind,
        fixedCents: divide.saved.fixedCents,
        percentPoints: divide.percent,
      ),
      [for (final item in divide.items) (name: item.name, cents: item.cents)],
    ),
];

/// The [plans] that [divides] does not have yet, matched by name. When a
/// template has two with one name, each needs a divide of its own.
List<DividePlan> missingPlans(
  List<DividePlan> plans,
  Iterable<DivideRecord> divides,
) {
  final names = [for (final divide in divides) _key(divide.name)];
  return [
    for (final plan in plans)
      if (!names.remove(_key(plan.details.name))) plan,
  ];
}

/// Divides with the same key count as the same one.
String _key(String name) => name.trim().toLowerCase();

/// The ids of a month's divides after some were replaced: the [added] ones in
/// their order, with each of the [kept] ones where the [template] has its name.
/// Those it does not have come last.
List<int> mergeOrder(
  List<String> template,
  List<({int id, String name})> kept,
  List<({int id, String name})> added,
) {
  final names = <String?>[for (final name in template) _key(name)];
  // Each place is given away once, because names can be there twice.
  int placeOf(String name) {
    final place = names.indexOf(_key(name));
    if (place < 0) return names.length;
    names[place] = null;
    return place;
  }

  final keptPlaces = [for (final d in kept) (id: d.id, place: placeOf(d.name))];
  final order = [for (final d in added) (id: d.id, place: placeOf(d.name))];
  for (final divide in keptPlaces) {
    final next = divide.place == names.length
        ? -1
        : order.indexWhere((other) => other.place > divide.place);
    order.insert(next < 0 ? order.length : next, divide);
  }
  return [for (final divide in order) divide.id];
}

/// Ids of divides that are not saved begin here, so they never meet a real one
/// and come last when cents are shared out, just as they will once saved.
const _firstPlanId = 1 << 40;

/// The id that the plan at [index] has in a [planMonth].
int planId(int index) => _firstPlanId + index;

/// How [month] would look with [income], the divides it keeps and [plans]
/// after them. Nothing of it is saved.
MonthRecord planMonth(
  Month month,
  List<DividePlan> plans, {
  int income = 0,
  List<DivideRecord> kept = const [],
}) {
  var item = _firstPlanId;
  return MonthRecord(
    month,
    salary: income == 0 ? null : income,
    divides: [
      for (final divide in kept)
        (divide: divide.saved, items: divide.items, entries: divide.entries),
      for (final (i, DividePlan(:details, :items)) in plans.indexed)
        (
          divide: Divide(
            id: planId(i),
            month: month.id,
            position: kept.length + i,
            name: details.name,
            icon: details.icon,
            colour: details.colour,
            kind: details.kind,
            fixedCents: details.fixedCents,
            percentPoints: details.percentPoints,
          ),
          items: [
            for (final (:name, :cents) in items)
              SubItem(id: item++, divide: planId(i), name: name, cents: cents),
          ],
          entries: const [],
        ),
    ],
  );
}

/// A saved template with its divides in order.
class TemplateRecord {
  const TemplateRecord(this.saved, this.divides);

  final Template saved;
  final List<DividePlan> divides;

  int get id => saved.id;
  String get name => saved.name;
  bool get isDefault => saved.isDefault;
}

/// Puts the templates in [data] together, the default first and then the
/// oldest.
List<TemplateRecord> templateRecords(SavedData data) {
  final templates = [...data.templates]
    ..sort(
      (a, b) => a.isDefault == b.isDefault
          ? a.id.compareTo(b.id)
          : (a.isDefault ? -1 : 1),
    );
  final divides = [...data.templateDivides]
    ..sort((a, b) => a.position.compareTo(b.position));
  final items = [...data.templateItems]..sort((a, b) => a.id.compareTo(b.id));
  return [
    for (final template in templates)
      TemplateRecord(template, [
        for (final divide in divides)
          if (divide.template == template.id)
            DividePlan(
              DivideDetails(
                name: divide.name,
                icon: divide.icon,
                colour: divide.colour,
                kind: divide.kind,
                fixedCents: divide.fixedCents,
                percentPoints: divide.percentPoints,
              ),
              [
                for (final item in items)
                  if (item.divide == divide.id)
                    (name: item.name, cents: item.cents),
              ],
            ),
      ]),
  ];
}
