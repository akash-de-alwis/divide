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

  /// The planned amount, in words while an Auto divide has none.
  String plannedText(BuildContext context) =>
      notSet ? notSetYet : context.money(cents);
}

/// Shown instead of the amount of an Auto divide that has none.
const notSetYet = 'Not set yet';

/// Shown instead of the amount of a sub-item that has none.
const noAmountSet = 'No amount set';

/// Explains why planned, spent and left do not add up: money went to
/// sub-items without an amount. Shows nothing when they do.
class UnplannedNote extends StatelessWidget {
  const UnplannedNote({super.key, required this.divide, this.onDark = false});

  final DivideRecord divide;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (divide.notSet || divide.spentUnplanned == 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        '${context.money(divide.spentUnplanned)} '
        '${divide.spentLabel.toLowerCase()} with no amount set',
        style: appText(
          12.5,
          color: onDark ? AppColors.mutedOnDark : AppColors.mutedOnLight,
        ),
      ),
    );
  }
}

/// Fills up with what was spent, and turns red when that is too much.
class SpentLine extends StatelessWidget {
  const SpentLine({super.key, required this.divide, this.onDark = false});

  final DivideRecord divide;
  final bool onDark;

  @override
  Widget build(BuildContext context) => ProgressLine(
    value: divide.cents == 0 ? 0 : divide.spentOfPlan / divide.cents,
    color: !divide.isOverspent
        ? divide.colour.color
        : onDark
        ? AppColors.warningOnDark
        : AppColors.warning,
    track: onDark ? AppColors.cardRaised : AppColors.line,
  );
}

/// Planned, spent and left of one divide, with a bar, for white cards.
class SpentSummary extends StatelessWidget {
  const SpentSummary({super.key, required this.divide});

  final DivideRecord divide;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SpentLine(divide: divide),
        const SizedBox(height: 12),
        SpentFigures(divide: divide),
      ],
    );
  }
}

/// Planned, spent and left of one divide, for white cards.
class SpentFigures extends StatelessWidget {
  const SpentFigures({super.key, required this.divide});

  final DivideRecord divide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: Figure(
                label: 'Planned',
                value: divide.plannedText(context),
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
        UnplannedNote(divide: divide),
      ],
    );
  }
}
