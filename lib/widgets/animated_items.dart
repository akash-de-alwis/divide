import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A list whose items fade and slide in one after another when it appears.
/// Later, a new item opens up and a removed one closes smoothly. When many
/// items change at once, such as by a filter, the new ones only fade in.
class AnimatedItems<T> extends StatefulWidget {
  const AnimatedItems({
    super.key,
    required this.items,
    required this.keyOf,
    required this.itemBuilder,
    this.frame,
    this.layout,
    this.startsEmpty = false,
  });

  final List<T> items;

  /// Tells items apart. Two items of one list never have the same.
  final Object Function(T item) keyOf;

  /// [index] is the place in [items]. A removed item keeps its last one.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Goes around an item and does not fade, such as the card behind a row.
  final Widget Function(T item, int index, Widget child)? frame;

  /// Arranges the items, by default in a column. A removed one is part of
  /// [shown] until it has closed.
  final Widget Function(
    BuildContext context,
    List<T> shown,
    NullableIndexedWidgetBuilder builder,
  )?
  layout;

  /// Builds the items one frame after the list appears. Nobody sees it, because
  /// they come in from nothing, and the screen around them starts moving sooner.
  /// Not for a list that is already scrolled, which would lose its place.
  final bool startsEmpty;

  @override
  State<AnimatedItems<T>> createState() => _AnimatedItemsState<T>();
}

/// A removed item, its last index, and the key of the item it stood below.
typedef _Leaving<T> = ({T item, int index, Object? below});

class _AnimatedItemsState<T> extends State<AnimatedItems<T>>
    with SingleTickerProviderStateMixin {
  /// More changes than this do not open or close one by one.
  static const _few = 3;

  /// Items after this one come in together with it.
  static const _lastStep = 6;
  static const _step = 0.06;

  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  /// One for each step, made once so rows are not animated by new objects.
  late final _steps = [
    for (var i = 0; i <= _lastStep; i++)
      _controller.drive(
        CurveTween(
          curve: Interval(
            i * _step,
            1 - (_lastStep - i) * _step,
            curve: AppMotion.curve,
          ),
        ),
      ),
  ];
  late final _opening = _controller.drive(CurveTween(curve: AppMotion.curve));

  /// Waits a moment, because a screen may still be closing in front of it.
  late final _closing = _controller.drive(
    Tween(begin: 1.0, end: 0.0).chain(
      CurveTween(curve: const Interval(0.25, 1, curve: Curves.easeInOutCubic)),
    ),
  );

  /// Keys of the items coming in.
  late Set<Object> _new;

  /// Whether the new items also open up to their height.
  bool _opens = false;
  List<_Leaving<T>> _leaving = [];

  late bool _isEmpty = widget.startsEmpty;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted) {
        setState(() {
          _new = const {};
          _leaving = [];
        });
      }
    });
    _new = _keys();
    if (_isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fill());
    } else {
      _controller.forward();
    }
  }

  void _fill() {
    if (!mounted) return;
    setState(() {
      _isEmpty = false;
      _new = _keys();
    });
    _controller.forward();
  }

  Set<Object> _keys() => {for (final item in widget.items) widget.keyOf(item)};

  @override
  void didUpdateWidget(AnimatedItems<T> old) {
    super.didUpdateWidget(old);
    if (_isEmpty || identical(old.items, widget.items)) return;
    final before = {for (final item in old.items) old.keyOf(item)};
    final now = _keys();
    final added = now.difference(before);
    final removed = before.difference(now);
    if (added.isEmpty && removed.isEmpty) return;
    _new = added;
    _opens = added.length + removed.length <= _few;
    _leaving = [];
    if (_opens) {
      Object? below;
      for (final (i, item) in old.items.indexed) {
        final key = old.keyOf(item);
        if (removed.contains(key)) {
          _leaving.add((item: item, index: i, below: below));
        } else {
          below = key;
        }
      }
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The items with the removed ones where they stood.
  List<(T item, int index, bool leaving)> _merged() {
    List<(T, int, bool)> after(Object? key) => [
      for (final gone in _leaving)
        if (gone.below == key) (gone.item, gone.index, true),
    ];
    return [
      ...after(null),
      for (final (i, item) in widget.items.indexed) ...[
        (item, i, false),
        if (_leaving.isNotEmpty) ...after(widget.keyOf(item)),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final merged = _isEmpty ? <(T, int, bool)>[] : _merged();
    if (widget.layout case final layout?) {
      return layout(context, [for (final (item, _, _) in merged) item], (
        context,
        i,
      ) {
        if (i < 0 || i >= merged.length) return null;
        final (item, index, leaving) = merged[i];
        return _row(context, item, index, leaving: leaving);
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (item, index, leaving) in merged)
          _row(context, item, index, leaving: leaving),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    T item,
    int index, {
    required bool leaving,
  }) {
    const done = kAlwaysCompleteAnimation;
    final key = widget.keyOf(item);
    final Animation<double> size;
    final Animation<double> show;
    if (leaving) {
      size = show = _closing;
    } else if (_controller.isCompleted || !_new.contains(key)) {
      size = show = done;
    } else if (_opens) {
      size = show = _opening;
    } else {
      size = done;
      show = _steps[index.clamp(0, _lastStep)];
    }
    Widget row = FadeTransition(
      opacity: show,
      child: _Rise(
        progress: show,
        child: widget.itemBuilder(context, item, index),
      ),
    );
    if (widget.frame case final frame?) row = frame(item, index, row);
    return IgnorePointer(
      key: ValueKey(key),
      // Tapping something that is already gone would open nothing.
      ignoring: leaving,
      child: SizeTransition(
        sizeFactor: size,
        alignment: Alignment.topCenter,
        child: row,
      ),
    );
  }
}

/// Moves up the last few pixels into its place.
class _Rise extends AnimatedWidget {
  const _Rise({required Animation<double> progress, required this.child})
    : super(listenable: progress);

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, 14 * (1 - (listenable as Animation<double>).value)),
    child: child,
  );
}
