import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A ring with a coloured piece for each share, starting at the top. It draws
/// itself when it first appears, and the [selected] piece is thicker.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.parts,
    required this.selected,
    required this.onSelect,
    required this.child,
    this.size = 200,
  });

  final List<({int size, Color color})> parts;
  final int? selected;
  final ValueChanged<int> onSelect;

  /// Shown in the middle.
  final Widget child;
  final double size;

  static const _thin = 20.0;
  static const _thick = 28.0;

  void _tap(Offset position) {
    final from = position - Offset(size / 2, size / 2);
    // The hole and the corners are not part of any piece.
    if (from.distance > size / 2 || from.distance < size / 2 - 44) return;
    final turn = (from.direction / (2 * math.pi) + 0.25) % 1;
    final whole = parts.fold(0, (sum, part) => sum + part.size);
    var end = 0;
    for (final (i, part) in parts.indexed) {
      end += part.size;
      if (turn * whole < end) return onSelect(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: (details) => _tap(details.localPosition),
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.slow,
          curve: AppMotion.curve,
          builder: (context, grow, child) => CustomPaint(
            painter: _DonutPainter(parts, selected, grow),
            child: child,
          ),
          child: Padding(
            padding: const EdgeInsets.all(_thick + 12),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter(this.parts, this.selected, this.grow);

  final List<({int size, Color color})> parts;
  final int? selected;
  final double grow;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = parts.fold(0, (sum, part) => sum + part.size);
    if (whole == 0) return;
    // The middle of the ring, so a thicker piece grows to both sides.
    final radius = size.width / 2 - DonutChart._thick / 2;
    final circle = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final gap = parts.length > 1 ? 2.5 / radius : 0.0;
    var start = -math.pi / 2;
    for (final (i, part) in parts.indexed) {
      final sweep = 2 * math.pi * part.size / whole * grow;
      final space = math.min(gap, sweep / 2);
      canvas.drawArc(
        circle,
        start + space / 2,
        sweep - space,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == selected ? DonutChart._thick : DonutChart._thin
          ..color = part.color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.grow != grow || old.selected != selected || old.parts != parts;
}
