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

  /// Made once, so changing the tab does not build every screen again.
  late final _screens = {for (final tab in AppTab.values) tab: _screen(tab)};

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
                    side: tab.index.compareTo(_tab.index),
                    child: _screens[tab]!,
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
              bottom: bottomInset(context) + navBarMargin,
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

/// Fades a tab in and slides it from its side of the navigation bar. While it is
/// hidden it is switched off.
class _TabTransition extends StatefulWidget {
  const _TabTransition({required this.side, required this.child});

  /// Zero for the open tab, below for those on its left, above on its right.
  final int side;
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
  late final _fade = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  late final _spring = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.spring,
    reverseCurve: AppMotion.curve,
  );

  /// Where the tab comes from or goes to.
  late var _offset = _from(widget.side);

  Animation<Offset> _from(int side) =>
      _spring.drive(Tween(begin: Offset(0.08 * side, 0), end: Offset.zero));

  bool get _active => widget.side == 0;

  @override
  void initState() {
    super.initState();
    if (_active) _controller.forward();
  }

  @override
  void didUpdateWidget(_TabTransition old) {
    super.didUpdateWidget(old);
    if (widget.side == old.side) return;
    // Opening it keeps the side it was on.
    if (!_active) _offset = _from(widget.side);
    if (_active != (old.side == 0)) {
      _active ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    _spring.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !_active,
      child: ExcludeSemantics(
        excluding: !_active,
        child: TickerMode(
          enabled: _active,
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _offset,
              child: RepaintBoundary(
                child: StoreScope(
                  store: context.readStore,
                  active: _active,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
