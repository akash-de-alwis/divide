import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Makes any widget tappable, with a small shrink while it is held.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.onLongPress,
    this.label,
    this.selected,
    this.expanded,
    this.pressedScale = 0.95,
    this.pressedTint,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  /// Spoken by screen readers; needed when the child has no text.
  final String? label;
  final bool? selected;

  /// Whether the part it opens is showing, when it opens one.
  final bool? expanded;
  final double pressedScale;

  /// Corners of the child. When given, the child also gets darker.
  final BorderRadius? pressedTint;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.quick,
  );
  late final _press = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
    reverseCurve: AppMotion.curve.flipped,
  );
  bool _held = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted && !_held) _controller.reverse();
    });
  }

  @override
  void dispose() {
    _press.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _down() {
    _held = true;
    _controller.forward();
  }

  /// A very quick tap still shows the whole press before it goes back.
  void _up() {
    _held = false;
    if (!_controller.isAnimating) _controller.reverse();
  }

  void _cancel() {
    _held = false;
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    var child = widget.child;
    if (widget.pressedTint case final corners?) {
      child = Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: FadeTransition(
              opacity: _press,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0x1A000000),
                  borderRadius: corners,
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Semantics(
      // Keeps the button separate from the text around it.
      container: true,
      button: true,
      label: widget.label,
      selected: widget.selected,
      expanded: widget.expanded,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onTapDown: widget.onTap == null ? null : (_) => _down(),
        onTapUp: (_) => _up(),
        onTapCancel: _cancel,
        child: ScaleTransition(
          scale: _press.drive(Tween(begin: 1, end: widget.pressedScale)),
          child: child,
        ),
      ),
    );
  }
}
