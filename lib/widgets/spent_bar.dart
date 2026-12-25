import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/divide_record.dart';
import '../theme/app_theme.dart';
import 'cards.dart';
import 'figure.dart';

extension SpentLabels on DivideRecord {
  String get spentLabel => isSavings ? 'Saved' : 'Spent';

  String get remainingLabel => switch ((isSavings, (remaining ?? 0) < 0)) {
    (false, false) => 'Left',
    (false, true) => 'Overspent',
    (true, false) => 'Left to save',
    (true, true) => 'Extra saved',
  };
}

/// Fills up with what was spent, and turns red when that is too much.
class SpentLine extends StatelessWidget {
  const SpentLine({super.key, required this.divide, this.onDark = false});

  final DivideRecord divide;
  final bool onDark;

  @override
  Widget build(BuildContext context) => ProgressLine(
    value: divide.cents == 0 ? 0 : divide.spent / divide.cents,
    color: !divide.isOverspent
        ? divide.colour.color
        : onDark
        ? AppColors.warningOnDark
        : AppColors.warning,
    track: onDark ? AppColors.cardRaised : AppColors.line,
  );
}

/// Planned, spent and left of one divide, for white cards.
class SpentSummary extends StatelessWidget {
  const SpentSummary({super.key, required this.divide});

  final DivideRecord divide;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SpentLine(divide: divide),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: Figure(
                label: 'Planned',
                value: context.money(divide.cents),
                onLight: true,
              ),
            ),
            Expanded(
              child: Figure(
                label: divide.spentLabel,
                value: context.money(divide.spent),
                onLight: true,
              ),
            ),
            Expanded(
              child: Figure(
                label: divide.remainingLabel,
                value: switch (divide.remaining) {
                  final remaining? => context.money(remaining.abs()),
                  null => '–',
                },
                warn: divide.isOverspent,
                onLight: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
