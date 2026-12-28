import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'animated_items.dart';

/// A sliver of [AnimatedItems] that can be dragged into another order by their
/// [DragHandle].
class ReorderableItems<T> extends StatelessWidget {
  const ReorderableItems({
    super.key,
    required this.items,
    required this.keyOf,
    required this.onMove,
    required this.itemBuilder,
  });

  final List<T> items;
  final Object Function(T item) keyOf;

  /// The item at [from] of [shown] was dropped at [to]. A removed item is
  /// part of [shown] until it has closed.
  final void Function(List<T> shown, int from, int to) onMove;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  @override
  Widget build(BuildContext context) => AnimatedItems(
    items: items,
    keyOf: keyOf,
    startsEmpty: true,
    layout: (_, shown, builder) => SliverReorderableList(
      itemCount: shown.length,
      onReorderItem: (from, to) => onMove(shown, from, to),
      onReorderStart: (_) => HapticFeedback.mediumImpact(),
      proxyDecorator: (child, _, animation) => ScaleTransition(
        scale: Tween(begin: 1.0, end: 1.03).animate(animation),
        child: Material(type: MaterialType.transparency, child: child),
      ),
      itemBuilder: (context, i) => builder(context, i)!,
    ),
    itemBuilder: itemBuilder,
  );
}

class DragHandle extends StatelessWidget {
  const DragHandle({super.key, required this.index, required this.name});

  /// Place in the list.
  final int index;

  /// What is moved, for screen readers.
  final String name;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: 'Drag to move $name',
      child: const SizedBox(
        width: 38,
        height: 56,
        child: Align(
          alignment: Alignment.centerRight,
          child: Icon(Icons.drag_handle_rounded, color: AppColors.mutedOnLight),
        ),
      ),
    ),
  );
}
