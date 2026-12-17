import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/book_timeline.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
import 'package:healthdastaan/features/phr/application/conditions_controller.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';

/// Main Book of Life PHR (Personal Health Record) Hub Screen.
/// Uses Segmented Tab Sections and Quick-Action Speed Dial to eliminate UI overcrowding.
class BookOfLifeTabScreen extends ConsumerStatefulWidget {
  const BookOfLifeTabScreen({super.key});

  @override
  ConsumerState<BookOfLifeTabScreen> createState() =>
      _BookOfLifeTabScreenState();
}

class _BookOfLifeTabScreenState extends ConsumerState<BookOfLifeTabScreen> {
  int _activeSegment =
      0; // 0: Overview & Vitals, 1: Diagnoses & Conditions, 2: Lab Reports & Documents

  Future<void> _exportFhirBundle(BuildContext context) async {
    try {
      final bundle = await ref
          .read(phrRepositoryProvider)
          .exportFhirEverything();
      final pretty = const JsonEncoder.withIndent('  ').convert(bundle);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(context.l10n.bookFhirTitle),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.fhirReadOnlyNotice),
                SizedBox(
                  height: 280,
                  child: SingleChildScrollView(child: Text(pretty)),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(context.l10n.bookClose),
            ),
          ],
        ),
      );
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, e))),
        );
      }
    }
  }

  void _showQuickActionSpeedDial(BuildContext context) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignTokens.radiusXLarge),
          ),
        ),
        builder: (modalCtx) {
          return Padding(
            padding: const EdgeInsets.all(DesignTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.bookAddRecord,
                  style: Theme.of(modalCtx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(DesignTokens.space8),
                    decoration: BoxDecoration(
                      color: DesignTokens.paletteOf(
                        context,
                      )['success-background'],
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusMedium,
                      ),
                    ),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: DesignTokens.paletteOf(context)['success'],
                    ),
                  ),
                  title: Text(
                    context.l10n.addVital,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    context.l10n.bookVitalExamples,
                  ),
                  onTap: () {
                    Navigator.of(modalCtx).pop();
                    unawaited(context.push('/phr/observations/add'));
                  },
                ),
                const Divider(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(DesignTokens.space8),
                    decoration: BoxDecoration(
                      color: DesignTokens.paletteOf(context)['accent'],
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusMedium,
                      ),
                    ),
                    child: Icon(
                      Icons.cloud_upload_rounded,
                      color: DesignTokens.paletteOf(context)['secondary'],
                    ),
                  ),
                  title: Text(
                    context.l10n.bookUploadReport,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    context.l10n.bookUploadHint,
                  ),
                  onTap: () {
                    Navigator.of(modalCtx).pop();
                    unawaited(context.push('/phr/documents/upload'));
                  },
                ),
                const Divider(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(DesignTokens.space8),
                    decoration: BoxDecoration(
                      color: DesignTokens.paletteOf(context)['info-background'],
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusMedium,
                      ),
                    ),
                    child: Icon(
                      Icons.healing_rounded,
                      color: DesignTokens.paletteOf(context)['info'],
                    ),
                  ),
                  title: Text(
                    context.l10n.bookRecordDiagnosis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    context.l10n.bookDiagnosisHint,
                  ),
                  onTap: () {
                    Navigator.of(modalCtx).pop();
                    unawaited(context.push('/phr/conditions'));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final profileAsync = ref.watch(patientProfileControllerProvider);
    final observationsAsync = ref.watch(observationsControllerProvider);
    final conditionsAsync = ref.watch(conditionsControllerProvider);
    final documentsAsync = ref.watch(documentsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.openNavigationMenu,
          icon: const Icon(Icons.menu_rounded),
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabBookOfLife),
        actions: [
          IconButton(
            tooltip: context.l10n.bookEmergencyContacts,
            icon: const Icon(Icons.contact_emergency_outlined),
            onPressed: () => context.push('/phr/contacts'),
          ),
          IconButton(
            tooltip: context.l10n.bookFhirAction,
            icon: const Icon(Icons.download_rounded),
            onPressed: () => _exportFhirBundle(context),
          ),
          IconButton(
            tooltip: context.l10n.bookProfileDetails,
            icon: const Icon(Icons.person_pin_rounded),
            onPressed: () => context.push('/phr/profile'),
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        child: const Icon(Icons.add_rounded, size: 28),
        onPressed: () => _showQuickActionSpeedDial(context),
      ),
      body: Column(
        children: [
          // Segmented Navigation Control Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space16,
              vertical: DesignTokens.space8,
            ),
            color: colorScheme.surfaceContainerLow,
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    label: Text(context.l10n.bookOverview),
                    icon: const Icon(Icons.dashboard_outlined),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text(context.l10n.bookDiagnoses),
                    icon: const Icon(Icons.healing_outlined),
                  ),
                  ButtonSegment(
                    value: 2,
                    label: Text(context.l10n.bookReports),
                    icon: const Icon(Icons.folder_open_outlined),
                  ),
                ],
                selected: {_activeSegment},
                onSelectionChanged: (selectedSet) {
                  setState(() => _activeSegment = selectedSet.first);
                },
              ),
            ),
          ),

          // Main Segment Content Area
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(patientTimelineProvider);
                await Future.wait([
                  ref.read(patientProfileControllerProvider.notifier).refresh(),
                  ref.read(observationsControllerProvider.notifier).refresh(),
                  ref.read(conditionsControllerProvider.notifier).refresh(),
                  ref.read(documentsControllerProvider.notifier).refresh(),
                ]);
              },
              child: ListView(
                padding: const EdgeInsets.all(DesignTokens.space20),
                children: [
                  // SEGMENT 0: Overview & Vitals
                  if (_activeSegment == 0) ...[
                    // Patient Profile Hero Summary
                    profileAsync.when(
                      loading: () => const ClinicalCardShimmer(height: 80),
                      error: (err, _) => AppErrorState(
                        errorMessage: localizedError(context, err),
                        onRetry: () => ref
                            .read(patientProfileControllerProvider.notifier)
                            .refresh(),
                      ),
                      data: (profile) => ClinicalCard(
                        telemetryState: ClinicalTelemetryState.cleared,
                        onTap: () => context.push('/phr/profile'),
                        child: Row(
                          children: [
                            ClinicalAvatarImage(
                              initials: profile.initials,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.fullName,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.bookBloodAndIds(
                                      profile.bloodType ??
                                          l10n.unrecordedBloodType,
                                      profile.identifiers.length,
                                    ),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space20),
                    const BookTimeline(),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.vitalsTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/phr/observations'),
                          child: Text(context.l10n.viewAll),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.space8),

                    observationsAsync.when(
                      loading: () => const ClinicalListShimmer(),
                      error: (err, _) => AppErrorState(
                        errorMessage: localizedError(context, err),
                        onRetry: () => ref
                            .read(observationsControllerProvider.notifier)
                            .refresh(),
                      ),
                      data: (paginated) {
                        if (paginated.items.isEmpty) {
                          return AppEmptyState(
                            title: context.l10n.recentVitalsEmpty,
                            description: context.l10n.recentVitalsHint,
                            actionLabel: context.l10n.addVital,
                            onActionPressed: () =>
                                context.push('/phr/observations/add'),
                          );
                        }

                        final recentVitals = paginated.items.take(3).toList();
                        return Column(
                          children: recentVitals.map((obs) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: DesignTokens.space8,
                              ),
                              child: AppCard(
                                child: ListTile(
                                  onTap: () =>
                                      context.push('/phr/observations'),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  title: Text(
                                    observationLabel(
                                      context,
                                      obs.code,
                                      obs.codeDisplay,
                                    ),
                                  ),
                                  subtitle: Text(
                                    [obs.formattedValue, obs.formattedUnit]
                                        .where((value) => value.isNotEmpty)
                                        .join(' '),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],

                  // SEGMENT 1: Active Conditions & Diagnoses
                  if (_activeSegment == 1) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.conditionsTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/phr/conditions'),
                          child: Text(context.l10n.bookFullList),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    conditionsAsync.when(
                      loading: () => const ClinicalListShimmer(itemCount: 3),
                      error: (err, _) => AppErrorState(
                        errorMessage: localizedError(context, err),
                        onRetry: () => ref
                            .read(conditionsControllerProvider.notifier)
                            .refresh(),
                      ),
                      data: (paginated) {
                        if (paginated.items.isEmpty) {
                          return ClinicalCard(
                            child: Text(
                              context.l10n.bookEmptyConditions,
                              style: textTheme.bodySmall,
                            ),
                          );
                        }

                        return Column(
                          children: paginated.items.map((cond) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: DesignTokens.space8,
                              ),
                              child: ClinicalCard(
                                telemetryState: cond.isActive
                                    ? ClinicalTelemetryState.attention
                                    : ClinicalTelemetryState.cleared,
                                onTap: () => context.push('/phr/conditions'),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cond.codeDisplay,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    ClinicalStatusChip(
                                      label: cond.clinicalStatus.toUpperCase(),
                                      type: cond.isActive
                                          ? ClinicalChipType.urgent
                                          : ClinicalChipType.normal,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],

                  // SEGMENT 2: Medical Documents & Reports
                  if (_activeSegment == 2) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.documentsTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/phr/documents'),
                          child: Text(context.l10n.bookFullLibrary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    documentsAsync.when(
                      loading: () => const ClinicalListShimmer(itemCount: 3),
                      error: (err, _) => AppErrorState(
                        errorMessage: localizedError(context, err),
                        onRetry: () => ref
                            .read(documentsControllerProvider.notifier)
                            .refresh(),
                      ),
                      data: (paginated) {
                        if (paginated.items.isEmpty) {
                          return ClinicalCard(
                            child: Text(
                              context.l10n.bookEmptyDocuments,
                              style: textTheme.bodySmall,
                            ),
                          );
                        }

                        return Column(
                          children: paginated.items.map((doc) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: DesignTokens.space8,
                              ),
                              child: ClinicalCard(
                                onTap: () => context.push('/phr/documents'),
                                child: Row(
                                  children: [
                                    Icon(
                                      doc.isPdf
                                          ? Icons.picture_as_pdf_rounded
                                          : Icons.insert_drive_file_rounded,
                                      color: vitality.brandCyan,
                                    ),
                                    const SizedBox(width: DesignTokens.space12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            doc.fileName,
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          Text(
                                            '${documentLabel(context, doc.docType)} • ${doc.formattedSize}',
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: colorScheme.outline,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
