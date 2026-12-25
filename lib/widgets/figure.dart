import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Small label above an amount, for dark panels.
class Figure extends StatelessWidget {
  const Figure({
    super.key,
    required this.label,
    required this.value,
    this.warn = false,
  });

  final String label;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: appText(13, color: AppColors.mutedOnDark),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: appText(
              16,
              weight: FontWeight.w600,
              color: warn ? AppColors.warningOnDark : AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}
