import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';

/// Doctor's Shared Patient Summary screen using GET /v1/shared/patients/:patientId/summary (UC-08).
class SharedPatientSummaryScreen extends ConsumerWidget {
  const SharedPatientSummaryScreen({
    required this.patientId,
    super.key,
    this.patientName,
  });

  final String patientId;
  final String? patientName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(sharedPatientSummaryProvider(patientId));

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.recordPatientSummary)),
      body: summaryAsync.when(
        loading: () => const ClinicalListShimmer(),
        error: (err, _) => Padding(
          padding: const EdgeInsets.all(DesignTokens.space20),
          child: AppErrorState(
            errorMessage: localizedError(context, err),
            onRetry: () =>
                ref.invalidate(sharedPatientSummaryProvider(patientId)),
          ),
        ),
        data: (summary) {
          final hasAny =
              summary.latestVitals.isNotEmpty ||
              summary.allergies.isNotEmpty ||
              summary.activeConditions.isNotEmpty ||
              summary.medicationStatements.isNotEmpty ||
              summary.medicationRequests.isNotEmpty;

          if (!hasAny) {
            return Padding(
              padding: const EdgeInsets.all(DesignTokens.space20),
              child: AppEmptyState(
                title: context.l10n.mobileNoConsentedRecords,
                description: context
                    .l10n
                    .mobileNoClinicalRecordsAreAvailableWithinTheConsentedDataTypes,
                icon: Icons.folder_open_rounded,
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(DesignTokens.space16),
            children: [
              if (summary.latestVitals.isNotEmpty) ...[
                Text(
                  context.l10n.mobileLatestVitals,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: DesignTokens.space8),
                ...summary.latestVitals.map(
                  (v) => Padding(
                    padding: const EdgeInsets.only(bottom: DesignTokens.space8),
                    child: AppCard(
                      child: Text(
                        '${observationLabel(context, v['code']?.toString(), v['codeDisplay']?.toString())}: ${v['valueNumeric'] ?? v['valueString'] ?? ''} ${v['unit'] ?? ''}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),
              ],
              if (summary.allergies.isNotEmpty) ...[
                Text(
                  context.l10n.mobileAllergies,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: DesignTokens.space8),
                ...summary.allergies.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: DesignTokens.space8),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recordDescriptor(
                              context,
                              a['substanceDisplay']?.toString(),
                              a['substanceCode']?.toString(),
                            ),
                          ),
                          if (a['severity'] case final String severity)
                            Text(allergySeverityLabel(context, severity)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),
              ],
              if (summary.activeConditions.isNotEmpty) ...[
                Text(
                  context.l10n.mobileActiveConditions,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: DesignTokens.space8),
                ...summary.activeConditions.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: DesignTokens.space8),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recordDescriptor(
                              context,
                              c['codeDisplay']?.toString(),
                              c['code']?.toString(),
                            ),
                          ),

                          if (c['clinicalStatus']
                              case final String clinicalStatus)
                            AppStatusChip(
                              domain: StatusDomain.clinicalRecordStatus,
                              value: clinicalStatus,
                            ),
                          if (c['verificationStatus'] case final String status)
                            AppStatusChip(
                              domain: StatusDomain.recordVerification,
                              value: status,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),
              ],
              if (summary.medicationStatements.isNotEmpty ||
                  summary.medicationRequests.isNotEmpty) ...[
                Text(
                  context.l10n.mobileMedications,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: DesignTokens.space8),
                ...[
                  ...summary.medicationStatements,
                  ...summary.medicationRequests,
                ].map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: DesignTokens.space8),
                    child: AppCard(
                      child: Text(
                        '${recordDescriptor(context, m['codeDisplay']?.toString(), m['code']?.toString())} ${m['dosageText'] != null ? '• ${m['dosageText']}' : ''}',
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
