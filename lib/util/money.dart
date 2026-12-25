/// Money helpers. Amounts are always whole cents (integers), never decimals.
library;

/// The symbol as written before an amount: "Rs 100" with a space that never
/// breaks onto a new line, but "$100" without one.
String _prefix(String symbol) =>
    RegExp(r'[\p{L}\p{M}.]$', unicode: true).hasMatch(symbol)
    ? '$symbol\u00A0'
    : symbol;

/// The two halves of a formatted amount, so the cents can be drawn dimmed.
({String whole, String cents}) splitMoney(int cents, String symbol) {
  final abs = cents.abs();
  final sign = cents < 0 ? '−' : '';
  return (
    whole: '$sign${_prefix(symbol)}${groupDigits('${abs ~/ 100}')}',
    cents: '.${(abs % 100).toString().padLeft(2, '0')}',
  );
}

String formatMoney(int cents, String symbol, {bool showPlus = false}) {
  final parts = splitMoney(cents, symbol);
  final plus = showPlus && cents > 0 ? '+' : '';
  return '$plus${parts.whole}${parts.cents}';
}

/// Shortens an amount for small spaces, for example 450000 cents as "4.5k"
/// and 120000000 cents as "1.2m". Extra digits are dropped, not rounded.
String compactMoney(int cents) {
  final units = cents ~/ 100;
  if (units < 1000) return '$units';
  final (size, letter) = switch (units) {
    < 1000000 => (1000, 'k'),
    < 1000000000 => (1000000, 'm'),
    _ => (1000000000, 'b'),
  };
  final tenths = units * 10 ~/ size;
  return tenths % 10 == 0
      ? '${tenths ~/ 10}$letter'
      : '${tenths ~/ 10}.${tenths % 10}$letter';
}

/// Whole percentage of [part] in [total], or 0 when there is no total.
int percentOf(int part, int total) =>
    total <= 0 ? 0 : (part * 100 + total ~/ 2) ~/ total;

/// [percent] of [cents], where 12.5% is written as 1250. Part of a cent is
/// dropped.
int percentShare(int cents, int percent) => cents * percent ~/ 10000;

/// Writes hundredths of a percent, for example 1250 as "12.5%".
String formatPercent(int percent) {
  final fraction = (percent % 100).toString().padLeft(2, '0');
  final digits = fraction.replaceFirst(RegExp(r'0+$'), '');
  return '${percent ~/ 100}${digits.isEmpty ? '' : '.$digits'}%';
}

/// Puts a comma after every three digits of a whole number.
String groupDigits(String digits) {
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

  /// The largest amount that can be typed.
  static const maxCents = 99999999999;

  final String text;

  int get cents {
    if (text.isEmpty) return 0;
    final parts = text.split('.');
    final fraction = parts.length > 1 ? parts[1] : '';
    return int.parse(parts[0]) * 100 + int.parse(fraction.padRight(2, '0'));
  }

  String display(String symbol) {
    final parts = text.split('.');
    final whole = groupDigits(parts[0].isEmpty ? '0' : parts[0]);
    return '${_prefix(symbol)}$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
  }

  /// The same typed digits shown as a percentage, where [cents] holds
  /// hundredths of a percent.
  String get displayPercent => '${text.isEmpty ? '0' : text}%';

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
