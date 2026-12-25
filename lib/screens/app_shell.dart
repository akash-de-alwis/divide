import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../update/app_updater.dart';
import '../update/update_sheet.dart';
import '../widgets/nav_bar.dart';
import 'add_screen.dart';
import 'app_tab.dart';
import 'divides_screen.dart';
import 'home_screen.dart';
import 'report_screen.dart';
import 'settings_screen.dart';

/// Holds the five tabs and the floating navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.updater});

  final AppUpdater updater;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _tab = AppTab.home;

  /// Tabs are built on first visit, so their entrance animation is seen,
  /// and then kept so they remember their scroll position.
  final _visited = {AppTab.home};

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    widget.updater.cleanUp();
    // Android usually keeps the app in memory, so opening it again counts too.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        context.readStore.refreshToday();
        _dailyUpdateCheck();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _dailyUpdateCheck());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  bool _checkingForUpdate = false;

  Future<void> _dailyUpdateCheck() async {
    // Never interrupt an open sheet.
    if (_checkingForUpdate || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return;
    }
    _checkingForUpdate = true;
    final update = await widget.updater.checkOncePerDay();
    _checkingForUpdate = false;
    if (update == null || !mounted) return;
    if (!showUpdateSheet(context, widget.updater, update)) {
      await widget.updater.forgetLastCheck();
    }
  }

  void _open(AppTab tab) {
    // A message from before would cover the save button.
    if (tab == AppTab.add) ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      _tab = tab;
      _visited.add(tab);
    });
  }

  void _goHome() => _open(AppTab.home);

  Widget _screen(AppTab tab) => switch (tab) {
    AppTab.home => HomeScreen(onOpenTab: _open),
    AppTab.report => ReportScreen(onBack: _goHome),
    AppTab.add => AddScreen(onBack: _goHome),
    AppTab.divides => DividesScreen(onBack: _goHome),
    AppTab.settings => SettingsScreen(onBack: _goHome, updater: widget.updater),
  };

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
        // The keyboard only opens inside sheets, which handle it themselves.
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            for (final tab in AppTab.values)
              if (_visited.contains(tab))
                Positioned.fill(
                  key: ValueKey(tab),
                  child: _TabTransition(
                    active: tab == _tab,
                    child: _screen(tab),
                  ),
                ),
            // Keeps the clock and battery readable over scrolled content.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: MediaQuery.paddingOf(context).top,
              child: const ColoredBox(color: AppColors.background),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: MediaQuery.paddingOf(context).bottom + navBarMargin,
              child: FloatingNavBar(
                items: [
                  for (final tab in AppTab.values)
                    (icon: tab.icon, label: tab.label),
                ],
                index: _tab.index,
                onSelect: (i) => _open(AppTab.values[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fades and lifts a tab into place, and switches it off while hidden.
class _TabTransition extends StatefulWidget {
  const _TabTransition({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_TabTransition> createState() => _TabTransitionState();
}

class _TabTransitionState extends State<_TabTransition>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.standard,
    reverseDuration: AppMotion.quick,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  late final _offset = Tween(
    begin: const Offset(0, 0.03),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.forward();
  }

  @override
  void didUpdateWidget(_TabTransition old) {
    super.didUpdateWidget(old);
    if (widget.active == old.active) return;
    widget.active ? _controller.forward() : _controller.reverse();
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.active,
      child: ExcludeSemantics(
        excluding: !widget.active,
        child: TickerMode(
          enabled: widget.active,
          child: FadeTransition(
            opacity: _curve,
            child: SlideTransition(
              position: _offset,
              child: RepaintBoundary(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
