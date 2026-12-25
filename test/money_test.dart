import 'package:divide/data/sample_data.dart';
import 'package:divide/util/money.dart';
import 'package:flutter_test/flutter_test.dart';

AmountEntry type(String keys) =>
    keys.split('').fold(const AmountEntry(), (entry, key) => entry.press(key));

void main() {
  test('formats whole cents', () {
    expect(formatMoney(0), r'$0.00');
    expect(formatMoney(5), r'$0.05');
    expect(formatMoney(123456789), r'$1,234,567.89');
    expect(formatMoney(-2013), '−\$20.13');
    expect(formatMoney(4302, showPlus: true), r'+$43.02');
  });

  test('shortens axis amounts', () {
    expect(compactMoney(0), '0');
    expect(compactMoney(50000), '500');
    expect(compactMoney(200000), '2k');
    expect(compactMoney(450000), '4.5k');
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

  test('sample figures agree with each other', () {
    final weeks = sampleWeeks.fold(0, (sum, week) => sum + week.spent);
    expect(weeks, sampleSpent);
    expect(sampleMonths.last.spent, sampleSpent);
    for (final month in sampleMonths) {
      final shares = shareAcrossDivides(month.spent);
      expect(shares.reduce((a, b) => a + b), month.spent);
    }
  });
}
