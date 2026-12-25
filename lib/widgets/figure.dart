import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Small label above an amount, for dark panels or white cards.
class Figure extends StatelessWidget {
  const Figure({
    super.key,
    required this.label,
    required this.value,
    this.warn = false,
    this.onLight = false,
  });

  final String label;
  final String value;
  final bool warn;
  final bool onLight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: appText(
            13,
            color: onLight ? AppColors.mutedOnLight : AppColors.mutedOnDark,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: appText(
              16,
              weight: FontWeight.w600,
              color: switch ((warn, onLight)) {
                (true, true) => AppColors.warning,
                (true, false) => AppColors.warningOnDark,
                (false, true) => AppColors.ink,
                (false, false) => AppColors.white,
              },
            ),
          ),
        ),
      ],
    );
  }
}
