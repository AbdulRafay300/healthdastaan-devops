import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/conditions_controller.dart';
import 'package:healthdastaan/features/phr/presentation/record_actions.dart';

/// Screen displaying conditions & diagnoses list with form to add new condition.
class ConditionsListScreen extends ConsumerStatefulWidget {
  const ConditionsListScreen({super.key});

  @override
  ConsumerState<ConditionsListScreen> createState() =>
      _ConditionsListScreenState();
}

class _ConditionsListScreenState extends ConsumerState<ConditionsListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController(text: '73211009');
  final _codeDisplayController = TextEditingController();
  bool _isAdding = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    _codeDisplayController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(conditionsControllerProvider.notifier)
          .createCondition(
            code: _codeController.text.trim(),
            codeDisplay: _codeDisplayController.text.trim(),
            onsetDate: DateTime.now().toIso8601String().substring(0, 10),
          );

      if (mounted) {
        setState(() {
          _isAdding = false;
          _codeDisplayController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(context)['success'],
            behavior: SnackBarBehavior.floating,
            content: Text(
              context.l10n.mobileClinicalConditionAddedSuccessfully,
            ),
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conditionsAsync = ref.watch(conditionsControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileConditionsDiagnoses),
        actions: [
          IconButton(
            tooltip: _isAdding ? context.l10n.mobileCloseForm : 'Add Condition',
            icon: Icon(_isAdding ? Icons.close_rounded : Icons.add_rounded),
            onPressed: () => setState(() => _isAdding = !_isAdding),
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(conditionsControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(DesignTokens.space20),
          children: [
            if (_isAdding) ...[
              AppCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.mobileRecordNewConditionDiagnosis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.space12),
                      if (_errorMessage != null) ...[
                        Text(
                          _errorMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                      ],
                      AppTextField(
                        controller: _codeDisplayController,
                        decoration: InputDecoration(
                          labelText:
                              context.l10n.mobileConditionNameDiagnosisRequired,
                          hintText: context
                              .l10n
                              .mobileEGType2DiabetesMellitusEssentialHypertension,
                          prefixIcon: const Icon(Icons.healing_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return context.l10n.mobileConditionNameIsRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: DesignTokens.space12),
                      AppTextField(
                        controller: _codeController,
                        decoration: InputDecoration(
                          labelText: context.l10n.mobileSnomedCtIcdCode,
                          prefixIcon: const Icon(Icons.numbers_rounded),
                        ),
                      ),
                      const SizedBox(height: DesignTokens.space16),
                      AppPrimaryButton(
                        onPressed: _handleCreate,
                        isLoading: _isLoading,
                        label: context.l10n.mobileSaveDiagnosisCondition,
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space20),
            ],

            conditionsAsync.when(
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(conditionsControllerProvider.notifier).refresh(),
              ),
              data: (paginated) {
                if (paginated.items.isEmpty) {
                  return AppEmptyState(
                    title: context.l10n.mobileNoDiagnosesRecorded,
                    description: context
                        .l10n
                        .mobileNoActiveClinicalConditionsRecordedInYourHealthRecord,
                    icon: Icons.healing_outlined,
                    actionLabel: context.l10n.mobileAddDiagnosis,
                    onActionPressed: () => setState(() => _isAdding = true),
                  );
                }

                return Column(
                  children: paginated.items.map((cond) {
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: DesignTokens.space12,
                      ),
                      child: AppCard(
                        footer: RecordActions(
                          kind: RecordKind.condition,
                          id: cond.id,
                          origin: cond.origin,
                          value: cond.codeDisplay,
                          onChanged: () => ref
                              .read(conditionsControllerProvider.notifier)
                              .refresh(),
                        ),
                        telemetryState: cond.isActive
                            ? ClinicalTelemetryState.attention
                            : ClinicalTelemetryState.cleared,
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
                                cond.isActive
                                    ? Icons.warning_amber_rounded
                                    : Icons.check_circle_outline_rounded,
                                color: cond.isActive
                                    ? vitality.brandPrimary
                                    : vitality.brandEmerald,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cond.codeDisplay,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'SNOMED: ${cond.code} • Onset: ${cond.onsetDate ?? "N/A"}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppStatusChip(
                              domain: StatusDomain.recordVerification,
                              value: cond.verificationStatus,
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
        ),
      ),
    );
  }
}
