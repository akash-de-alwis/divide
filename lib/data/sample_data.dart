/// Made-up figures for the design preview. Replaced by the database later.
library;

import 'package:material_ui/material_ui.dart';

class SubItem {
  const SubItem(this.name, {required this.planned, required this.spent});
  final String name;
  final int planned;
  final int spent;
}

class Divide {
  const Divide(this.name, this.icon, this.items);
  final String name;
  final IconData icon;
  final List<SubItem> items;

  int get planned => items.fold(0, (sum, item) => sum + item.planned);
  int get spent => items.fold(0, (sum, item) => sum + item.spent);
}

class Activity {
  const Activity(this.title, this.when, this.cents, this.icon);
  final String title;
  final String when;
  final int cents;
  final IconData icon;
}

class PeriodTotals {
  const PeriodTotals(this.short, this.long, this.salary, this.spent);
  final String short;
  final String long;
  final int salary;
  final int spent;
}

const sampleMonth = 'December 2026';
const sampleSalary = 485000;

const sampleDivides = [
  Divide('Transport', Icons.directions_bus_outlined, [
    SubItem('Bus', planned: 18000, spent: 11200),
    SubItem('Train', planned: 14000, spent: 9600),
    SubItem('Taxi', planned: 16000, spent: 13450),
  ]),
  Divide('Food', Icons.lunch_dining_outlined, [
    SubItem('Groceries', planned: 62000, spent: 48320),
    SubItem('Eating out', planned: 25000, spent: 21675),
  ]),
  Divide('Home', Icons.home_outlined, [
    SubItem('Rent', planned: 145000, spent: 145000),
    SubItem('Electricity & water', planned: 21000, spent: 17430),
  ]),
  Divide('Savings', Icons.savings_outlined, [
    SubItem('Emergency fund', planned: 70000, spent: 70000),
    SubItem('Holiday', planned: 40000, spent: 20000),
  ]),
  Divide('Fun', Icons.sports_esports_outlined, [
    SubItem('Subscriptions', planned: 9000, spent: 8497),
    SubItem('Going out', planned: 30000, spent: 14250),
  ]),
  Divide('Health', Icons.favorite_outline_rounded, [
    SubItem('Gym', planned: 15000, spent: 15000),
    SubItem('Pharmacy', planned: 20000, spent: 4275),
  ]),
];

int get sampleSpent =>
    sampleDivides.fold(0, (sum, divide) => sum + divide.spent);

const sampleActivity = [
  Activity(
    'Groceries',
    'Thu, 24 December • 4:40 PM',
    -6413,
    Icons.shopping_basket_outlined,
  ),
  Activity(
    'Taxi',
    'Wed, 23 December • 10:00 AM',
    -1850,
    Icons.local_taxi_outlined,
  ),
  Activity(
    'Eating out',
    'Tue, 22 December • 8:15 PM',
    -3240,
    Icons.lunch_dining_outlined,
  ),
  Activity(
    'Train ticket',
    'Mon, 21 December • 7:52 AM',
    -960,
    Icons.train_outlined,
  ),
  Activity(
    'Pharmacy',
    'Sat, 19 December • 1:03 PM',
    -4275,
    Icons.medication_outlined,
  ),
  Activity(
    'Salary',
    'Tue, 1 December • 9:00 AM',
    sampleSalary,
    Icons.payments_outlined,
  ),
];

const sampleWeeks = [
  PeriodTotals('Wk 1', '1–7 December', 121250, 168200),
  PeriodTotals('Wk 2', '8–14 December', 121250, 92400),
  PeriodTotals('Wk 3', '15–21 December', 121250, 81597),
  PeriodTotals('Wk 4', '22–28 December', 121250, 56500),
];

const sampleMonths = [
  PeriodTotals('Mar', 'March 2026', 431000, 352000),
  PeriodTotals('Apr', 'April 2026', 446000, 391500),
  PeriodTotals('May', 'May 2026', 420500, 368000),
  PeriodTotals('Jun', 'June 2026', 468000, 402300),
  PeriodTotals('Jul', 'July 2026', 455000, 429900),
  PeriodTotals('Aug', 'August 2026', 472500, 388000),
  PeriodTotals('Sep', 'September 2026', 440000, 375400),
  PeriodTotals('Oct', 'October 2026', 461000, 410250),
  PeriodTotals('Nov', 'November 2026', 478000, 399800),
  PeriodTotals('Dec', 'December 2026', sampleSalary, 398697),
];

const sampleYears = [
  PeriodTotals('2023', 'Year 2023', 4380000, 3995000),
  PeriodTotals('2024', 'Year 2024', 4725000, 4102000),
  PeriodTotals('2025', 'Year 2025', 5130000, 4489000),
  PeriodTotals('2026', 'Year 2026', 5478000, 4720500),
];

/// Splits [total] across the divides in their December proportions. The last
/// divide takes the rounding remainder, so the parts always add up exactly.
List<int> shareAcrossDivides(int total) {
  final shares = [
    for (final divide in sampleDivides) total * divide.spent ~/ sampleSpent,
  ];
  final used = shares.fold(0, (sum, share) => sum + share);
  shares.last += total - used;
  return shares;
}
