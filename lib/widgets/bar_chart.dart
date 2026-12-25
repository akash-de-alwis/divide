import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import 'pressable.dart';

/// One column of the chart.
class ChartBar {
  const ChartBar({
    required this.short,
    required this.long,
    required this.income,
    required this.spent,
  });

  final String short;
  final String long;
  final int income;

  /// Below zero when more money came back than went out.
  final int spent;
}

/// Thin rounded bars with income (orange) and what was spent (black).
/// The bars grow one after another when the chart appears. Tapping one moves the
/// detail box above it.
class BarChart extends StatefulWidget {
  const BarChart({
    super.key,
    required this.data,
    required this.selected,
    required this.onSelect,
  });

  final List<ChartBar> data;
  final int selected;
  final ValueChanged<int> onSelect;

  static const _plotHeight = 150.0;

  @override
  State<BarChart> createState() => _BarChartState();
}

class _BarChartState extends State<BarChart>
    with SingleTickerProviderStateMixin {
  static const _tooltipWidth = 190.0;
  static const _tooltipHeight = 78.0;
  static const _plotHeight = BarChart._plotHeight;
  static const _axisWidth = 30.0;

  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  )..forward();
  late List<Animation<double>> _growing = _growOneByOne();

  /// The last bar starts when the first is almost half done.
  List<Animation<double>> _growOneByOne() => [
    for (var i = 0; i < widget.data.length; i++)
      if (0.4 * i / widget.data.length case final start)
        _controller.drive(
          CurveTween(
            curve: Interval(start, start + 0.6, curve: AppMotion.spring),
          ),
        ),
  ];

  @override
  void didUpdateWidget(BarChart old) {
    super.didUpdateWidget(old);
    if (old.data.length != widget.data.length) _growing = _growOneByOne();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Smallest tidy axis maximum (in cents) with three equal steps.
  static int _axisMax(int largest) {
    var unit = 100;
    while (true) {
      for (final factor in [3, 6, 15, 30]) {
        if (unit * factor >= largest) return unit * factor;
      }
      unit *= 10;
    }
  }

  @override
  Widget build(BuildContext context) {
    final BarChart(:data, :selected, :onSelect) = widget;
    final max = _axisMax(
      data.fold(0, (m, bar) => math.max(m, math.max(bar.income, bar.spent))),
    );
    return MediaQuery.withNoTextScaling(
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final column = (constraints.maxWidth - _axisWidth) / data.length;
              final center = _axisWidth + column * (selected + 0.5);
              final double left = (center - _tooltipWidth / 2).clamp(
                0.0,
                math.max(0.0, constraints.maxWidth - _tooltipWidth),
              );
              return SizedBox(
                height: _tooltipHeight + 12 + _plotHeight + 28,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: _tooltipHeight + 12,
                      height: _plotHeight,
                      child: _Grid(max: max, axisWidth: _axisWidth),
                    ),
                    AnimatedPositioned(
                      duration: AppMotion.standard,
                      curve: AppMotion.spring,
                      left: center - 0.5,
                      top: _tooltipHeight,
                      width: 1,
                      height: _plotHeight + 12,
                      child: const ColoredBox(color: AppColors.iconCircle),
                    ),
                    Positioned(
                      left: _axisWidth,
                      right: 0,
                      top: _tooltipHeight + 12,
                      bottom: 0,
                      child: RepaintBoundary(
                        child: Row(
                          children: [
                            for (final (i, period) in data.indexed)
                              Expanded(
                                child: _BarColumn(
                                  period: period,
                                  max: max,
                                  grow: _growing[i],
                                  semanticLabel:
                                      '${period.long}, income '
                                      '${context.money(period.income)}, '
                                      'spent ${context.money(period.spent)}',
                                  selected: i == selected,
                                  onTap: () => onSelect(i),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: AppMotion.standard,
                      curve: AppMotion.spring,
                      left: left,
                      top: 0,
                      width: _tooltipWidth,
                      height: _tooltipHeight,
                      child: _Tooltip(period: data[selected]),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(color: AppColors.accent, label: 'Income'),
              SizedBox(width: 24),
              _Legend(color: AppColors.ink, label: 'Spent'),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.period,
    required this.max,
    required this.grow,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final ChartBar period;
  final int max;
  final Animation<double> grow;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  Widget _bar(int cents, Color color) => AnimatedFractionallySizedBox(
    duration: AppMotion.standard,
    curve: AppMotion.curve,
    heightFactor: math.max(0, cents) / max,
    alignment: Alignment.bottomCenter,
    child: SizedBox(
      key: ValueKey((period.short, color)),
      width: 8,
      child: CustomPaint(painter: _BarPainter(color, grow)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final income = _bar(period.income, AppColors.accent);
    final spent = _bar(period.spent, AppColors.ink);
    // The shorter bar goes in front, so neither can hide the other.
    final bars = period.spent > period.income
        ? [spent, income]
        : [income, spent];
    return Pressable(
      onTap: onTap,
      selected: selected,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: BarChart._plotHeight,
              child: Stack(
                alignment: Alignment.bottomCenter,
                fit: StackFit.expand,
                children: [
                  for (final bar in bars)
                    Align(alignment: Alignment.bottomCenter, child: bar),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    period.short,
                    style: appText(
                      11.5,
                      weight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.ink : AppColors.mutedOnLight,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws a bar up to the part of its height it has grown to, which needs no
/// building or layout while it moves.
class _BarPainter extends CustomPainter {
  _BarPainter(this.color, this.grow) : super(repaint: grow);

  final Color color;
  final Animation<double> grow;

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height * (1 - grow.value);
    canvas.drawRRect(
      RRect.fromLTRBR(
        0,
        top,
        size.width,
        size.height,
        const Radius.circular(4),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.color != color || old.grow != grow;
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({required this.period});

  final ChartBar period;

  Widget _line(Color dot, String amount) => Row(
    children: [
      _Dot(color: dot, size: 7),
      const SizedBox(width: 7),
      Text(
        amount,
        style: appText(13, weight: FontWeight.w700, color: AppColors.ink),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            period.long,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appText(11.5, color: AppColors.mutedOnLight),
          ),
          _line(AppColors.accent, context.money(period.income)),
          _line(AppColors.ink, context.money(period.spent)),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _Dot(color: color, size: 11),
      const SizedBox(width: 8),
      Text(label, style: appText(13, color: AppColors.ink)),
    ],
  );
}

/// Four faint dashed lines with their amounts on the left.
class _Grid extends StatelessWidget {
  const _Grid({required this.max, required this.axisWidth});

  final int max;
  final double axisWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GridPainter(axisWidth),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i <= 3; i++)
            Positioned(
              left: 0,
              top: BarChart._plotHeight * i / 3 - 7,
              height: 14,
              child: Text(
                compactMoney(max * (3 - i) ~/ 3),
                style: appText(
                  10.5,
                  color: AppColors.mutedOnLight,
                  height: 1.3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.left);

  final double left;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      for (var x = left; x < size.width; x += 9) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 5, size.width), y),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.left != left;
}
