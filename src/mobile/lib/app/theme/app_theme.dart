import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';

/// Clinical Vitality Design System ThemeExtension
/// Holds specialized clinical status colors, gradient tracks, and telemetry tokens.
@immutable
class ClinicalVitalityColors extends ThemeExtension<ClinicalVitalityColors> {
  const ClinicalVitalityColors({
    required this.brandPrimary,
    required this.brandSecondary,
    required this.brandAccent,
    required this.brandCyan,
    required this.brandEmerald,
    required this.brandSlate,
    required this.brandGradient,
    required this.statusClearedBg,
    required this.statusClearedText,
    required this.statusClearedBorder,
    required this.statusReviewBg,
    required this.statusReviewText,
    required this.statusReviewBorder,
    required this.statusUrgentBg,
    required this.statusUrgentText,
    required this.statusUrgentBorder,
    required this.cardBorder,
    required this.accentCleared,
    required this.accentMonitoring,
    required this.accentAttention,
    required this.vitalsTrackBg,
  });

  final Color brandPrimary;
  final Color brandSecondary;
  final Color brandAccent;
  final Color brandCyan;
  final Color brandEmerald;
  final Color brandSlate;
  final LinearGradient brandGradient;

  // Status Chips & Badges
  final Color statusClearedBg;
  final Color statusClearedText;
  final Color statusClearedBorder;

  final Color statusReviewBg;
  final Color statusReviewText;
  final Color statusReviewBorder;

  final Color statusUrgentBg;
  final Color statusUrgentText;
  final Color statusUrgentBorder;

  // Structural Boundaries & Telemetry Bars
  final Color cardBorder;
  final Color accentCleared;
  final Color accentMonitoring;
  final Color accentAttention;
  final Color vitalsTrackBg;

  @override
  ClinicalVitalityColors copyWith({
    Color? brandPrimary,
    Color? brandSecondary,
    Color? brandAccent,
    Color? brandCyan,
    Color? brandEmerald,
    Color? brandSlate,
    LinearGradient? brandGradient,
    Color? statusClearedBg,
    Color? statusClearedText,
    Color? statusClearedBorder,
    Color? statusReviewBg,
    Color? statusReviewText,
    Color? statusReviewBorder,
    Color? statusUrgentBg,
    Color? statusUrgentText,
    Color? statusUrgentBorder,
    Color? cardBorder,
    Color? accentCleared,
    Color? accentMonitoring,
    Color? accentAttention,
    Color? vitalsTrackBg,
  }) {
    return ClinicalVitalityColors(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandAccent: brandAccent ?? this.brandAccent,
      brandCyan: brandCyan ?? this.brandCyan,
      brandEmerald: brandEmerald ?? this.brandEmerald,
      brandSlate: brandSlate ?? this.brandSlate,
      brandGradient: brandGradient ?? this.brandGradient,
      statusClearedBg: statusClearedBg ?? this.statusClearedBg,
      statusClearedText: statusClearedText ?? this.statusClearedText,
      statusClearedBorder: statusClearedBorder ?? this.statusClearedBorder,
      statusReviewBg: statusReviewBg ?? this.statusReviewBg,
      statusReviewText: statusReviewText ?? this.statusReviewText,
      statusReviewBorder: statusReviewBorder ?? this.statusReviewBorder,
      statusUrgentBg: statusUrgentBg ?? this.statusUrgentBg,
      statusUrgentText: statusUrgentText ?? this.statusUrgentText,
      statusUrgentBorder: statusUrgentBorder ?? this.statusUrgentBorder,
      cardBorder: cardBorder ?? this.cardBorder,
      accentCleared: accentCleared ?? this.accentCleared,
      accentMonitoring: accentMonitoring ?? this.accentMonitoring,
      accentAttention: accentAttention ?? this.accentAttention,
      vitalsTrackBg: vitalsTrackBg ?? this.vitalsTrackBg,
    );
  }

  @override
  ClinicalVitalityColors lerp(
    ThemeExtension<ClinicalVitalityColors>? other,
    double t,
  ) {
    if (other is! ClinicalVitalityColors) {
      return this;
    }
    return ClinicalVitalityColors(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      brandAccent: Color.lerp(brandAccent, other.brandAccent, t)!,
      brandCyan: Color.lerp(brandCyan, other.brandCyan, t)!,
      brandEmerald: Color.lerp(brandEmerald, other.brandEmerald, t)!,
      brandSlate: Color.lerp(brandSlate, other.brandSlate, t)!,
      brandGradient: brandGradient,
      statusClearedBg: Color.lerp(statusClearedBg, other.statusClearedBg, t)!,
      statusClearedText: Color.lerp(
        statusClearedText,
        other.statusClearedText,
        t,
      )!,
      statusClearedBorder: Color.lerp(
        statusClearedBorder,
        other.statusClearedBorder,
        t,
      )!,
      statusReviewBg: Color.lerp(statusReviewBg, other.statusReviewBg, t)!,
      statusReviewText: Color.lerp(
        statusReviewText,
        other.statusReviewText,
        t,
      )!,
      statusReviewBorder: Color.lerp(
        statusReviewBorder,
        other.statusReviewBorder,
        t,
      )!,
      statusUrgentBg: Color.lerp(statusUrgentBg, other.statusUrgentBg, t)!,
      statusUrgentText: Color.lerp(
        statusUrgentText,
        other.statusUrgentText,
        t,
      )!,
      statusUrgentBorder: Color.lerp(
        statusUrgentBorder,
        other.statusUrgentBorder,
        t,
      )!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      accentCleared: Color.lerp(accentCleared, other.accentCleared, t)!,
      accentMonitoring: Color.lerp(
        accentMonitoring,
        other.accentMonitoring,
        t,
      )!,
      accentAttention: Color.lerp(accentAttention, other.accentAttention, t)!,
      vitalsTrackBg: Color.lerp(vitalsTrackBg, other.vitalsTrackBg, t)!,
    );
  }
}

