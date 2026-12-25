import 'dart:math' as math;

/// Chooses which periods a chart shows: a block of at most [most] that
/// contains [selected], counted back from the newest one. Blocks do not move
/// while a bar inside them is tapped.
({int first, int last}) chartWindow({
  required int oldest,
  required int newest,
  required int selected,
  required int least,
  int most = 10,
}) {
  final end = math.max(newest, selected);
  final last = end - (end - selected) ~/ most * most;
  final first = math.max(last - most + 1, math.min(oldest, selected));
  return (first: math.min(first, last - least + 1), last: last);
}
