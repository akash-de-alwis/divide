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

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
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
        onTapDown: widget.onTap == null ? null : (_) => _setDown(true),
        onTapUp: (_) => _setDown(false),
        onTapCancel: () => _setDown(false),
        child: AnimatedScale(
          scale: _down ? widget.pressedScale : 1,
          duration: AppMotion.quick,
          curve: AppMotion.curve,
          child: widget.child,
        ),
      ),
    );
  }
}
