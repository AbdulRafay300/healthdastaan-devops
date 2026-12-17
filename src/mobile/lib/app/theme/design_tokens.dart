import 'package:flutter/material.dart';

/// Token values from the backend design-tokens.json.
abstract final class DesignTokens {
  static const lightPrimary = Color(0xFF002654);
  static const lightSecondary = Color(0xFF006B5F);
  static const lightSuccess = Color(0xFF00613F);

  static const light = <String, Color>{
    'primary': lightPrimary,
    'primary-foreground': Color(0xFFFFFFFF),
    'secondary': lightSecondary,
    'secondary-foreground': Color(0xFFFFFFFF),
    'accent': Color(0xFF9CEFDF),
    'accent-foreground': Color(0xFF003831),
    'background': Color(0xFFF7F9FF),
    'surface': Color(0xFFFFFFFF),
    'surface-muted': Color(0xFFEDF4FF),
    'border': Color(0xFF737781),
    'text-primary': Color(0xFF121D27),
    'text-secondary': Color(0xFF434750),
    'text-disabled': Color(0xFF565D68),
    'focus-ring': Color(0xFF006B5F),
    'success': lightSuccess,
    'success-background': Color(0xFFDBF5E9),
    'warning': Color(0xFF744100),
    'warning-background': Color(0xFFFEF3C7),
    'danger': Color(0xFF93000A),
    'danger-background': Color(0xFFFFDAD6),
    'info': Color(0xFF0B3C78),
    'info-background': Color(0xFFD7E3FF),
    'destructive-fill': Color(0xFF93000A),
    'destructive-foreground': Color(0xFFFFFFFF),
  };
  static const dark = <String, Color>{
    'primary': Color(0xFF8DA8DE),
    'primary-foreground': Color(0xFF002654),
    'secondary': Color(0xFF9CEFDF),
    'secondary-foreground': Color(0xFF003831),
    'accent': Color(0xFF005047),
    'accent-foreground': Color(0xFF9CEFDF),
    'background': Color(0xFF0B131E),
    'surface': Color(0xFF111C2A),
    'surface-muted': Color(0xFF162436),
    'border': Color(0xFF8D929D),
    'text-primary': Color(0xFFF1F5F9),
    'text-secondary': Color(0xFFCBD5E1),
    'text-disabled': Color(0xFFA0AAB8),
    'focus-ring': Color(0xFF9CEFDF),
    'success': Color(0xFF9CEAC8),
    'success-background': Color(0xFF12382A),
    'warning': Color(0xFFFFE09A),
    'warning-background': Color(0xFF48310D),
    'danger': Color(0xFFFFDAD6),
    'danger-background': Color(0xFF541C24),
    'info': Color(0xFFABC7FE),
    'info-background': Color(0xFF1F3D6B),
    'destructive-fill': Color(0xFFFFDAD6),
    'destructive-foreground': Color(0xFF541C24),
  };
  static const latinFont = 'Plus Jakarta Sans';
  static const urduFont = 'Noto Nastaliq Urdu';
  static const typeScale =
      <
        String,
        ({
          double size,
          double line,
          int weight,
          double urduLine,
          int urduWeight,
        })
      >{
        'display': (
          size: 48,
          line: 56,
          weight: 800,
          urduLine: 80,
          urduWeight: 400,
        ),
        'h1': (size: 32, line: 40, weight: 700, urduLine: 60, urduWeight: 400),
        'h2': (size: 24, line: 32, weight: 700, urduLine: 48, urduWeight: 400),
        'h3': (size: 20, line: 28, weight: 600, urduLine: 40, urduWeight: 400),
        'body': (
          size: 16,
          line: 24,
          weight: 400,
          urduLine: 36,
          urduWeight: 400,
        ),
        'body-small': (
          size: 14,
          line: 20,
          weight: 400,
          urduLine: 32,
          urduWeight: 400,
        ),
        'caption': (
          size: 12,
          line: 16,
          weight: 400,
          urduLine: 28,
          urduWeight: 400,
        ),
        'label': (
          size: 14,
          line: 20,
          weight: 600,
          urduLine: 32,
          urduWeight: 400,
        ),
      };
  static const spacing = <String, double>{
    '0': 0,
    '1': 4,
    '2': 8,
    '3': 12,
    '4': 16,
    '5': 20,
    '6': 24,
    '7': 28,
    '8': 32,
    '9': 40,
    '10': 48,
    '11': 56,
    '12': 64,
  };
  static const radius = <String, double>{
    'none': 0,
    'small': 4,
    'medium': 8,
    'large': 12,
    'xlarge': 16,
    'pill': 9999,
  };
  static const lightShadows = <String, BoxShadow>{
    'none': BoxShadow(color: Color(0x00000000)),
    'raised': BoxShadow(
      color: Color(0x140B3C78),
      offset: Offset(0, 1),
      blurRadius: 4,
    ),
    'floating': BoxShadow(
      color: Color(0x240B3C78),
      offset: Offset(0, 4),
      blurRadius: 16,
    ),
    'overlay': BoxShadow(
      color: Color(0x330B3C78),
      offset: Offset(0, 12),
      blurRadius: 32,
    ),
  };
  static const darkShadows = <String, BoxShadow>{
    'none': BoxShadow(color: Color(0x00000000)),
    'raised': BoxShadow(
      color: Color(0x40000000),
      offset: Offset(0, 1),
      blurRadius: 4,
    ),
    'floating': BoxShadow(
      color: Color(0x66000000),
      offset: Offset(0, 4),
      blurRadius: 16,
    ),
    'overlay': BoxShadow(
      color: Color(0x99000000),
      offset: Offset(0, 12),
      blurRadius: 32,
    ),
  };
  static const space0 = 0.0;
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const space28 = 28.0;
  static const space32 = 32.0;
  static const space40 = 40.0;
  static const space48 = 48.0;
  static const space56 = 56.0;
  static const space64 = 64.0;
  static const radiusNone = 0.0;
  static const radiusSmall = 4.0;
  static const radiusMedium = 8.0;
  static const radiusLarge = 12.0;
  static const radiusXLarge = 16.0;
  static const radiusPill = 9999.0;

  static const bodySize = 16.0;
  static const captionSize = 12.0;

  static Map<String, Color> paletteOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  static const focusWidth = 2.0;
  static const focusOffset = 2.0;
  static const touchTarget = 48.0;

  static const motionFastMs = 120;
  static const motionStandardMs = 200;
  static const motionEmphasisMs = 300;
  static const motionReducedMs = 0;
  static const motionCurve = Cubic(0.2, 0, 0, 1);
}
