import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/app_store.dart';
import 'lock/lock_gate.dart';
import 'screens/app_shell.dart';
import 'screens/problem_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';
import 'update/app_updater.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerFontLicence();
  final store = AppStore();
  await store.load();
  runApp(DivideApp(store: store, updater: AppUpdater()));
}

class DivideApp extends StatelessWidget {
  const DivideApp({super.key, required this.store, required this.updater});

  /// Loaded before the app is shown.
  final AppStore store;
  final AppUpdater updater;

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: LockGate(child: _app()),
    );
  }

  Widget _app() {
    return MaterialApp(
      title: 'DIVIDE',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // Respect larger system text, up to the size the layouts can hold.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: appOverlayStyle,
          child: LockCover(child: child!),
        ),
      ),
      home: _Start(updater: updater),
    );
  }
}

/// Opens the welcome screens until they are finished, then the app itself.
class _Start extends StatelessWidget {
  const _Start({required this.updater});

  final AppUpdater updater;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return AnimatedSwitcher(
      duration: AppMotion.standard,
      child: store.failed
          ? ProblemScreen(updater: updater)
          : store.name == null
          ? const WelcomeScreen()
          : AppShell(updater: updater),
    );
  }
}
