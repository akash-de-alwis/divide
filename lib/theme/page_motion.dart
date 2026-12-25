import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// How a screen opens: it slides in from the right like on a spring, while the
/// one below moves aside. Android's back swipe moves it with the finger.
class PageMotion extends PageTransitionsBuilder {
  const PageMotion();

  @override
  Duration get transitionDuration => AppMotion.slow;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 250);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _PageMotion(
    route: route,
    animation: animation,
    secondaryAnimation: secondaryAnimation,
    child: child,
  );
}

class _PageMotion extends StatefulWidget {
  const _PageMotion({
    required this.route,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final PageRoute<dynamic> route;
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  State<_PageMotion> createState() => _PageMotionState();
}

class _PageMotionState extends State<_PageMotion> with WidgetsBindingObserver {
  late final _enter = CurvedAnimation(
    parent: widget.animation,
    curve: AppMotion.spring,
    reverseCurve: AppMotion.spring.flipped,
  );
  late final _aside = CurvedAnimation(
    parent: widget.secondaryAnimation,
    curve: AppMotion.spring,
    reverseCurve: AppMotion.spring.flipped,
  );

  /// Follows [_enter], or the finger once the back swipe has begun.
  late final _place = ProxyAnimation(_enter);
  late final _offset = _place.drive(
    Tween(begin: const Offset(1, 0), end: Offset.zero),
  );
  late final _asideOffset = _aside.drive(
    Tween(begin: Offset.zero, end: const Offset(-0.22, 0)),
  );

  /// How far a full back swipe moves the screen.
  static const _reach = 0.6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.animation.addStatusListener(_settled);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.animation.removeStatusListener(_settled);
    _place.parent = null;
    _enter.dispose();
    _aside.dispose();
    super.dispose();
  }

  void _settled(AnimationStatus status) {
    if (status.isCompleted && !widget.route.popGestureInProgress) {
      _place.parent = _enter;
    }
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    final route = widget.route;
    if (backEvent.isButtonEvent ||
        !route.isCurrent ||
        !route.popGestureEnabled) {
      return false;
    }
    _place.parent = widget.animation;
    route.handleStartBackGesture(progress: 1 - backEvent.progress * _reach);
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      widget.route.handleUpdateBackGestureProgress(
        progress: 1 - backEvent.progress * _reach,
      );

  @override
  void handleCancelBackGesture() => widget.route.handleCancelBackGesture();

  /// Closes from where the finger left the screen. The route's own answer to
  /// this would first jump back to the start.
  @override
  void handleCommitBackGesture() {
    final navigator = widget.route.navigator;
    if (navigator == null) return;
    if (widget.route.isCurrent) navigator.pop();
    navigator.didStopUserGesture();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: _asideOffset,
    child: SlideTransition(position: _offset, child: widget.child),
  );
}
