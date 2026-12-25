/// The calculator's maths. Everything is worked out with exact fractions and
/// only the final result is rounded, to whole cents.
library;

import 'fraction.dart';
import 'money.dart';

enum CalcProblem { divideByZero, tooLarge }

/// Whole cents (or hundredths of a percent), a problem, or neither while
/// nothing has been typed.
typedef CalcResult = ({int? hundredths, CalcProblem? problem});

/// Shares [cents] equally between [count] parts. The cents that are left over
/// go to the last part, so the parts always add up to [cents].
List<int> splitEqually(int cents, int count) {
  final share = cents ~/ count;
  return [for (var i = 1; i < count; i++) share, cents - share * (count - 1)];
}

/// One piece of a calculation: a number, an operator, a bracket, "%" or "of".
class _Token {
  const _Token(this.text, [this.answer]);

  final String text;

  /// The exact value of a number that was filled in rather than typed. [text]
  /// may be a rounded version of it.
  final Fraction? answer;

  bool get isNumber => answer != null || text.startsWith(RegExp('[0-9]'));
  bool get isOperator => !isNumber && '+−×÷'.contains(text);

  /// Whether an operator, "%" or ")" can follow.
  bool get endsValue => isNumber || text == ')' || text == '%';

  Fraction get value => answer ?? Fraction.parse(text);
}

/// What has been typed into the calculator. It never changes; every key gives
/// a new one, and keys that make no sense at that point are ignored.
class Calculation {
  const Calculation() : _tokens = const [];

  const Calculation._(this._tokens);

  /// Starts with an amount that can be calculated with.
  factory Calculation.fromHundredths(int amount) => amount == 0
      ? const Calculation()
      : Calculation._([_number(Fraction.hundredths(amount))]);

  static const keys = [
    ['(', ')', '%', '÷'],
    ['1', '2', '3', '×'],
    ['4', '5', '6', '−'],
    ['7', '8', '9', '+'],
    ['.', '0', '<', '='],
  ];

  static const _maxTokens = 80;
  static const _maxWholeDigits = 9;
  static const _maxDecimals = 6;

  /// Ten million million, far above any amount that can be saved.
  static final _tooLarge = BigInt.from(10).pow(15);

  final List<_Token> _tokens;

  bool get isEmpty => _tokens.isEmpty;
  _Token? get _last => _tokens.lastOrNull;

  /// Whether [percentOf] can turn the last number into a percentage.
  bool get endsWithValue => _last?.endsValue ?? false;

  static _Token _number(Fraction value) {
    final cents = value.hundredths.toInt();
    final whole = '${cents.abs() ~/ 100}';
    final decimals = '${cents.abs() % 100}'.padLeft(2, '0');
    return _Token(
      '${cents < 0 ? '−' : ''}$whole${decimals == '00' ? '' : '.$decimals'}',
      value,
    );
  }

  Calculation _add(List<_Token> more) => _tokens.length >= _maxTokens
      ? this
      : Calculation._([..._tokens, ...more]);

  Calculation _replaceLast(List<_Token> tokens) =>
      Calculation._([..._tokens.take(_tokens.length - 1), ...tokens]);

  /// Handles one of [keys].
  Calculation press(String key) => switch (key) {
    '<' => backspace(),
    '=' => _equals(),
    '+' || '−' || '×' || '÷' => _operator(key),
    '(' => _add([if (endsWithValue) const _Token('×'), const _Token('(')]),
    ')' =>
      endsWithValue && _openBrackets > 0 ? _add(const [_Token(')')]) : this,
    '%' =>
      endsWithValue && _last!.text != '%' ? _add(const [_Token('%')]) : this,
    _ => _digit(key),
  };

  int get _openBrackets =>
      _tokens.where((t) => t.text == '(').length -
      _tokens.where((t) => t.text == ')').length;

  /// Adds a digit or ".". Typing over a filled-in number replaces it.
  Calculation _digit(String key) {
    final start = _Token(key == '.' ? '0.' : key);
    final last = _last;
    if (last == null) return _add([start]);
    if (last.answer != null) return _replaceLast([start]);
    if (!last.isNumber) {
      return _add([if (last.endsValue) const _Token('×'), start]);
    }
    final text = last.text;
    final dot = text.indexOf('.');
    if (key == '.') {
      return dot >= 0 ? this : _replaceLast([_Token('$text.')]);
    }
    if (text == '0') return _replaceLast([start]);
    final full = dot < 0
        ? text.length >= _maxWholeDigits
        : text.length - dot > _maxDecimals;
    return full ? this : _replaceLast([_Token('$text$key')]);
  }

