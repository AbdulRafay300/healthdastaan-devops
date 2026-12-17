import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/models/practitioner_me_model.dart';
import 'package:healthdastaan/features/appointments/presentation/appointment_labels.dart';

/// UC-13 Step 1: Doctor profile day & night fee configuration (`PATCH /v1/practitioners/me`).
class DoctorFeesScreen extends ConsumerStatefulWidget {
  const DoctorFeesScreen({super.key});

  @override
  ConsumerState<DoctorFeesScreen> createState() => _DoctorFeesScreenState();
}

class _DoctorFeesScreenState extends ConsumerState<DoctorFeesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dayFeeController = TextEditingController();
  final _nightFeeController = TextEditingController();
  String _serviceMode = 'both';
  bool _hydrated = false;
  bool _saving = false;
  String? _inlineError;

  @override
  void dispose() {
    _dayFeeController.dispose();
    _nightFeeController.dispose();
    super.dispose();
  }

  void _hydrate(PractitionerMeModel profile) {
    if (_hydrated) return;
    _hydrated = true;
    if (profile.feeAmount != null) {
      _dayFeeController.text = profile.feeAmount!.toStringAsFixed(0);
    }
    if (profile.feeNightAmount != null) {
      _nightFeeController.text = profile.feeNightAmount!.toStringAsFixed(0);
    }
    if (profile.serviceMode case final mode?
        when mode == 'online' || mode == 'in_person' || mode == 'both') {
      _serviceMode = mode;
    }
  }

  String? _validateOptionalAmount(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!RefinementValidation.fee(trimmed)) {
      return localizedErrorCode(context, 'FEE_INVALID');
    }
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final dayText = _dayFeeController.text.trim();
    final nightText = _nightFeeController.text.trim();
    final dayFee = dayText.isEmpty ? null : double.tryParse(dayText);
    final nightFee = nightText.isEmpty ? null : double.tryParse(nightText);

    setState(() {
      _saving = true;
      _inlineError = null;
    });

    try {
      await ref
          .read(practitionerFeesControllerProvider.notifier)
          .saveFees(
            feeAmount: dayFee,
            feeNightAmount: nightFee,
            serviceMode: _serviceMode,
          );
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.doctorFeesSavedToast)),
      );
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _inlineError = localizedError(context, err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profileAsync = ref.watch(practitionerFeesControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.doctorFeesTitle)),
      body: profileAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(DesignTokens.space16),
          child: ClinicalListShimmer(),
        ),
        error: (err, _) => Padding(
          padding: const EdgeInsets.all(DesignTokens.space20),
          child: AppErrorState(
            errorMessage: localizedError(context, err),
            onRetry: () =>
                ref.read(practitionerFeesControllerProvider.notifier).refresh(),
          ),
        ),
        data: (profile) {
          _hydrate(profile);
          return ListView(
            padding: const EdgeInsets.all(DesignTokens.space16),
            children: [
              AppCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppPageHeader(
                        profile.displayName,
                        subtitle: l10n.doctorFeesSubtitle,
                      ),
                      const SizedBox(height: DesignTokens.space16),
                      AppTextField(
                        controller: _dayFeeController,
                        enabled: !_saving,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: l10n.doctorDayFeeInput,
                        ),
                        validator: _validateOptionalAmount,
                      ),
                      const SizedBox(height: DesignTokens.space12),
                      AppTextField(
                        controller: _nightFeeController,
                        enabled: !_saving,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: l10n.doctorNightFeeInput,
                        ),
                        validator: _validateOptionalAmount,
                      ),
                      const SizedBox(height: DesignTokens.space16),
                      Text(
                        l10n.doctorServiceModeLabel,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: DesignTokens.space8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          segments: [
                            ButtonSegment<String>(
                              value: 'in_person',
                              label: Text(
                                appointmentTypeLabel(context, 'in_person'),
                              ),
                            ),
                            ButtonSegment<String>(
                              value: 'online',
                              label: Text(
                                appointmentTypeLabel(context, 'online'),
                              ),
                            ),
                            ButtonSegment<String>(
                              value: 'both',
                              label: Text(
                                appointmentTypeLabel(context, 'both'),
                              ),
                            ),
                          ],
                          selected: {_serviceMode},
                          onSelectionChanged: _saving
                              ? null
                              : (sel) =>
                                    setState(() => _serviceMode = sel.first),
                        ),
                      ),
                      if (_inlineError case final message?) ...[
                        const SizedBox(height: DesignTokens.space12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            message,
                            style: TextStyle(
                              color: DesignTokens.paletteOf(context)['danger'],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: DesignTokens.space16),
                      AppPrimaryButton(
                        onPressed: _saving ? null : _save,
                        isLoading: _saving,
                        icon: Icons.save_outlined,
                        label: l10n.doctorSaveFeesButton,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
