import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/list_row.dart';
import 'phone_lock.dart';

/// Locks the app when it starts and after a while in the background, if the
/// owner has switched the lock on. It belongs above the [MaterialApp], so it
/// hears the phone's back button first; [LockCover] is what is seen.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});

  /// Shorter visits to another app do not lock it, such as choosing where a
  /// backup goes.
  static const allowedAway = Duration(minutes: 1);

  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  bool _locked = false;

  /// False until the saved data was read, because the switch is part of it.
  bool _started = false;
  bool? _hidden;
  bool _asking = false;

  /// Whether to ask by itself as soon as the app is in front.
  bool _askSoon = false;

  /// When the app went to the background.
  DateTime? _left;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.savedStore;
    if (store.failed) return;
    if (!_started) {
      _started = true;
      if (store.lockOn) {
        _locked = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
      }
    }
    if (_hidden != store.lockOn) {
      _hidden = store.lockOn;
      unawaited(hideInRecents(store.lockOn));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _left ??= context.readStore.now;
      case AppLifecycleState.inactive || AppLifecycleState.resumed:
        final left = _left;
        _left = null;
        if (left != null && !_asking && context.readStore.lockOn) {
          final away = context.readStore.now.difference(left);
          // Below zero when the clock was set back.
          if (away.isNegative || away >= LockGate.allowedAway) {
            setState(() => _locked = true);
            _askSoon = true;
          }
        }
        if (state == AppLifecycleState.resumed && _askSoon) {
          _askSoon = false;
          _unlock();
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Leaves the app instead of closing something behind the lock.
  @override
  Future<bool> didPopRoute() async {
    if (!_locked) return false;
    unawaited(SystemNavigator.pop());
    return true;
  }

  Future<void> _unlock() async {
    if (_asking || !_locked) return;
    _asking = true;
    // Without a screen lock on the phone there is nothing to ask for, and the
    // owner would be shut out of the app.
    final right = !await phoneHasLock() || await askPhoneLock('Unlock DIVIDE');
    _asking = false;
    if (right && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) =>
      _LockState(locked: _locked, unlock: _unlock, child: widget.child);
}

class _LockState extends InheritedWidget {
  const _LockState({
    required this.locked,
    required this.unlock,
    required super.child,
  });

  final bool locked;
  final VoidCallback unlock;

  @override
  bool updateShouldNotify(_LockState old) => old.locked != locked;
}

/// Covers [child], with everything open on it, while the app is locked.
class LockCover extends StatelessWidget {
  const LockCover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lock = context.dependOnInheritedWidgetOfExactType<_LockState>()!;
    return Stack(
      children: [
        ExcludeSemantics(
          excluding: lock.locked,
          // Also closes the keyboard.
          child: ExcludeFocus(excluding: lock.locked, child: child),
        ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !lock.locked,
            child: AnimatedSwitcher(
              // It covers at once and only fades away.
              duration: Duration.zero,
              reverseDuration: AppMotion.standard,
              child: lock.locked
                  ? _LockScreen(onUnlock: lock.unlock)
                  : const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.background,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Spacer(),
            const IconCircle(
              icon: Icons.lock_rounded,
              size: 72,
              background: AppColors.accent,
              foreground: AppColors.white,
            ),
            const SizedBox(height: 20),
            Text(
              'DIVIDE is locked',
              textAlign: TextAlign.center,
              style: appText(
                24,
                weight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
            const Spacer(),
            PrimaryButton(label: 'Unlock', onTap: onUnlock),
          ],
        ),
      ),
    ),
  );
}
