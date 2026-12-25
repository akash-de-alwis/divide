import 'dart:math';

import 'package:divide/util/calculator.dart';
import 'package:divide/util/fraction.dart';
import 'package:divide/util/money.dart';
import 'package:flutter_test/flutter_test.dart';

/// Types [keys] one by one, with "-" for minus.
Calculation type(String keys, [Calculation from = const Calculation()]) => keys
    .replaceAll('-', '−')
    .replaceAll(' ', '')
    .split('')
    .fold(from, (calculation, key) => calculation.press(key));

int? resultOf(String keys) => type(keys).result.hundredths;

void main() {
  group('fractions', () {
    test('stay exact and in lowest terms', () {
      final third = Fraction.parse('1') / Fraction.parse('3');
      expect(third + third + third, Fraction.parse('1'));
      expect(Fraction.parse('0.50'), Fraction.parse('2') / Fraction.parse('4'));
      expect(-third - third, Fraction.parse('2') / -Fraction.parse('3'));
      expect(() => third / Fraction.parse('0'), throwsArgumentError);
    });

    test('round to the nearest cent, half a cent away from zero', () {
      int cents(String text) => Fraction.parse(text).hundredths.toInt();
      expect(cents('0.004999'), 0);
      expect(cents('0.005'), 1);
      expect(cents('0.125'), 13);
      // As decimals these are stored slightly too low and round down.
      expect(cents('1.005'), 101);
      expect(cents('8.575'), 858);
      expect((-Fraction.parse('0.125')).hundredths.toInt(), -13);
      expect((-Fraction.parse('0.004')).hundredths.toInt(), 0);
    });
  });

  test('works out calculations in the right order', () {
    for (final (keys, expected) in [
      ('2+3×4', 1400),
      ('2×3+4', 1000),
      ('20-6÷3', 1800),
      ('20-6-4', 1000),
      ('100÷10÷5', 200),
      ('100÷10×5', 5000),
      ('(2+3)×4', 2000),
      ('2×(3+4×(5-1))', 3800),
      ('10-(2-5)', 1300),
      ('-5+8', 300),
      ('5×-3', -1500),
      ('-(2+3)', -500),
      ('6÷-(1+1)', -300),
    ]) {
      expect(resultOf(keys), expected, reason: keys);
    }
  });

  test('has no rounding errors', () {
    expect(resultOf('0.1+0.2'), 30);
    expect(resultOf('0.1+0.2-0.3'), 0);
    expect(resultOf('100÷3×3'), 10000);
    expect(resultOf('1÷3+1÷3+1÷3'), 100);
    expect(resultOf('4.35×100'), 43500);
    expect(resultOf('1.005×1'), 101);
    expect(resultOf('999999999.99+0.01'), 100000000000);
    expect(resultOf('10÷3'), 333);
    expect(resultOf('20÷3'), 667);
  });

  test('equals carries on with the exact result', () {
    final third = type('100÷3=');
    expect(third.text, '33.33');
    expect(type('×3', third).result.hundredths, 10000);
    // A digit starts a new number, and deleting edits what is shown.
    expect(type('7', third).text, '7');
    expect(type('<', third).text, '33.3');
    expect(type('<', third).result.hundredths, 3330);
    expect(type('2-5=').text, '−3');
    expect(type('2-5.5=<').text, '−3.5');
    expect(type('2-5=<').text, '−');
    expect(type('5÷0=').text, '5÷0'.replaceAll('÷', ' ÷ '));
    expect(type('=').isEmpty, isTrue);
  });

  test('percent works as on other calculators', () {
    for (final (keys, expected) in [
      ('50%', 50),
      ('200×10%', 2000),
      ('200+10%', 22000),
      ('200-10%', 18000),
      ('100+100+10%', 22000),
      ('200÷50%', 40000),
      ('(150+50)%', 200),
      // Only a percentage on its own is taken of what comes before.
      ('200+10%×50', 20500),
      ('200+(10%)', 20010),
      ('12.5%×80', 1000),
    ]) {
      expect(resultOf(keys), expected, reason: keys);
    }
    expect(type('%').isEmpty, isTrue);
    expect(type('5%%').text, '5%');
  });

  test('dividing by zero is a problem, not a crash', () {
    for (final keys in ['5÷0', '5÷0+1', '0÷0', '1÷(2-2)', '1÷0%', '(1÷0']) {
      final result = type(keys).result;
      expect(result.problem, CalcProblem.divideByZero, reason: keys);
      expect(result.hundredths, isNull);
    }
    // It disappears as soon as the number is finished.
    expect(resultOf('5÷0.5'), 1000);
    expect(resultOf('0÷5'), 0);
  });

  test('numbers that are far too large are a problem', () {
    final result = type('999999999×999999999×999999999').result;
    expect(result.problem, CalcProblem.tooLarge);
    expect(type('999999999×999999999=').result.problem, CalcProblem.tooLarge);
  });

  test('there is a result while typing', () {
    expect(resultOf(''), isNull);
    expect(resultOf('-'), isNull);
    expect(resultOf('('), isNull);
    expect(resultOf('5+'), 500);
    expect(resultOf('5×-'), 500);
    expect(resultOf('5×('), 500);
    expect(resultOf('5×(2+'), 1000);
    expect(resultOf('5×(2+3'), 2500);
    expect(resultOf('12.'), 1200);
  });

  test('ignores or corrects keys that make no sense', () {
    for (final (keys, expected) in [
      ('+5', '5'),
      ('×', ''),
      ('5+×3', '5 × 3'),
      ('5×-+3', '5 + 3'),
      ('5--3', '5 − 3'),
      ('5×-3', '5 × −3'),
      ('(+2', '(2'),
      ('-+2', '−2'),
      (')', ''),
      ('5)', '5'),
      ('()', '('),
      ('(5))', '(5)'),
      ('(5+)', '(5 + '),
      ('2(3)4', '2 × (3) × 4'),
      ('5%2', '5% × 2'),
      ('007', '7'),
      ('.5', '0.5'),
      ('1..5', '1.5'),
      ('1.23456789', '1.234567'),
      ('1234567890', '123,456,789'),
    ]) {
      expect(type(keys).text, expected, reason: keys);
    }
  });

  test('backspace removes one step at a time', () {
    var calculation = type('12+(3%');
    final seen = <String>[];
    while (!calculation.isEmpty) {
      calculation = calculation.backspace();
      seen.add(calculation.text);
    }
    expect(seen, ['12 + (3', '12 + (', '12 + ', '12', '1', '']);
    expect(calculation.backspace().isEmpty, isTrue);
  });

  test('takes a percentage of an amount', () {
    final tenth = type('10').percentOf(15000000);
    expect(tenth.text, '10% of 150,000');
    expect(tenth.result.hundredths, 1500000);
    // The percent sign may be typed as well.
    expect(type('10%').percentOf(15000000).text, tenth.text);
    expect(type('<', tenth).text, '10%');
    // Typing over the amount and deleting that also removes "of".
    expect(type('5', tenth).text, '10% of 5');
    expect(type('5<', tenth).text, '10%');

    // It belongs to the last number only.
    expect(type('1000+10').percentOf(500000).result.hundredths, 150000);
    expect(type('100÷10').percentOf(10000).result.hundredths, 1000);
    expect(type('(5+5)').percentOf(10000).result.hundredths, 1000);
    expect(type('+1', tenth).result.hundredths, 1500100);
    expect(type('33.33').percentOf(10001).result.hundredths, 3333);

    expect(const Calculation().percentOf(100).isEmpty, isTrue);
    expect(type('5+').percentOf(100).text, '5 + ');
  });

  test('starts with the amount of a field', () {
    expect(Calculation.fromHundredths(0).isEmpty, isTrue);
    final start = Calculation.fromHundredths(125050);
    expect(start.text, '1,250.50');
    expect(type('×2', start).result.hundredths, 250100);
    for (final cents in [1, 10, 99, 100, 101, AmountEntry.maxCents]) {
      expect(Calculation.fromHundredths(cents).result.hundredths, cents);
    }
  });

  test('no order of keys can break it', () {
    final random = Random(5);
    final keys = [for (final row in Calculation.keys) ...row, 'of'];
    for (var i = 0; i < 3000; i++) {
      var calculation = const Calculation();
      for (var j = 0; j < 40; j++) {
        final key = keys[random.nextInt(keys.length)];
        calculation = key == 'of'
            ? calculation.percentOf(random.nextInt(1000) + 1)
            : calculation.press(key);
        calculation.result;
        calculation.text;
      }
    }
  });

  test('sums of whole amounts agree with integers', () {
    final random = Random(7);
    for (var i = 0; i < 2000; i++) {
      final a = random.nextInt(1 << 32);
      final b = random.nextInt(1 << 32);
      final n = random.nextInt(999) + 1;
      String text(int cents) => AmountEntry.fromCents(cents).text;
      expect(resultOf('${text(a)}+${text(b)}'), a + b == 0 ? null : a + b);
      expect(resultOf('0${text(a)}-0${text(b)}×$n'), a - b * n);
      expect(resultOf('0${text(a)}÷$n'), (2 * a + n) ~/ (2 * n));
    }
  });

  group('splitting equally', () {
    test('gives the leftover cents to the last part', () {
      expect(splitEqually(10000, 3), [3333, 3333, 3334]);
      expect(splitEqually(10001, 4), [2500, 2500, 2500, 2501]);
      expect(splitEqually(11, 4), [2, 2, 2, 5]);
      expect(splitEqually(9, 3), [3, 3, 3]);
      expect(splitEqually(7, 1), [7]);
    });

    test('always adds up to the whole amount', () {
      for (final cents in [1, 99, 100, 12345677, AmountEntry.maxCents]) {
        for (var count = 1; count <= 50; count++) {
          final parts = splitEqually(cents, count);
          expect(parts, hasLength(count));
          expect(parts.fold(0, (a, b) => a + b), cents);
        }
      }
    });
  });
}
