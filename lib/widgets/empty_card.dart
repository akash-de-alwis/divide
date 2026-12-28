import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'cards.dart';
import 'list_row.dart';

/// Explains why a screen has nothing to show yet.
class EmptyCard extends StatelessWidget {
  const EmptyCard({
    super.key,
    this.icon,
    required this.title,
    required this.text,
    this.action,
  });

  /// Left out where the actions need the room.
  final IconData? icon;
  final String title;
  final String text;

  /// Button below the text.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return AppCard.white(
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: icon == null ? 24 : 36,
      ),
      child: Column(
        children: [
          if (icon case final icon?) ...[
            IconCircle(icon: icon, size: 64),
            const SizedBox(height: 18),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: appText(18, weight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: appText(14, color: AppColors.mutedOnLight, height: 1.45),
          ),
          if (action case final action?) ...[
            const SizedBox(height: 22),
            SizedBox(width: double.infinity, child: action),
          ],
        ],
      ),
    );
  }
}
