import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerFontLicence();
  runApp(const DivideApp());
}

class DivideApp extends StatelessWidget {
  const DivideApp({super.key});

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
      home: const AppShell(),
    );
  }
}
