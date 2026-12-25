import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Opens a white bottom sheet with large rounded top corners. It follows the
/// finger and closes when it is pulled or thrown down.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // [AppSheet] draws the sheet and moves it with the finger, because the
    // usual one stays in place under content that can scroll.
    enableDrag: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    sheetAnimationStyle: AnimationStyle(
      curve: AppMotion.spring,
      reverseCurve: AppMotion.spring.flipped,
      duration: AppMotion.slow,
      reverseDuration: const Duration(milliseconds: 250),
    ),
    builder: (context) => AppSheet(title: title, child: builder(context)),
  );
}

class AppSheet extends StatefulWidget {
  const AppSheet({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  State<AppSheet> createState() => _AppSheetState();
}

class _AppSheetState extends State<AppSheet>
    with SingleTickerProviderStateMixin {
  /// How many pixels the sheet is below its place.
  late final _pulled = AnimationController.unbounded(vsync: this);
  late final _scroll = _SheetScrollController(this);

  bool _dragging = false;
  bool _closing = false;

  /// A faster throw than this (pixels per second) closes the sheet.
  static const _throw = 700.0;
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 600,
  );

  @override
  void dispose() {
    _scroll.dispose();
    _pulled.dispose();
    super.dispose();
  }

  void _drag(double distance) {
    if (_closing) return;
    _dragging = true;
    _pulled.value = math.max(0, _pulled.value + distance);
  }

  /// The finger left the screen, moving down with [velocity].
  Future<void> _release(double velocity) async {
    if (!_dragging) return;
    _dragging = false;
    final far = _pulled.value > context.size!.height * 0.35;
    if (_pulled.value > 0 && (velocity > _throw || far && velocity > -_throw)) {
      _closing = true;
      await Navigator.maybePop(context);
      // Still open when something did not allow closing.
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      _closing = false;
    }
    if (AppMotion.reduced(context)) {
      _pulled.value = 0;
    } else {
      _pulled.animateWith(
        SpringSimulation(
          _spring,
          _pulled.value,
          0,
          math.min(velocity, 0),
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom =
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.viewPaddingOf(context).bottom;
    return AnimatedBuilder(
      animation: _pulled,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, math.max(0, _pulled.value)),
        child: child,
      ),
      child: RepaintBoundary(
        child: GestureDetector(
          excludeFromSemantics: true,
          onVerticalDragUpdate: (details) => _drag(details.primaryDelta!),
          onVerticalDragEnd: (details) => _release(details.primaryVelocity!),
          onVerticalDragCancel: () => _release(0),
          child: Material(
            color: AppColors.white,
            clipBehavior: Clip.antiAlias,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
            child: SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottom),
              child: _content(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content() => Column(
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
        widget.title,
        style: appText(20, weight: FontWeight.w700, color: AppColors.ink),
      ),
      const SizedBox(height: 16),
      widget.child,
    ],
  );
}

/// Scrolls the content of a sheet, and moves the sheet itself when the content
/// is already at its top and is pulled further down.
class _SheetScrollController extends ScrollController {
  _SheetScrollController(this.sheet);

  final _AppSheetState sheet;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    sheet: sheet,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required this.sheet,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final _AppSheetState sheet;

  @override
  void applyUserOffset(double delta) {
    final atTop = pixels <= minScrollExtent;
    if (sheet._pulled.value > 0 || (atTop && delta > 0)) {
      sheet._drag(delta);
    } else {
      super.applyUserOffset(delta);
    }
  }

  @override
  void goBallistic(double velocity) {
    if (sheet._dragging) {
      goIdle();
      // Scrolling counts the other way round.
      sheet._release(-velocity);
    } else {
      super.goBallistic(velocity);
    }
  }
}

/// Shows a short message above the navigation bar, with an Undo button when
/// [onUndo] is given.
void showNote(
  BuildContext context,
  String message, {
  Future<void> Function()? onUndo,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final margin = EdgeInsets.fromLTRB(20, 0, 20, navBarClearance(context));

  void show(String message, SnackBarAction? action) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.cardRaised,
        margin: margin,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Text(message, style: appText(14, color: AppColors.white)),
        action: action,
        // By default a message with a button never goes away by itself.
        persist: false,
        duration: Duration(seconds: action == null ? 4 : 6),
      ),
    );

  show(
    message,
    onUndo == null
        ? null
        : SnackBarAction(
            label: 'Undo',
            textColor: AppColors.accent,
            onPressed: () async {
              try {
                await onUndo();
              } on Object catch (error, stack) {
                FlutterError.reportError(
                  FlutterErrorDetails(
                    exception: error,
                    stack: stack,
                    library: 'divide',
                  ),
                );
                show('This could not be undone.', null);
              }
            },
          ),
  );
}
