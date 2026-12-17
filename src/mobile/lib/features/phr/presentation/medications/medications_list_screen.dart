import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/medications_controller.dart';
import 'package:healthdastaan/features/phr/presentation/record_actions.dart';

/// Screen displaying active prescribed medications for the authenticated patient.
class MedicationsListScreen extends ConsumerWidget {
  const MedicationsListScreen({super.key});

  Future<void> _showAddMedicationDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: '860975');
    final dosageCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.mobileLogSelfReportedMedication),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileMedicationNameEGMetformin500mg,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: codeCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileRxnormMedicationCode,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: dosageCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileDosageScheduleOptional,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.mobileCancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.of(ctx).pop(true);
            },
            child: Text(context.l10n.mobileSave),
          ),
        ],
      ),
    );

    if (saved == true) {
      await ref
          .read(medicationsControllerProvider.notifier)
          .createMedicationStatement(
            code: codeCtrl.text.trim(),
            codeDisplay: nameCtrl.text.trim(),
            dosageText: dosageCtrl.text.trim().isEmpty
                ? null
                : dosageCtrl.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicationsAsync = ref.watch(medicationsControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileMyMedications),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMedicationDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.mobileLogMedication),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(medicationsControllerProvider.notifier).refresh(),
        child: medicationsAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(DesignTokens.space20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(medicationsControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (paginated) {
            if (paginated.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(DesignTokens.space20),
                children: [
                  AppEmptyState(
                    title: context.l10n.mobileNoActiveMedications,
                    description: context
                        .l10n
                        .mobileYourPrescribedMedicationRequestsWillBeDisplayedHere,
                    icon: Icons.medication_rounded,
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(DesignTokens.space16),
              itemCount: paginated.items.length,
              separatorBuilder: (ctx, i) =>
                  const SizedBox(height: DesignTokens.space12),
              itemBuilder: (ctx, index) {
                final med = paginated.items[index];
                return AppCard(
                  footer: RecordActions(
                    kind: RecordKind.medication,
                    id: med.id,
                    origin: med.origin,
                    value: med.dosageText,
                    onChanged: () => ref
                        .read(medicationsControllerProvider.notifier)
                        .refresh(),
                  ),
                  telemetryState: med.isActive
                      ? ClinicalTelemetryState.cleared
                      : ClinicalTelemetryState.monitoring,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(DesignTokens.space8),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusMedium,
                          ),
                        ),
                        child: Icon(
                          Icons.medication_liquid_rounded,
                          color: vitality.brandCyan,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              med.codeDisplay,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (med.dosageText != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                med.dosageText!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.outline,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      AppStatusChip(
                        domain: StatusDomain.clinicalRecordStatus,
                        value: med.status,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
