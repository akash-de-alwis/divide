import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Small rounded button for dark screens. It turns white when [selected].
class DarkPill extends StatelessWidget {
  const DarkPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.iconColor,
    this.trailing,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  /// Fills a circle behind the icon.
  final Color? iconColor;
  final IconData? trailing;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.white;
    return Pressable(
      onTap: onTap,
      selected: selected ? true : null,
      child: AnimatedContainer(
        duration: AppMotion.quick,
        height: 42,
        padding: EdgeInsets.only(
          left: iconColor == null ? 14 : 5,
          right: trailing == null ? 14 : 10,
        ),
        decoration: ShapeDecoration(
          color: selected ? AppColors.white : AppColors.cardRaised,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?) ...[
              if (iconColor case final fill?)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                  ),
                  child: Icon(icon, size: 17, color: AppColors.white),
                )
              else
                Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(14, weight: FontWeight.w600, color: color),
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: 6),
              Icon(trailing, size: 18, color: color),
            ],
          ],
        ),
      ),
    );
  }
}
