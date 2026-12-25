import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';
import 'update/app_updater.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerFontLicence();
  runApp(DivideApp(updater: AppUpdater()));
}

class DivideApp extends StatelessWidget {
  const DivideApp({super.key, required this.updater});

  final AppUpdater updater;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DIVIDE',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // Respect larger system text, up to the size the layouts can hold.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: appOverlayStyle,
          child: child!,
        ),
      ),
      home: AppShell(updater: updater),
    );
  }
}
