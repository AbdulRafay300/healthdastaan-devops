import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';

enum ClinicalTelemetryState {
  cleared,
  monitoring,
  attention,
}

enum ClinicalChipType {
  normal,
  review,
  urgent,
}

/// A clinical card with rounded-lg (16px) corners and an optional 4px left-hand accent bar.
class ClinicalCard extends StatelessWidget {
  const ClinicalCard({
    required this.child,
    super.key,
    this.telemetryState,
    this.padding = const EdgeInsets.all(DesignTokens.space16),
    this.onTap,
  });

  final Widget child;
  final ClinicalTelemetryState? telemetryState;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shadow = isDark
        ? DesignTokens.darkShadows['raised']
        : DesignTokens.lightShadows['raised'];

    Color? accentColor;
    if (telemetryState != null) {
      switch (telemetryState!) {
        case ClinicalTelemetryState.cleared:
          accentColor = vitality.accentCleared;
        case ClinicalTelemetryState.monitoring:
          accentColor = vitality.accentMonitoring;
        case ClinicalTelemetryState.attention:
          accentColor = vitality.accentAttention;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(DesignTokens.radiusXLarge),
        border: Border.all(color: vitality.cardBorder),
        boxShadow: shadow != null ? [shadow] : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: padding,
                child: child,
              ),
              if (accentColor != null)
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    color: accentColor,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill-shaped status badge matching the Clinical Vitality specification.
class ClinicalStatusChip extends StatelessWidget {
  const ClinicalStatusChip({
    required this.label,
    required this.type,
    super.key,
    this.icon,
  });

  final String label;
  final ClinicalChipType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;

    late Color bg;
    late Color text;
    late Color border;

    switch (type) {
      case ClinicalChipType.normal:
        bg = vitality.statusClearedBg;
        text = vitality.statusClearedText;
        border = vitality.statusClearedBorder;
      case ClinicalChipType.review:
        bg = vitality.statusReviewBg;
        text = vitality.statusReviewText;
        border = vitality.statusReviewBorder;
      case ClinicalChipType.urgent:
        bg = vitality.statusUrgentBg;
        text = vitality.statusUrgentText;
        border = vitality.statusUrgentBorder;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.space8,
        vertical: DesignTokens.space4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(
          DesignTokens.radiusPill,
        ), // full pill
        border: border != Colors.transparent ? Border.all(color: border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: text),
            const SizedBox(width: DesignTokens.space4),
          ],
          Flexible(
            child: Text(
              label,
              style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                color: text,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vital telemetry meter with brand gradient and track styling.
/// Responsive and overflow-proof across all device widths.
class ClinicalVitalsTracker extends StatelessWidget {
  const ClinicalVitalsTracker({
    required this.label,
    required this.value,
    required this.unit,
    required this.progress,
    super.key,
    this.icon = Icons.monitor_heart_outlined,
    this.statusText = 'Normal',
    this.chipType = ClinicalChipType.normal,
  });

  final String label;
  final String value;
  final String unit;
  final double progress; // 0.0 to 1.0
  final IconData icon;
  final String statusText;
  final ClinicalChipType chipType;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;

    return ClinicalCard(
      telemetryState: chipType == ClinicalChipType.urgent
          ? ClinicalTelemetryState.attention
          : chipType == ClinicalChipType.review
          ? ClinicalTelemetryState.monitoring
          : ClinicalTelemetryState.cleared,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(DesignTokens.space8),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(
                    DesignTokens.radiusMedium,
                  ),
                ),
                child: Icon(icon, size: 18, color: vitality.brandCyan),
              ),
              const SizedBox(width: DesignTokens.space8),
              Flexible(
                child: ClinicalStatusChip(
                  label: statusText,
                  type: chipType,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: DesignTokens.space4),
              Text(
                unit,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.outline,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Gradient progress bar
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: vitality.vitalsTrackBg,
              borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
            ),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: vitality.brandGradient,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
