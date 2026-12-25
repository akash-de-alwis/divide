import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// White pill of single letters whose orange circle slides to the chosen period.
class PeriodSwitch extends StatelessWidget {
  const PeriodSwitch({
    super.key,
    required this.options,
    required this.index,
    required this.onSelect,
  });

  /// The letter shown and the full name for screen readers.
  final List<(String, String)> options;

  final int index;
  final ValueChanged<int> onSelect;

  static const _size = 44.0;
  static const _step = 48.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const ShapeDecoration(
        color: AppColors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: AppColors.background,
            width: 5,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
      ),
      child: SizedBox(
        width: _step * (options.length - 1) + _size,
        height: _size,
        child: Stack(
          children: [
            // Counts in widths of the circle.
            AnimatedSlide(
              duration: AppMotion.slow,
              curve: AppMotion.bounce,
              offset: Offset(_step * index / _size, 0),
              child: const SizedBox.square(
                dimension: _size,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ),
            for (final (i, (letter, label)) in options.indexed)
              Positioned(
                left: _step * i,
                width: _size,
                height: _size,
                child: Pressable(
                  label: label,
                  selected: i == index,
                  onTap: () {
                    if (i == index) return;
                    HapticFeedback.selectionClick();
                    onSelect(i);
                  },
                  child: Center(
                    child: ExcludeSemantics(
                      child: AnimatedDefaultTextStyle(
                        duration: AppMotion.standard,
                        style: appText(
                          16,
                          weight: FontWeight.w600,
                          color: i == index ? AppColors.white : AppColors.ink,
                        ),
                        child: Text(letter, textScaler: TextScaler.noScaling),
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
