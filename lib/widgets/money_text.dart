import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';

/// Big amount with grey cents that counts to its new value when it changes.
class BalanceText extends StatelessWidget {
  const BalanceText({
    super.key,
    required this.cents,
    this.size = 46,
    this.color = AppColors.white,
  });

  final int cents;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final currency = context.savedStore.currency;
    return Semantics(
      label: context.money(cents),
      excludeSemantics: true,
      child: RepaintBoundary(
        child: TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: cents),
          duration: AppMotion.slow,
          curve: AppMotion.curve,
          builder: (context, value, _) {
            final parts = splitMoney(value, currency);
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  text: parts.whole,
                  children: [
                    TextSpan(
                      text: parts.cents,
                      style: const TextStyle(color: Color(0xFF6C6C70)),
                    ),
                  ],
                ),
                style: appText(
                  size,
                  weight: FontWeight.w600,
                  color: color,
                  letterSpacing: -1,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
