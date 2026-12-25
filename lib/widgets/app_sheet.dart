import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Opens a white bottom sheet with large rounded top corners.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
    ),
    builder: (context) => AppSheet(title: title, child: builder(context)),
  );
}

class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom =
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.viewPaddingOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: const ShapeDecoration(
                color: AppColors.iconCircle,
                shape: StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: appText(20, weight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Says plainly that this version does not save anything yet.
void showPreviewNote(BuildContext context) =>
    showNote(context, 'Preview with sample data. Nothing is saved yet.');

/// Shows a short message above the navigation bar.
void showNote(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.cardRaised,
        margin: EdgeInsets.fromLTRB(20, 0, 20, navBarClearance(context)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Text(message, style: appText(14, color: AppColors.white)),
      ),
    );
}
