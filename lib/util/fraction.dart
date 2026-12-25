/// An exact number. Sums never lose anything, unlike decimals, where
/// 0.1 + 0.2 is not quite 0.3 and 100 ÷ 3 × 3 is not quite 100.
class Fraction {
  factory Fraction(BigInt top, BigInt bottom) {
    if (bottom == BigInt.zero) throw ArgumentError('Divided by zero');
    if (bottom.isNegative) return Fraction(-top, -bottom);
    final shared = top.gcd(bottom);
    return Fraction._(top ~/ shared, bottom ~/ shared);
  }

  const Fraction._(this._top, this._bottom);

  /// [cents] as an amount, so 1250 is 12.5.
  factory Fraction.hundredths(int cents) =>
      Fraction(BigInt.from(cents), BigInt.from(100));

  /// Reads typed digits such as "12", "12." or "0.125".
  factory Fraction.parse(String text) {
    final parts = text.split('.');
    final decimals = parts.length > 1 ? parts[1] : '';
    return Fraction(
      BigInt.parse('${parts[0]}$decimals'),
      BigInt.from(10).pow(decimals.length),
    );
  }

  /// In lowest terms, with the sign on the top.
  final BigInt _top;
  final BigInt _bottom;

  bool get isZero => _top == BigInt.zero;

  Fraction operator +(Fraction other) => Fraction(
    _top * other._bottom + other._top * _bottom,
    _bottom * other._bottom,
  );

  Fraction operator -(Fraction other) => this + -other;

  Fraction operator -() => Fraction._(-_top, _bottom);

  Fraction operator *(Fraction other) =>
      Fraction(_top * other._top, _bottom * other._bottom);

  Fraction operator /(Fraction other) =>
      Fraction(_top * other._bottom, _bottom * other._top);

  /// Whole cents, rounded to the nearest one. Half a cent rounds away from
  /// zero, so 0.125 is 13 cents.
  BigInt get hundredths {
    final twice = _top.abs() * BigInt.from(200) + _bottom;
    final rounded = twice ~/ (_bottom * BigInt.two);
    return _top.isNegative ? -rounded : rounded;
  }

  @override
  bool operator ==(Object other) =>
      other is Fraction && other._top == _top && other._bottom == _bottom;

  @override
  int get hashCode => Object.hash(_top, _bottom);

  @override
  String toString() => '$_top/$_bottom';
}
