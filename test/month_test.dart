import 'package:divide/util/chart_window.dart';
import 'package:divide/util/month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('months step across years', () {
    const december = Month(2026, 12);
    expect(december + 1, const Month(2027, 1));
    expect(const Month(2027, 1) + -1, december);
    expect(december.label, 'December 2026');
    expect(december.short, 'Dec');
  });

  test('the saved number can be read back', () {
    for (var i = Month.first.ordinal; i <= Month.last.ordinal; i++) {
      final month = Month.fromOrdinal(i);
      expect(Month.fromId(month.id), month);
    }
    expect(const Month(2026, 12).id, 202612);
  });

  test('days are written in words', () {
    expect(formatDay(DateTime(2026, 12, 25)), 'Fri, 25 December');
  });

  test('the chart always contains the selected period', () {
    // Few periods: earlier empty ones fill the chart.
    expect(chartWindow(oldest: 100, newest: 100, selected: 100, least: 6), (
      first: 95,
      last: 100,
    ));
    // Many periods: the newest ten.
    expect(chartWindow(oldest: 50, newest: 100, selected: 95, least: 6), (
      first: 91,
      last: 100,
    ));
    // An older one shows its own ten, whichever bar of them is selected.
    for (final selected in [81, 90]) {
      expect(
        chartWindow(oldest: 50, newest: 100, selected: selected, least: 6),
        (first: 81, last: 90),
      );
    }
    for (var selected = 20; selected < 130; selected++) {
      final window = chartWindow(
        oldest: 50,
        newest: 100,
        selected: selected,
        least: 6,
      );
      expect(selected, inInclusiveRange(window.first, window.last));
      expect(window.last - window.first, inInclusiveRange(5, 9));
    }
  });
}
