import 'package:material_ui/material_ui.dart';

import '../screens/month_sheet.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import 'buttons.dart';
import 'pressable.dart';

/// A month between two arrows. Tapping the name opens the full list.
class MonthStepper extends StatelessWidget {
  const MonthStepper({
    super.key,
    required this.month,
    required this.onChanged,
    this.onLight = false,
  });

  final Month month;
  final ValueChanged<Month> onChanged;
  final bool onLight;

  Future<void> _pick(BuildContext context) async {
    final picked = await showMonthSheet(context, month);
    if (picked != null && context.mounted) onChanged(picked);
  }

  void _step(int months) {
    final next = month + months;
    if (next.isAllowed) onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleIconButton(
          icon: Icons.chevron_left_rounded,
          label: 'Month before',
          size: 44,
          onLight: onLight,
          onTap: () => _step(-1),
        ),
        Expanded(
          child: Pressable(
            onTap: () => _pick(context),
            child: SizedBox(
              height: 44,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedSwitcher(
                    duration: AppMotion.standard,
                    child: Text(
                      month.label,
                      key: ValueKey(month),
                      style: appText(
                        17,
                        weight: FontWeight.w600,
                        color: onLight ? AppColors.ink : AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        CircleIconButton(
          icon: Icons.chevron_right_rounded,
          label: 'Month after',
          size: 44,
          onLight: onLight,
          onTap: () => _step(1),
        ),
      ],
    );
  }
}
