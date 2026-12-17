import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/config/app_environment.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/status/application/health_controller.dart';
import 'package:healthdastaan/features/status/domain/health_status.dart';

/// Screen displaying backend REST API, database, and AI service connectivity.
/// Fully localized, RTL-aware, and aligned with the Clinical Vitality design system.
class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(healthControllerProvider);
    final config = ref.watch(appConfigProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.systemStatusTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? l10n.switchToLightMode : l10n.switchToDarkMode,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: colorScheme.primary,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(healthControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.space20,
            vertical: DesignTokens.space16,
          ),
          children: [
            // Environment info ClinicalCard
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.monitoring,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.environmentLabel,
                        style: textTheme.titleSmall?.copyWith(
                          color: colorScheme.outline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ClinicalStatusChip(
                        label: switch (config.environment) {
                          AppEnvironment.dev => l10n.serviceDevelopment,
                          AppEnvironment.staging => l10n.serviceStaging,
                          AppEnvironment.prod => l10n.serviceProduction,
                        },
                        type: ClinicalChipType.review,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.apiBaseUrlLabel,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space4),
                  SelectableText(
                    config.apiBaseUrl,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignTokens.space24),

            // Services Status Title
            AppSectionHeader(title: l10n.systemStatusSubtitle),
            const SizedBox(height: DesignTokens.space12),

            // Health async state handler
            healthAsync.when(
              loading: () => const ClinicalListShimmer(itemCount: 3),
              error: (err, stack) =>
                  _buildErrorCard(context, ref, localizedError(context, err)),
              data: (health) => _buildStatusList(context, health),
            ),

            const SizedBox(height: DesignTokens.space24),

            // Manual refresh button
            ElevatedButton.icon(
              onPressed: healthAsync.isLoading
                  ? null
                  : () async {
                      await ref
                          .read(healthControllerProvider.notifier)
                          .refresh();
                      if (!context.mounted ||
                          !ref.read(healthControllerProvider).hasValue) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.statusRefreshed)),
                      );
                    },
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(l10n.refreshStatus),
            ),
            const SizedBox(height: DesignTokens.space24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusList(BuildContext context, HealthStatus health) {
    final l10n = context.l10n;

    return Column(
      children: [
        _ServiceStatusCard(
          title: l10n.backendService,
          icon: Icons.dns_rounded,
          isHealthy: health.isBackendOk,
          statusLabel: health.isBackendOk
              ? l10n.statusOperational
              : l10n.statusDown,
        ),
        const SizedBox(height: DesignTokens.space12),
        _ServiceStatusCard(
          title: l10n.databaseService,
          icon: Icons.storage_rounded,
          isHealthy: health.isDatabaseOk,
          statusLabel: health.isDatabaseOk
              ? l10n.statusOperational
              : l10n.statusDown,
        ),
        const SizedBox(height: DesignTokens.space12),
        _ServiceStatusCard(
          title: l10n.aiService,
          icon: Icons.psychology_rounded,
          isHealthy: health.isAiOk,
          statusLabel: health.isAiOk ? l10n.statusOperational : l10n.statusDown,
        ),
      ],
    );
  }

  Widget _buildErrorCard(BuildContext context, WidgetRef ref, String error) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return ClinicalCard(
      telemetryState: ClinicalTelemetryState.attention,
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: colorScheme.error,
            size: 40,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.unexpectedError,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            error,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: DesignTokens.space16),
          OutlinedButton(
            onPressed: () =>
                ref.read(healthControllerProvider.notifier).refresh(),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _ServiceStatusCard extends StatelessWidget {
  const _ServiceStatusCard({
    required this.title,
    required this.icon,
    required this.isHealthy,
    required this.statusLabel,
  });

  final String title;
  final IconData icon;
  final bool isHealthy;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ClinicalCard(
      telemetryState: isHealthy
          ? ClinicalTelemetryState.cleared
          : ClinicalTelemetryState.attention,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(DesignTokens.space12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(DesignTokens.radiusLarge),
            ),
            child: Icon(
              icon,
              color: isHealthy ? colorScheme.secondary : colorScheme.error,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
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
              ],
            ),
          ),
          ClinicalStatusChip(
            label: statusLabel,
            type: isHealthy ? ClinicalChipType.normal : ClinicalChipType.urgent,
          ),
        ],
      ),
    );
  }
}
