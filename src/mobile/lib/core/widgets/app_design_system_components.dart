import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';

/// Standard Design System Card wrapping [ClinicalCard] with brand styling and screen reader semantics.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.footer,
    this.padding = const EdgeInsets.all(DesignTokens.space16),
    this.telemetryState,
    this.onTap,
    super.key,
  });

  final Widget child;
  final Widget? footer;
  final EdgeInsetsGeometry padding;
  final ClinicalTelemetryState? telemetryState;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      child: ClinicalCard(
        padding: padding,
        telemetryState: telemetryState,
        onTap: onTap,
        child: footer == null
            ? child
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [child, footer!],
              ),
      ),
    );
  }
}

/// Standard Design System Section Header with Title, Subtitle, and Optional Action Button.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: DesignTokens.space8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (actionLabel != null && onActionPressed != null)
              Semantics(
                button: true,
                label: actionLabel,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size.square(DesignTokens.touchTarget),
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.space12,
                    ),
                  ),
                  onPressed: onActionPressed,
                  child: Text(actionLabel!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum AppButtonVariant { primary, secondary, outline, ghost, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.onPressed,
    required this.label,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.height = DesignTokens.touchTarget,
    super.key,
  });

  final VoidCallback? onPressed;
  final String label;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.brightness == Brightness.dark
        ? DesignTokens.dark
        : DesignTokens.light;
    final action = isLoading ? null : onPressed;
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading)
          SizedBox.square(
            dimension: DesignTokens.spacing['4'],
            child: const CircularProgressIndicator(),
          )
        else if (icon case final leading?)
          Icon(leading),
        if (isLoading || icon != null)
          SizedBox(width: DesignTokens.spacing['2']),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(onPressed: action, child: child),
      AppButtonVariant.secondary => FilledButton(
        onPressed: action,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.secondary,
          foregroundColor: scheme.onSecondary,
        ),
        child: child,
      ),
      AppButtonVariant.outline => OutlinedButton(
        onPressed: action,
        child: child,
      ),
      AppButtonVariant.ghost => TextButton(onPressed: action, child: child),
      AppButtonVariant.destructive => FilledButton(
        onPressed: action,
        style: FilledButton.styleFrom(
          backgroundColor: colors['destructive-fill'],
          foregroundColor: colors['destructive-foreground'],
        ),
        child: child,
      ),
    };
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height, minWidth: double.infinity),
      child: button,
    );
  }
}

/// Compatibility wrapper for existing primary actions.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    required this.onPressed,
    required this.label,
    this.icon,
    this.isLoading = false,
    this.height = DesignTokens.touchTarget,
    super.key,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) => AppButton(
    onPressed: onPressed,
    label: label,
    icon: icon,
    isLoading: isLoading,
    height: height,
  );
}

/// Compatibility wrapper for existing outlined actions.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    required this.onPressed,
    required this.label,
    this.icon,
    this.height = DesignTokens.touchTarget,
    super.key,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) => AppButton(
    onPressed: onPressed,
    label: label,
    icon: icon,
    height: height,
    variant: AppButtonVariant.outline,
  );
}

/// Reusable Telemetry Status Badge with accessibility semantics.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    required this.label,
    this.type = ClinicalChipType.normal,
    super.key,
  });

  final String label;
  final ClinicalChipType type;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label status badge',
      child: ClinicalStatusChip(
        label: label,
        type: type,
      ),
    );
  }
}

/// Human-centered Empty State Placeholder.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    required this.description,
    this.icon = Icons.inbox_rounded,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 56,
            color: colorScheme.outline.withValues(alpha: 0.5),
          ),
          const SizedBox(height: DesignTokens.space16),
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onActionPressed != null) ...[
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onActionPressed,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(160, 48),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Human-centered Error State Banner with Retry Action.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    required this.errorMessage,
    this.onRetry,
    super.key,
  });

  final String errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: AppCard(
        telemetryState: ClinicalTelemetryState.attention,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: colorScheme.error,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.systemNotice,
                    style: textTheme.titleSmall?.copyWith(
                      color: colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space8),
            Text(
              errorMessage,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: DesignTokens.space12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(context.l10n.retry),
                  onPressed: onRetry,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Standard Modal Bottom Sheet Container with rounded top corners.
class AppBottomSheet {
  const AppBottomSheet._();

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DesignTokens.radiusXLarge),
        ),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: child,
      ),
    );
  }
}