class AppTheme {
  const AppTheme._();

  static const Color brandPrimary = DesignTokens.lightPrimary;
  static const Color brandCyan = DesignTokens.lightSecondary;
  static const Color brandEmerald = DesignTokens.lightSuccess;

  static ThemeData lightTheme({Locale? locale}) =>
      _build(Brightness.light, locale);
  static ThemeData darkTheme({Locale? locale}) =>
      _build(Brightness.dark, locale);

  static ThemeData _build(Brightness brightness, Locale? locale) {
    final c = brightness == Brightness.dark
        ? DesignTokens.dark
        : DesignTokens.light;
    final urdu = locale?.languageCode == 'ur';
    final family = urdu ? DesignTokens.urduFont : DesignTokens.latinFont;
    TextStyle type(String key) {
      final scale = DesignTokens.typeScale[key]!;
      return TextStyle(
        fontFamily: family,
        fontFamilyFallback: urdu ? const [DesignTokens.latinFont] : null,
        fontSize: scale.size,
        height: (urdu ? scale.urduLine : scale.line) / scale.size,
        fontWeight: FontWeight
            .values[(urdu ? scale.urduWeight : scale.weight) ~/ 100 - 1],
        color: c['text-primary'],
      );
    }

    final text = TextTheme(
      displayLarge: type('display'),
      displayMedium: type('h1'),
      displaySmall: type('h2'),
      headlineLarge: type('h1'),
      headlineMedium: type('h2'),
      headlineSmall: type('h3'),
      titleLarge: type('h3'),
      titleMedium: type('body'),
      titleSmall: type('body-small'),
      bodyLarge: type('body'),
      bodyMedium: type('body'),
      bodySmall: type('body-small'),
      labelLarge: type('label'),
      labelMedium: type('caption'),
      labelSmall: type('caption'),
    );
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c['primary']!,
      onPrimary: c['primary-foreground']!,
      secondary: c['secondary']!,
      onSecondary: c['secondary-foreground']!,
      secondaryContainer: c['accent'],
      onSecondaryContainer: c['accent-foreground'],
      tertiary: c['info'],
      onTertiary: c['surface'],
      error: c['destructive-fill']!,
      onError: c['destructive-foreground']!,
      errorContainer: c['danger-background'],
      onErrorContainer: c['danger'],
      surface: c['surface']!,
      onSurface: c['text-primary']!,
      onSurfaceVariant: c['text-secondary'],
      surfaceContainerLowest: c['surface'],
      surfaceContainerLow: c['surface-muted'],
      surfaceContainer: c['surface-muted'],
      surfaceContainerHigh: c['surface-muted'],
      surfaceContainerHighest: c['surface-muted'],
      outline: c['border'],
      outlineVariant: c['border'],
    );
    final radius = BorderRadius.circular(DesignTokens.radius['large']!);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: c['border']!),
    );
    final buttonShape = RoundedRectangleBorder(borderRadius: radius);
    const target = Size(DesignTokens.touchTarget, DesignTokens.touchTarget);
    return ThemeData(
      colorScheme: scheme,
      fontFamily: family,
      textTheme: text,
      scaffoldBackgroundColor: c['background'],
      disabledColor: c['text-disabled'],
      appBarTheme: AppBarTheme(
        backgroundColor: c['surface'],
        foregroundColor: c['text-primary'],
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c['surface'],
        hintStyle: TextStyle(color: c['text-disabled']),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(
            color: c['focus-ring']!,
            width: DesignTokens.focusWidth,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c['primary'],
          borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
        ),
        textStyle: TextStyle(
          color: c['primary-foreground'],
          fontSize: DesignTokens.captionSize,
          fontWeight: FontWeight.w500,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: buttonShape,
          minimumSize: target,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: buttonShape,
          minimumSize: target,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          minimumSize: target,
          side: BorderSide(color: c['border']!),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: target),
      ),
      extensions: [_clinicalColors(c)],
    );
  }

  static ClinicalVitalityColors _clinicalColors(Map<String, Color> c) =>
      ClinicalVitalityColors(
        brandPrimary: c['primary']!,
        brandSecondary: c['secondary']!,
        brandAccent: c['accent']!,
        brandCyan: c['secondary']!,
        brandEmerald: c['success']!,
        brandSlate: c['text-primary']!,
        brandGradient: LinearGradient(colors: [c['primary']!, c['secondary']!]),
        statusClearedBg: c['success-background']!,
        statusClearedText: c['success']!,
        statusClearedBorder: c['success']!,
        statusReviewBg: c['warning-background']!,
        statusReviewText: c['warning']!,
        statusReviewBorder: c['warning']!,
        statusUrgentBg: c['danger-background']!,
        statusUrgentText: c['danger']!,
        statusUrgentBorder: c['danger']!,
        cardBorder: c['border']!,
        accentCleared: c['success']!,
        accentMonitoring: c['info']!,
        accentAttention: c['warning']!,
        vitalsTrackBg: c['surface-muted']!,
      );
}

extension VitalityThemeContext on BuildContext {
  ClinicalVitalityColors get vitality =>
      Theme.of(this).extension<ClinicalVitalityColors>() ??
      AppTheme._clinicalColors(DesignTokens.light);
}
