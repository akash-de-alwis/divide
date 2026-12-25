import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

typedef NavItem = ({IconData icon, String label});

/// Floating black pill whose orange circle slides to the selected tab.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onSelect,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: _bar());
  }

  Widget _bar() {
    return Container(
      height: navBarHeight,
      padding: const EdgeInsets.all(7),
      decoration: ShapeDecoration(
        color: AppColors.background,
        shape: StadiumBorder(
          side: BorderSide(color: AppColors.white.withValues(alpha: 0.10)),
        ),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final circle = constraints.maxHeight;
          // The first and last circles touch the ends of the pill.
          final step = (constraints.maxWidth - circle) / (items.length - 1);
          return Stack(
            children: [
              // Counts in widths of the circle, and moves without a new layout.
              AnimatedSlide(
                duration: AppMotion.slow,
                curve: AppMotion.bounce,
                offset: Offset(step * index / circle, 0),
                child: SizedBox.square(
                  dimension: circle,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
              for (final (i, item) in items.indexed)
                Positioned(
                  left: step * i,
                  width: circle,
                  height: circle,
                  child: Pressable(
                    label: item.label,
                    selected: i == index,
                    onTap: () {
                      if (i == index) return;
                      HapticFeedback.selectionClick();
                      onSelect(i);
                    },
                    child: TweenAnimationBuilder<Color?>(
                      duration: AppMotion.standard,
                      tween: ColorTween(
                        end: i == index
                            ? AppColors.white
                            : const Color(0xFFB5B5B9),
                      ),
                      builder: (_, color, _) =>
                          Icon(item.icon, size: 24, color: color),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
