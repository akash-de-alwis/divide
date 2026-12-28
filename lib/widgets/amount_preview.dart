import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../screens/calculator_screen.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import 'buttons.dart';

/// The amount being typed, large, above the keypad of a white sheet, with a
/// button that opens the calculator.
class AmountPreview extends StatelessWidget {
  const AmountPreview({
    super.key,
    required this.entry,
    required this.month,
    required this.onChanged,
    this.isPercent = false,
    this.divide,
    this.ofMonth = true,
  });

  final AmountEntry entry;

  /// The month the amount belongs to.
  final Month month;

  /// Called with the amount from the calculator.
  final ValueChanged<AmountEntry> onChanged;
  final bool isPercent;

  /// The id of the divide the amount belongs to.
  final int? divide;

  /// Whether the calculator may use and change the divides of [month].
  final bool ofMonth;

  Future<void> _calculate(BuildContext context) async {
    final amount = await calculateAmount(
      context,
      month: month,
      entry: entry,
      isPercent: isPercent,
      divide: divide,
      ofMonth: ofMonth,
    );
    if (amount != null && context.mounted) onChanged(amount);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          // As wide as the button, so the amount stays in the middle.
          const SizedBox(width: 48),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                isPercent
                    ? entry.displayPercent
                    : entry.display(context.store.currency),
                style: appText(
                  42,
                  weight: FontWeight.w600,
                  color: entry.text.isEmpty
                      ? AppColors.mutedOnLight
                      : AppColors.ink,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
          CircleIconButton(
            icon: Icons.calculate_outlined,
            label: 'Calculator',
            onLight: true,
            onTap: () => _calculate(context),
          ),
        ],
      ),
    );
  }
}
