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
import 'package:healthdastaan/features/phr/application/allergies_controller.dart';
import 'package:healthdastaan/features/phr/presentation/record_actions.dart';

/// Screen displaying clinical allergy & intolerance records for the authenticated patient.
class AllergiesListScreen extends ConsumerWidget {
  const AllergiesListScreen({super.key});

  Future<void> _showAddAllergyDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final formKey = GlobalKey<FormState>();
    final substanceCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: '91936005');
    final reactionCtrl = TextEditingController();
    var category = 'medication';
    var type = 'allergy';
    var criticality = 'high';
    var severity = 'moderate';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(context.l10n.mobileRecordAllergyIntolerance),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: substanceCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.mobileSubstanceEGPenicillin,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: codeCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.mobileSnomedCode,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: InputDecoration(
                      labelText: context.l10n.mobileCategory,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'medication',
                        child: Text(context.l10n.mobileMedication),
                      ),
                      DropdownMenuItem(
                        value: 'food',
                        child: Text(context.l10n.mobileFood),
                      ),
                      DropdownMenuItem(
                        value: 'environment',
                        child: Text(context.l10n.mobileEnvironment),
                      ),
                      DropdownMenuItem(
                        value: 'biologic',
                        child: Text(context.l10n.mobileBiologic),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => category = v ?? 'medication'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    decoration: InputDecoration(
                      labelText: context.l10n.mobileType,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'allergy',
                        child: Text(context.l10n.mobileAllergy),
                      ),
                      DropdownMenuItem(
                        value: 'intolerance',
                        child: Text(context.l10n.mobileIntolerance),
                      ),
                    ],
                    onChanged: (v) => setState(() => type = v ?? 'allergy'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: criticality,
                    decoration: InputDecoration(
                      labelText: context.l10n.mobileCriticality,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'high',
                        child: Text(context.l10n.mobileHigh),
                      ),
                      DropdownMenuItem(
                        value: 'low',
                        child: Text(context.l10n.mobileLow),
                      ),
                      DropdownMenuItem(
                        value: 'unable_to_assess',
                        child: Text(context.l10n.mobileUnableToAssess),
                      ),
                    ],
                    onChanged: (v) => setState(() => criticality = v ?? 'high'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: severity,
                    decoration: InputDecoration(
                      labelText: context.l10n.mobileSeverity,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'mild',
                        child: Text(context.l10n.mobileMild),
                      ),
                      DropdownMenuItem(
                        value: 'moderate',
                        child: Text(context.l10n.mobileModerate),
                      ),
                      DropdownMenuItem(
                        value: 'severe',
                        child: Text(context.l10n.mobileSevere),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => severity = v ?? 'moderate'),
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: reactionCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.mobileReactionOptional,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(context.l10n.mobileCancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: Text(context.l10n.mobileSave),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await ref
          .read(allergiesControllerProvider.notifier)
          .createAllergy(
            substanceCode: codeCtrl.text.trim(),
            substanceDisplay: substanceCtrl.text.trim(),
            category: category,
            type: type,
            criticality: criticality,
            severity: severity,
            reaction: reactionCtrl.text.trim().isEmpty
                ? null
                : reactionCtrl.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allergiesAsync = ref.watch(allergiesControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileAllergiesIntolerances),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAllergyDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.mobileAddAllergy),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(allergiesControllerProvider.notifier).refresh(),
        child: allergiesAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(DesignTokens.space20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(allergiesControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (paginated) {
            if (paginated.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(DesignTokens.space20),
                children: [
                  AppEmptyState(
                    title: context.l10n.mobileNoKnownAllergies,
                    description: context
                        .l10n
                        .mobileNoActiveClinicalAllergiesOrDrugIntolerancesRecorded,
                    icon: Icons.check_circle_outline_rounded,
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
                final allergy = paginated.items[index];
                return AppCard(
                  footer: RecordActions(
                    kind: RecordKind.allergy,
                    id: allergy.id,
                    origin: allergy.origin,
                    value: allergy.reaction,
                    onChanged: () => ref
                        .read(allergiesControllerProvider.notifier)
                        .refresh(),
                  ),
                  telemetryState: allergy.isActive
                      ? ClinicalTelemetryState.attention
                      : ClinicalTelemetryState.cleared,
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
                          Icons.warning_amber_rounded,
                          color: vitality.brandAccent,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              allergy.substanceDisplay,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Severity: ${allergy.severity}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppStatusChip(
                        domain: StatusDomain.clinicalRecordStatus,
                        value: allergy.clinicalStatus,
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
