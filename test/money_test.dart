import 'package:divide/data/app_database.dart';
import 'package:divide/data/month_record.dart';
import 'package:divide/util/money.dart';
import 'package:divide/util/month.dart';
import 'package:flutter_test/flutter_test.dart';

AmountEntry type(String keys) =>
    keys.split('').fold(const AmountEntry(), (entry, key) => entry.press(key));

void main() {
  test('formats whole cents with thousands separators', () {
    expect(formatMoney(0, r'$'), r'$0.00');
    expect(formatMoney(5, r'$'), r'$0.05');
    expect(formatMoney(99999, r'$'), r'$999.99');
    expect(formatMoney(100000, r'$'), r'$1,000.00');
    expect(formatMoney(123456789, r'$'), r'$1,234,567.89');
    expect(formatMoney(-2013, r'$'), '−\$20.13');
    expect(formatMoney(4302, r'$', showPlus: true), r'+$43.02');
  });

  test('puts a space only after symbols made of letters', () {
    expect(formatMoney(12345600, 'Rs'), 'Rs\u00A0123,456.00');
    expect(formatMoney(100, 'Rs.'), 'Rs.\u00A01.00');
    expect(formatMoney(100, 'රු'), 'රු\u00A01.00');
    expect(formatMoney(100, '₹'), '₹1.00');
    expect(formatMoney(-100, 'Rs'), '−Rs\u00A01.00');
    expect(type('1250.5').display('Rs'), 'Rs\u00A01,250.5');
  });

  test('shortens axis amounts', () {
    expect(compactMoney(0), '0');
    expect(compactMoney(50000), '500');
    expect(compactMoney(200000), '2k');
    expect(compactMoney(450000), '4.5k');
    expect(compactMoney(18750000), '187.5k');
    expect(compactMoney(99999999), '999.9k');
    expect(compactMoney(100000000), '1m');
    expect(compactMoney(125000000), '1.2m');
    expect(compactMoney(99999999999), '999.9m');
    expect(compactMoney(1250000000000), '12.5b');
  });

  test('percentages round to the nearest whole number', () {
    expect(percentOf(1, 3), 33);
    expect(percentOf(2, 3), 67);
    expect(percentOf(5, 0), 0);
  });

  test('reads typed amounts as whole cents', () {
    expect(type('').cents, 0);
    expect(type('12').cents, 1200);
    expect(type('12.').cents, 1200);
    expect(type('12.5').cents, 1250);
    expect(type('0.29').cents, 29);
    expect(type('.07').cents, 7);
  });

  test('ignores keys that would make an invalid amount', () {
    expect(type('1.239').text, '1.23');
    expect(type('1..5').text, '1.5');
    expect(type('007').text, '7');
    expect(type('1234567890').text, '123456789');
  });

  test('deletes digits and restores a saved amount', () {
    expect(type('1.5').backspace().text, '1.');
    expect(const AmountEntry().backspace().text, '');
    expect(AmountEntry.fromCents(485000).text, '4850');
    expect(AmountEntry.fromCents(1205).text, '12.05');
    expect(AmountEntry.fromCents(1205).cents, 1205);
  });

  test('every amount survives being typed again', () {
    for (final cents in [1, 10, 99, 100, 101, 1010, 12345678, 99999999999]) {
      expect(AmountEntry.fromCents(cents).cents, cents);
    }
  });

  group('income sums', () {
    var nextId = 0;
    MonthRecord record(int month, int? salary, [List<int> extras = const []]) =>
        MonthRecord(
          Month(2026, month),
          salary: salary,
          incomes: [
            for (final cents in extras)
              Income(
                id: nextId++,
                month: 202600 + month,
                cents: cents,
                note: '',
                addedAt: DateTime(2026, month),
              ),
          ],
        );

    test('a month adds its salary and every extra', () {
      expect(record(1, null).total, 0);
      expect(record(1, 10000000).total, 10000000);
      expect(record(1, null, [5]).total, 5);
      // 0.10 + 0.20 is exactly 0.30, which decimals would get wrong.
      expect(record(1, 10, [20]).total, 30);
      expect(record(1, 10000001, [1, 2, 3]).extra, 6);
      expect(record(1, 10000001, [1, 2, 3]).total, 10000007);
    });

    test('several months add up, with an average of the filled ones', () {
      final sums = IncomeSummary([
        record(1, 100),
        record(2, null),
        record(3, 100, [1]),
        record(4, null, [100]),
      ]);
      expect(sums.salary, 200);
      expect(sums.extra, 101);
      expect(sums.total, 301);
      expect(sums.monthsWithIncome, 3);
      expect(sums.average, 100);
      expect(IncomeSummary([record(1, 1), record(2, 2)]).average, 2);
      expect(IncomeSummary(const []).average, 0);
    });
  });
}
