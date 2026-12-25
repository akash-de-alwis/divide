/// Money helpers. Amounts are always whole cents (integers), never decimals.
library;

const currencySymbol = r'$';

/// The two halves of a formatted amount, so the cents can be drawn dimmed.
({String whole, String cents}) splitMoney(int cents) {
  final abs = cents.abs();
  final sign = cents < 0 ? '−' : '';
  return (
    whole: '$sign$currencySymbol${_group('${abs ~/ 100}')}',
    cents: '.${(abs % 100).toString().padLeft(2, '0')}',
  );
}

String formatMoney(int cents, {bool showPlus = false}) {
  final parts = splitMoney(cents);
  final plus = showPlus && cents > 0 ? '+' : '';
  return '$plus${parts.whole}${parts.cents}';
}

/// Formats an axis label, for example 450000 cents as "4.5k".
String compactMoney(int cents) {
  final units = cents ~/ 100;
  if (units < 1000) return '$units';
  final tenths = units ~/ 100;
  return tenths % 10 == 0
      ? '${tenths ~/ 10}k'
      : '${tenths ~/ 10}.${tenths % 10}k';
}

/// Whole percentage of [part] in [total], or 0 when there is no total.
int percentOf(int part, int total) =>
    total <= 0 ? 0 : (part * 100 + total ~/ 2) ~/ total;

String _group(String digits) {
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

/// What the person has typed on the keypad so far, for example "1250.5".
///
/// It stays as text while typing, so "12." and "12.50" display exactly as
/// typed, and is read as whole cents without ever becoming a decimal number.
class AmountEntry {
  const AmountEntry([this.text = '']);

  factory AmountEntry.fromCents(int cents) {
    if (cents == 0) return const AmountEntry();
    final fraction = cents % 100;
    return AmountEntry(
      fraction == 0
          ? '${cents ~/ 100}'
          : '${cents ~/ 100}.${fraction.toString().padLeft(2, '0')}',
    );
  }

  static const maxWholeDigits = 9;

  final String text;

  int get cents {
    if (text.isEmpty) return 0;
    final parts = text.split('.');
    final fraction = parts.length > 1 ? parts[1] : '';
    return int.parse(parts[0]) * 100 + int.parse(fraction.padRight(2, '0'));
  }

  String get display {
    final parts = text.split('.');
    final whole = _group(parts[0].isEmpty ? '0' : parts[0]);
    return '$currencySymbol$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
  }

  /// Adds a digit or "."; keys that would make an invalid amount are ignored.
  AmountEntry press(String key) {
    final dot = text.indexOf('.');
    if (key == '.') {
      if (dot >= 0) return this;
      return AmountEntry(text.isEmpty ? '0.' : '$text.');
    }
    if (dot >= 0) {
      return text.length - dot > 2 ? this : AmountEntry('$text$key');
    }
    if (text.isEmpty || text == '0') return AmountEntry(key);
    return text.length >= maxWholeDigits ? this : AmountEntry('$text$key');
  }

  AmountEntry backspace() =>
      text.isEmpty ? this : AmountEntry(text.substring(0, text.length - 1));
}
