import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/calculator.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/buttons.dart';
import '../widgets/keypad.dart';
import '../widgets/pressable.dart';
import '../widgets/screen_header.dart';
import 'split_sheet.dart';

/// Opens the calculator on its own.
Future<void> openCalculator(BuildContext context, Month month) =>
    _open<void>(context, CalculatorScreen(month: month));

/// Opens the calculator for an amount field, starting with [entry]. Returns
/// null when it is closed without using the result.
Future<AmountEntry?> calculateAmount(
  BuildContext context, {
  required Month month,
  required AmountEntry entry,
  bool isPercent = false,
  int? divide,
  bool ofMonth = true,
}) {
  FocusScope.of(context).unfocus();
  return _open(
    context,
    CalculatorScreen(
      month: month,
      start: entry,
      isPercent: isPercent,
      divide: divide,
      ofMonth: ofMonth,
    ),
  );
}

Future<T?> _open<T>(BuildContext context, CalculatorScreen screen) {
  // A message from before would cover the lowest keys.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.push(context, MaterialPageRoute<T>(builder: (_) => screen));
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.month,
    this.start,
    this.isPercent = false,
    this.divide,
    this.ofMonth = true,
  });

  /// The quick buttons use this month's salary and divides.
  final Month month;

  /// The field's amount, or null when no field is waiting for the result.
  final AmountEntry? start;

  /// Whether the field holds a percentage instead of money.
  final bool isPercent;

  /// The divide whose sub-items are offered for splitting; null offers all.
  final int? divide;

  /// Whether to show the quick buttons. They read and change what is saved in
  /// [month], so an amount of a template must not have them.
  final bool ofMonth;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late var _calculation = Calculation.fromHundredths(widget.start?.cents ?? 0);

  /// Answer to a quick button, shown until the next key.
  String? _message;

  void _press(String key) {
    HapticFeedback.lightImpact();
    setState(() {
      _calculation = _calculation.press(key);
      _message = null;
    });
  }

  /// Holding the delete key starts again.
  void _clear() {
    HapticFeedback.mediumImpact();
    setState(() {
      _calculation = const Calculation();
      _message = null;
    });
  }

  void _say(String message) => setState(() => _message = message);

  /// [reason] tells why there is no amount to take a percentage of.
  void _percentOf(int cents, String reason) {
    HapticFeedback.selectionClick();
    if (cents <= 0) return _say(reason);
    if (!_calculation.endsWithValue) {
      return _say('Type the percentage first, such as 10');
    }
    setState(() {
      _calculation = _calculation.percentOf(cents);
      _message = null;
    });
  }

  Future<void> _split() async {
    HapticFeedback.selectionClick();
    final cents = _calculation.result.hundredths ?? 0;
    final record = context.readStore.record(widget.month);
    if (!record.divides.any(
      (d) =>
          d.items.isNotEmpty &&
          (widget.divide == null || d.id == widget.divide),
    )) {
      return _say('There are no sub-items to split between yet');
    }
    if (cents <= 0) return _say('Type the amount to split first');
    if (cents > AmountEntry.maxCents) return _say('This amount is too large');
    final count = await showSplitSheet(
      context,
      month: widget.month,
      cents: cents,
      divide: widget.divide,
    );
    if (count == null || !mounted) return;
    _say(
      '${formatMoney(cents, context.readStore.currency)} split between '
      '$count ${count == 1 ? 'sub-item' : 'sub-items'}',
    );
  }

  int get _max => widget.isPercent ? 10000 : AmountEntry.maxCents;

  /// The line under the result, and whether it is about a problem.
  (String, bool) _hint(CalcResult result) {
    if (_message case final message?) return (message, false);
    switch (result.problem) {
      case CalcProblem.divideByZero:
        return ('Nothing can be divided by 0', true);
      case CalcProblem.tooLarge:
        return ('This number is too large', true);
      case null:
    }
    final value = result.hundredths ?? 0;
    if (widget.start != null && value < 0) {
      return ('Only an amount above 0 can be used', true);
    }
    if (widget.start != null && value > _max) {
      return widget.isPercent
          ? ('A percentage can be 100% at most', true)
          : ('This amount is too large to use', true);
    }
    return ('', false);
  }

  /// The keys look the same after every press, so they are only built again for
  /// another height.
  late Widget _keys;
  double? _keyHeight;

  Widget _keypad(double height) {
    if (height == _keyHeight) return _keys;
    _keyHeight = height;
    return _keys = Column(
      children: [
        for (final row in Calculation.keys)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              spacing: 6,
              children: [
                for (final key in row) Expanded(child: _key(key, height)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _key(String key, double height) => switch (key) {
    '<' => KeypadKey(
      icon: Icons.arrow_back_ios_new_rounded,
      label: 'Delete last digit',
      height: height,
      onTap: () => _press(key),
      onLongPress: _clear,
    ),
    '=' => KeypadKey(
      text: key,
      label: 'Equals',
      height: height,
      color: AppColors.ink,
      textColor: AppColors.white,
      onTap: () => _press(key),
    ),
    _ => KeypadKey(
      text: key,
      label: _spoken[key],
      height: height,
      color: _spoken.containsKey(key) && key != '.'
          ? AppColors.iconCircle
          : AppColors.tile,
      onTap: () => _press(key),
    ),
  };

  static const _spoken = {
    '(': 'Open bracket',
    ')': 'Close bracket',
    '%': 'Percent',
    '÷': 'Divided by',
    '×': 'Times',
    '−': 'Minus',
    '+': 'Plus',
    '.': 'Decimal point',
  };

  @override
  Widget build(BuildContext context) {
    final record = context.store.record(widget.month);
    final month = widget.month.name;
    final result = _calculation.result;
    final value = result.hundredths ?? 0;
    final (hint, isProblem) = _hint(result);
    final padding = MediaQuery.paddingOf(context);
    final hasField = widget.start != null;
    return AnnotatedRegion(
      // The phone's own buttons are over the white keypad here.
      value: appOverlayStyle.copyWith(
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Padding(
          padding: EdgeInsets.only(top: padding.top + 4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Keys shrink on short phones so the result always stays visible.
              final fixed =
                  12 +
                  5 * 6 +
                  (hasField ? 8 + 56 : 0) +
                  12 +
                  bottomInset(context);
              final keyHeight = ((constraints.maxHeight * 0.62 - fixed) / 5)
                  .clamp(36.0, 64.0);
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ScreenHeader(
                      title: 'Calculator',
                      leading: CircleIconButton(
                        icon: Icons.arrow_back_rounded,
                        label: 'Back',
                        onTap: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _Display(
                      calculation: _calculation,
                      isPercent: widget.isPercent,
                      hint: hint,
                      isProblem: isProblem,
                    ),
                  ),
                  // Percentages of money make no sense as a percentage.
                  if (!widget.isPercent && widget.ofMonth)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Row(
                        spacing: 6,
                        children: [
                          _QuickPill(
                            label: '% of salary',
                            onTap: () => _percentOf(
                              record.salary ?? 0,
                              '$month has no salary yet',
                            ),
                          ),
                          _QuickPill(
                            label: '% of unallocated',
                            flex: 4,
                            onTap: () => _percentOf(
                              record.unallocated,
                              '$month has no unallocated money',
                            ),
                          ),
                          _QuickPill(label: 'Split equally', onTap: _split),
                        ],
                      ),
                    ),
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      12,
                      12,
                      12,
                      12 + bottomInset(context),
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(34),
                      ),
                    ),
                    child: Column(
                      children: [
                        _keypad(keyHeight),
                        if (hasField) ...[
                          const SizedBox(height: 8),
                          PrimaryButton(
                            label: widget.isPercent
                                ? 'Use this percentage'
                                : 'Use this amount',
                            onTap: value <= 0 || value > _max
                                ? null
                                : () => Navigator.pop(
                                    context,
                                    AmountEntry.fromCents(value),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The calculation, its live result in large figures, and a short hint.
class _Display extends StatelessWidget {
  const _Display({
    required this.calculation,
    required this.isPercent,
    required this.hint,
    required this.isProblem,
  });

  final Calculation calculation;
  final bool isPercent;
  final String hint;
  final bool isProblem;

  @override
  Widget build(BuildContext context) {
    final value = calculation.result.hundredths;
    final String whole;
    final String cents;
    if (calculation.result.problem != null) {
      (whole, cents) = ('–', '');
    } else if (isPercent) {
      final sign = (value ?? 0) < 0 ? '−' : '';
      (whole, cents) = ('$sign${formatPercent((value ?? 0).abs())}', '');
    } else {
      final parts = splitMoney(value ?? 0, context.store.currency);
      (whole, cents) = (parts.whole, parts.cents);
    }
    // The figures are already large, so they do not follow the text size.
    return MediaQuery.withNoTextScaling(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 32,
              // Long calculations scroll and keep their end in view.
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  children: [
                    Text(
                      calculation.text,
                      style: appText(
                        22,
                        weight: FontWeight.w600,
                        color: AppColors.mutedOnDark,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(left: 4),
                      width: 2,
                      height: 24,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    text: whole,
                    children: [
                      TextSpan(
                        text: cents,
                        style: const TextStyle(color: AppColors.mutedOnDark),
                      ),
                    ],
                  ),
                  key: const ValueKey('result'),
                  style: appText(
                    54,
                    weight: FontWeight.w600,
                    letterSpacing: -1,
                    color: calculation.isEmpty
                        ? AppColors.mutedOnDark
                        : AppColors.white,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 24,
              child: AnimatedSwitcher(
                duration: AppMotion.quick,
                child: FittedBox(
                  key: ValueKey(hint),
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hint,
                    style: appText(
                      14,
                      color: isProblem
                          ? AppColors.warningOnDark
                          : AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({required this.label, required this.onTap, this.flex = 3});

  final String label;
  final VoidCallback onTap;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Pressable(
        onTap: onTap,
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: const ShapeDecoration(
            color: AppColors.cardRaised,
            shape: StadiumBorder(),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: appText(
                14,
                weight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