  /// A second operator replaces the first, except for a minus that makes the
  /// next number negative, as in 5 × −3.
  Calculation _operator(String key) {
    final last = _last;
    if (key == '−' && (last?.text == '×' || last?.text == '÷')) {
      return _add([_Token(key)]);
    }
    var count = _tokens.length;
    while (count > 0 && _tokens[count - 1].isOperator) {
      count--;
    }
    final before = Calculation._(_tokens.sublist(0, count));
    if (!before.endsWithValue && key != '−') return this;
    return before._add([_Token(key)]);
  }

  Calculation backspace() {
    final last = _last;
    if (last == null) return this;
    final before = _tokens.sublist(0, _tokens.length - 1);
    // "of" and the amount after it were added together.
    if (last.answer != null && before.lastOrNull?.text == 'of') {
      return Calculation._(before.sublist(0, before.length - 1));
    }
    if (last.isNumber && last.text.length > 1) {
      final text = last.text.substring(0, last.text.length - 1);
      return Calculation._([
        ...before,
        if (text.startsWith('−')) const _Token('−'),
        if (text != '−') _Token(text.replaceFirst('−', '')),
      ]);
    }
    if (before.lastOrNull?.text == 'of') before.removeLast();
    return Calculation._(before);
  }

  /// Carries on with the exact result, so 100 ÷ 3 = × 3 is 100 again.
  Calculation _equals() {
    if (result.hundredths == null) return this;
    return Calculation._([_number(_Reader(_complete).read())]);
  }

  /// Reads the last number as a percentage of [cents]: "10" becomes
  /// "10% of 150,000".
  Calculation percentOf(int cents) => !endsWithValue
      ? this
      : _add([
          if (_last!.text != '%') const _Token('%'),
          const _Token('of'),
          _number(Fraction.hundredths(cents)),
        ]);

  /// Without the unfinished end, so there is a result while typing.
  List<_Token> get _complete {
    var count = _tokens.length;
    while (count > 0 && !_tokens[count - 1].endsValue) {
      count--;
    }
    return _tokens.sublist(0, count);
  }

  CalcResult get result {
    final tokens = _complete;
    if (tokens.isEmpty) return (hundredths: null, problem: null);
    try {
      final hundredths = _Reader(tokens).read().hundredths;
      return hundredths.abs() >= _tooLarge
          ? (hundredths: null, problem: CalcProblem.tooLarge)
          : (hundredths: hundredths.toInt(), problem: null);
    } on _DividedByZero {
      return (hundredths: null, problem: CalcProblem.divideByZero);
    }
  }

  /// The calculation as shown, for example "1,200 + 10% of 5,000".
  String get text {
    final out = StringBuffer();
    _Token? before;
    for (final token in _tokens) {
      if (token.isNumber) {
        final parts = token.text.split('.');
        final whole = parts[0].replaceFirst('−', '');
        out.write(parts[0].startsWith('−') ? '−' : '');
        out.write(groupDigits(whole));
        if (parts.length > 1) out.write('.${parts[1]}');
      } else if (token.text == 'of' ||
          token.isOperator && (before?.endsValue ?? false)) {
        out.write(' ${token.text} ');
      } else {
        out.write(token.text);
      }
      before = token;
    }
    return out.toString();
  }
}

class _DividedByZero implements Exception {
  const _DividedByZero();
}

/// Works out a calculation in the right order: brackets, then "%" and "of",
/// then × and ÷, then + and −. Missing closing brackets are added at the end.
class _Reader {
  _Reader(this._tokens);

  static final _hundred = Fraction.parse('100');

  final List<_Token> _tokens;
  int _at = 0;

  Fraction read() => _sum();

  bool _take(String text) {
    if (_at >= _tokens.length) return false;
    final token = _tokens[_at];
    if (token.isNumber || token.text != text) return false;
    _at++;
    return true;
  }

  Fraction _sum() {
    var (total, _) = _product();
    while (true) {
      final minus = _take('−');
      if (!minus && !_take('+')) return total;
      var (value, isPercent) = _product();
      // As on other calculators, 200 + 10% adds 10% of the 200.
      if (isPercent) value = total * value;
      total = minus ? total - value : total + value;
    }
  }

  /// Also tells whether it is nothing but a percentage, such as 10%.
  (Fraction, bool) _product() {
    var (total, isPercent) = _signed();
    while (true) {
      final divide = _take('÷');
      if (!divide && !_take('×')) return (total, isPercent);
      final (value, _) = _signed();
      if (divide && value.isZero) throw const _DividedByZero();
      total = divide ? total / value : total * value;
      isPercent = false;
    }
  }

  (Fraction, bool) _signed() {
    if (!_take('−')) return _percent();
    final (value, isPercent) = _percent();
    return (-value, isPercent);
  }

  (Fraction, bool) _percent() {
    var value = _single();
    if (!_take('%')) return (value, false);
    value = value / _hundred;
    if (!_take('of')) return (value, true);
    return (value * _percent().$1, false);
  }

  Fraction _single() {
    if (!_take('(')) return _tokens[_at++].value;
    final value = _sum();
    _take(')');
    return value;
  }
}
