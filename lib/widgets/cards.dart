import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Large rounded panel, dark by default or white.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  }) : color = AppColors.card;

  const AppCard.white({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  }) : color = AppColors.white;

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: child,
    );
  }
}

/// Card heading in muted text with an optional action on the right.
class CardHeader extends StatelessWidget {
  const CardHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: appText(
              15,
              weight: FontWeight.w600,
              color: AppColors.mutedOnLight,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Rounded progress line that fills up when it first appears.
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    super.key,
    required this.value,
    this.color = AppColors.accent,
    this.track = AppColors.line,
  });

  final double value;
  final Color color;
  final Color track;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: AppMotion.slow,
      curve: AppMotion.curve,
      builder: (context, value, _) => CustomPaint(
        size: const Size(double.infinity, 6),
        painter: _LinePainter(value, color, track),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.value, this.color, this.track);

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    void line(double width, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & Size(width, size.height),
        Radius.circular(size.height / 2),
      ),
      Paint()..color = color,
    );
    line(size.width, track);
    if (value > 0) line(size.width * value, color);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.value != value || old.color != color || old.track != track;
}
