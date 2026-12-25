import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Row for white cards: round grey icon, title, small line, amount.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.showDivider = true,
    this.iconColor,
    this.warn = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  /// Fills the icon circle and makes the icon white.
  final Color? iconColor;

  /// Writes the subtitle in red.
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.line))
            : null,
      ),
      child: Row(
        children: [
          IconCircle(
            icon: icon,
            background: iconColor ?? AppColors.iconCircle,
            foreground: iconColor == null ? AppColors.ink : AppColors.white,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(
                    15,
                    weight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                if (subtitle case final subtitle?) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(
                      12,
                      color: warn ? AppColors.warning : AppColors.mutedOnLight,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (value case final value?)
            // Very large amounts shrink instead of pushing out the title.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: appText(
                    15,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ?trailing,
        ],
      ),
    );
    if (onTap == null) return row;
    return Pressable(onTap: onTap, pressedScale: 0.98, child: row);
  }
}

class IconCircle extends StatelessWidget {
  const IconCircle({
    super.key,
    required this.icon,
    this.size = 46,
    this.background = AppColors.iconCircle,
    this.foreground = AppColors.ink,
  });

  final IconData icon;
  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: background),
      child: Icon(icon, size: size * 0.48, color: foreground),
    );
  }
}
