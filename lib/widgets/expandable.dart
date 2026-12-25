import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Opens and closes a part of a card smoothly. What is inside is only built
/// while it can be seen.
class Expandable extends StatefulWidget {
  const Expandable({super.key, required this.header, required this.builder});

  /// Builds the part that is always visible. [turns] rotates an arrow.
  final Widget Function(bool open, Animation<double> turns, VoidCallback toggle)
  header;
  final WidgetBuilder builder;

  @override
  State<Expandable> createState() => _ExpandableState();
}

class _ExpandableState extends State<Expandable>
    with SingleTickerProviderStateMixin {
  bool _open = false;
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.standard,
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      // Fully closed, so what was inside can go.
      if (status == AnimationStatus.dismissed) setState(() {});
    });
  }

  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
    reverseCurve: AppMotion.curve.flipped,
  );
  late final _turns = Tween(begin: 0.0, end: 0.5).animate(_curve);

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    _open ? _controller.forward() : _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.header(_open, _turns, _toggle),
        if (_open || !_controller.isDismissed)
          SizeTransition(
            sizeFactor: _curve,
            alignment: Alignment.topCenter,
            child: FadeTransition(
              opacity: _curve,
              child: widget.builder(context),
            ),
          ),
      ],
    );
  }
}
