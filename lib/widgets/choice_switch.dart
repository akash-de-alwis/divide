import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Grey pill of words whose black pill slides to the chosen one.
class ChoiceSwitch extends StatelessWidget {
  const ChoiceSwitch({
    super.key,
    required this.options,
    required this.index,
    required this.onSelect,
    this.height = 50,
  });

  /// At least two.
  final List<String> options;
  final int index;
  final ValueChanged<int> onSelect;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: const ShapeDecoration(
        color: AppColors.tile,
        shape: StadiumBorder(),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            duration: AppMotion.standard,
            curve: AppMotion.spring,
            alignment: Alignment(index / (options.length - 1) * 2 - 1, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / options.length,
              heightFactor: 1,
              child: const DecoratedBox(
                decoration: ShapeDecoration(
                  color: AppColors.ink,
                  shape: StadiumBorder(),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (i, option) in options.indexed)
                Expanded(
                  child: Pressable(
                    selected: i == index,
                    onTap: () {
                      if (i == index) return;
                      HapticFeedback.selectionClick();
                      onSelect(i);
                    },
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: AppMotion.standard,
                            style: appText(
                              14.5,
                              weight: FontWeight.w600,
                              color: i == index
                                  ? AppColors.white
                                  : AppColors.ink,
                            ),
                            child: Text(option),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
