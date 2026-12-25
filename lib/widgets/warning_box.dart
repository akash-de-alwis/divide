import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Red message that stands out on dark and white cards.
class WarningBox extends StatelessWidget {
  const WarningBox(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warningPanel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 22,
            color: AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: appText(
                13.5,
                weight: FontWeight.w600,
                color: AppColors.warning,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
