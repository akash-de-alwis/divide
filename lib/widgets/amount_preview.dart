import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';

/// The amount being typed, large, above the keypad of a white sheet.
class AmountPreview extends StatelessWidget {
  const AmountPreview({super.key, required this.entry, this.isPercent = false});

  final AmountEntry entry;
  final bool isPercent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          isPercent
              ? entry.displayPercent
              : entry.display(context.store.currency),
          style: appText(
            42,
            weight: FontWeight.w600,
            color: entry.text.isEmpty ? AppColors.mutedOnLight : AppColors.ink,
            letterSpacing: -1,
          ),
        ),
      ),
    );
  }
}
