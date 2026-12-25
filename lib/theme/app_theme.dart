import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'page_motion.dart';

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

/// Every animation is short, between 150 and 350 ms. When the phone asks for
/// less motion, Flutter plays them 20 times faster by itself; only what does
/// not follow a duration has to look at [reduced].
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 150);
  static const standard = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 350);

  /// For fades, sizes and numbers.
  static const curve = Curves.easeOutCubic;

  /// Moves like a spring that comes to rest without passing its end.
  static const spring = SpringCurve(damping: 1, speed: 10);

  /// Passes its end a little and comes back.
  static const bounce = SpringCurve(damping: 0.7, speed: 11);

  /// Whether the phone is set to remove animations.
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}

/// The path of a weight on a spring, pulled from 0 to 1.
class SpringCurve extends Curve {
  const SpringCurve({required this.damping, required this.speed})
    : assert(damping > 0 && damping <= 1);

  /// 1 stops exactly at the end, less than 1 swings past it.
  final double damping;
  final double speed;

  @override
  double transformInternal(double t) {
    final fade = math.exp(-damping * speed * t);
    if (damping == 1) return 1 - fade * (1 + speed * t);
    final root = math.sqrt(1 - damping * damping);
    final angle = speed * root * t;
    return 1 - fade * (math.cos(angle) + damping / root * math.sin(angle));
  }
}

/// Space the floating navigation bar covers at the bottom of every tab.
const navBarHeight = 68.0;
const navBarMargin = 14.0;

double navBarClearance(BuildContext context) =>
    bottomInset(context) + navBarHeight + navBarMargin * 2;

/// Space of the phone's own buttons. Unlike the padding, it stays the same
/// while the keyboard opens, so the screens behind a sheet are left alone.
double bottomInset(BuildContext context) =>
    MediaQuery.viewPaddingOf(context).bottom;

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
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {TargetPlatform.android: PageMotion()},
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
