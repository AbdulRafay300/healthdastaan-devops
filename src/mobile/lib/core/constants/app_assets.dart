import 'package:flutter/widgets.dart';

/// Central asset constants for HealthDastaan logos and imagery.
abstract class AppAssets {
  const AppAssets._();

  static const String logo = 'assets/images/logo.png';
  static const String logoBlack = 'assets/images/logo-black.png';
  static const String logoWhite = 'assets/images/logo-white.png';
  static const String emblem = 'assets/images/emblem.png';
  static const String emblemWhite = 'assets/images/emblem-white.png';
  static const String favicon = 'assets/images/favicon.ico';

  /// Helper returning the appropriate branding logo based on dark mode state.
  /// Always uses [logo] (assets/images/logo.png) in light mode.
  static String logoForTheme({required bool isDark}) {
    return isDark ? logoWhite : logo;
  }

  /// Helper returning the compact emblem asset based on dark mode state.
  static String emblemForTheme({required bool isDark}) {
    return isDark ? emblemWhite : emblem;
  }

  /// Helper returning themed logo image widget with fallback to standard logo.
  static Widget logoWidget({
    required bool isDark,
    double? height = 32,
    double? width,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      logoForTheme(isDark: isDark),
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(
          logo,
          height: height,
          width: width,
          fit: fit,
        );
      },
    );
  }

  /// Helper returning themed emblem image widget for compact drawer/header slots.
  static Widget emblemWidget({
    required bool isDark,
    double? size = 28,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      emblemForTheme(isDark: isDark),
      height: size,
      width: size,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(emblem, height: size, width: size, fit: fit);
      },
    );
  }
}
