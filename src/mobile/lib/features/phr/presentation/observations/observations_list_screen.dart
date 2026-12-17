import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/book_timeline.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/presentation/record_actions.dart';

/// Screen displaying paginated list of clinical observations (vitals & labs) with category filtering.
class ObservationsListScreen extends ConsumerStatefulWidget {
  const ObservationsListScreen({super.key});

  @override
  ConsumerState<ObservationsListScreen> createState() =>
      _ObservationsListScreenState();
}

class _ObservationsListScreenState
    extends ConsumerState<ObservationsListScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final observationsAsync = ref.watch(observationsControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileVitalsLabFindings),
        actions: [
          IconButton(
            tooltip: context.l10n.addVital,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/phr/observations/add'),
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      body: Column(
        children: [
          // Category Filtering Bar
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space16,
              vertical: DesignTokens.space8,
            ),
            color: colorScheme.surfaceContainerLow,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text(context.l10n.mobileAllObservations),
                    selected: _selectedCategory == null,
                    onSelected: (_) {
                      setState(() => _selectedCategory = null);
                      unawaited(
                        ref
                            .read(observationsControllerProvider.notifier)
                            .filterByCategory(null),
                      );
                    },
                  ),
                  const SizedBox(width: DesignTokens.space8),
                  FilterChip(
                    label: Text(context.l10n.mobileVitalSigns),
                    selected: _selectedCategory == 'vital_signs',
                    onSelected: (_) {
                      setState(() => _selectedCategory = 'vital_signs');
                      unawaited(
                        ref
                            .read(observationsControllerProvider.notifier)
                            .filterByCategory('vital_signs'),
                      );
                    },
                  ),
                  const SizedBox(width: DesignTokens.space8),
                  FilterChip(
                    label: Text(context.l10n.mobileLabFindings),
                    selected: _selectedCategory == 'laboratory',
                    onSelected: (_) {
                      setState(() => _selectedCategory = 'laboratory');
                      unawaited(
                        ref
                            .read(observationsControllerProvider.notifier)
                            .filterByCategory('laboratory'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Content Area
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(observationsControllerProvider.notifier).refresh(),
              child: observationsAsync.when(
                loading: () => const ClinicalListShimmer(),
                error: (err, _) => ListView(
                  padding: const EdgeInsets.all(DesignTokens.space20),
                  children: [
                    AppErrorState(
                      errorMessage: localizedError(context, err),
                      onRetry: () => ref
                          .read(observationsControllerProvider.notifier)
                          .refresh(),
                    ),
                  ],
                ),
                data: (paginated) {
                  if (paginated.items.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(DesignTokens.space20),
                      children: [
                        AppEmptyState(
                          title: context.l10n.mobileNoObservationsRecorded,
                          description: context
                              .l10n
                              .mobileLogYourFirstHeartRateBloodPressureOrLabFinding,
                          icon: Icons.speed_rounded,
                          actionLabel: _selectedCategory != null
                              ? context.l10n.clearFilters
                              : context.l10n.mobileLogVitalReading,
                          onActionPressed: _selectedCategory != null
                              ? () {
                                  setState(() => _selectedCategory = null);
                                  unawaited(
                                    ref
                                        .read(
                                          observationsControllerProvider
                                              .notifier,
                                        )
                                        .filterByCategory(null),
                                  );
                                }
                              : () => context.push('/phr/observations/add'),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(DesignTokens.space16),
                    itemCount:
                        paginated.items.length +
                        (paginated.meta.hasNextPage ? 1 : 0),
                    separatorBuilder: (ctx, i) =>
                        const SizedBox(height: DesignTokens.space12),
                    itemBuilder: (ctx, index) {
                      if (index == paginated.items.length) {
                        unawaited(
                          ref
                              .read(observationsControllerProvider.notifier)
                              .loadNextPage(),
                        );
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(DesignTokens.space16),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final obs = paginated.items[index];
                      final systolic = obs.components
                          .where((part) => part.code == '8480-6')
                          .firstOrNull;
                      final diastolic = obs.components
                          .where((part) => part.code == '8462-4')
                          .firstOrNull;
                      final dateFormatted = obs.effectiveTime != null
                          ? DisplayFormats.pakistanDateTime(
                              DateTime.parse(obs.effectiveTime!),
                              Localizations.localeOf(context).languageCode,
                            )
                          : context.l10n.mobileRecordedRecently;

                      return AppCard(
                        footer: RecordActions(
                          kind: RecordKind.observation,
                          id: obs.id,
                          origin: obs.origin,
                          value:
                              obs.valueNumeric?.toString() ?? obs.valueString,
                          numeric: obs.valueNumeric != null,
                          loinc: obs.code,
                          unitCode: obs.unitCode,
                          bloodPressure:
                              obs.code == '85354-9' &&
                                  systolic != null &&
                                  diastolic != null
                              ? (systolic.value, diastolic.value)
                              : null,
                          onChanged: () {
                            unawaited(
                              ref
                                  .read(observationsControllerProvider.notifier)
                                  .refresh(),
                            );
                            ref.invalidate(patientTimelineProvider);
                          },
                        ),
                        telemetryState: obs.category == 'vital_signs'
                            ? ClinicalTelemetryState.cleared
                            : ClinicalTelemetryState.monitoring,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(
                                DesignTokens.space8,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(
                                  DesignTokens.radiusMedium,
                                ),
                              ),
                              child: Icon(
                                obs.category == 'vital_signs'
                                    ? Icons.monitor_heart_outlined
                                    : Icons.science_outlined,
                                color: vitality.brandCyan,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    observationLabel(
                                      context,
                                      obs.code,
                                      obs.codeDisplay,
                                    ),
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    dateFormatted,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  obs.formattedValue,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: vitality.brandPrimary,
                                  ),
                                ),
                                Text(
                                  obs.formattedUnit,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        onPressed: () => context.push('/phr/observations/add'),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          context.l10n.mobileLogVital,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
