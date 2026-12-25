import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Centred screen title with optional round buttons on either side.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          SizedBox(width: 48, child: leading),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: appText(
                20,
                weight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ),
          SizedBox(width: 48, child: trailing),
        ],
      ),
    );
  }
}
