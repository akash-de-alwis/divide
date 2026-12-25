import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF141414);
  static const card = Color(0xFF262626);
  static const cardRaised = Color(0xFF3A3A3A);
  static const accent = Color(0xFFF76E37);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF141414);

  /// Light grey fill for keys, tiles and icon circles on white.
  static const tile = Color(0xFFF4F4F5);
  static const iconCircle = Color(0xFFE4E4E6);
  static const line = Color(0xFFEBEBED);

  /// Text and icons of a warning, and the panel behind them.
  static const warning = Color(0xFFC62828);
  static const warningPanel = Color(0xFFFDE8E6);
  static const warningOnDark = Color(0xFFFF8A80);

  static const mutedOnDark = Color(0xFF9A9A9E);
  static const mutedOnLight = Color(0xFF6E6E73);
}

abstract final class AppRadius {
  static const card = 28.0;
  static const tile = 22.0;
}

abstract final class AppMotion {
  static const quick = Duration(milliseconds: 140);
  static const standard = Duration(milliseconds: 380);
  static const slow = Duration(milliseconds: 800);
  static const curve = Curves.easeOutCubic;
}

/// Space the floating navigation bar covers at the bottom of every tab.
const navBarHeight = 68.0;
const navBarMargin = 14.0;

double navBarClearance(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom + navBarHeight + navBarMargin * 2;

/// Text style in the bundled font. The weight is also passed as a font
/// variation because the font is a single variable file.
TextStyle appText(
  double size, {
  FontWeight weight = FontWeight.w500,
  Color? color,
  double? height,
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: 'PlusJakartaSans',
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation('wght', weight.value.toDouble())],
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

ThemeData buildAppTheme() => ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'PlusJakartaSans',
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: AppColors.white,
    surface: AppColors.background,
    onSurface: AppColors.white,
  ),
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
);

const appOverlayStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarContrastEnforced: false,
);
