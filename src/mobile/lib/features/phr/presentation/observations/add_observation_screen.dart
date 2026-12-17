import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/book_timeline.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';

/// Screen for recording new clinical vitals with reference guidance ranges.
class AddObservationScreen extends ConsumerStatefulWidget {
  const AddObservationScreen({super.key});

  @override
  ConsumerState<AddObservationScreen> createState() =>
      _AddObservationScreenState();
}

class _AddObservationScreenState extends ConsumerState<AddObservationScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedVitalType = 'heart_rate';
  final _valueNumericController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  String? _errorMessage;
  bool _isLoading = false;

  final Map<String, Map<String, String>> _vitalSpecs = {
    'heart_rate': {
      'code': '8867-4',
      'display': 'Heart rate',
      'category': 'vital_signs',
      'unit': 'bpm',
      'unitCode': '/min',
      'example': '72',
    },
    'blood_pressure': {
      'code': '85354-9',
      'display': 'Blood pressure (Systolic & Diastolic)',
      'category': 'vital_signs',
      'unit': 'mmHg',
      'unitCode': 'mm[Hg]',
    },
    'spo2': {
      'code': '59408-5',
      'display': 'Oxygen saturation (SpO2)',
      'category': 'vital_signs',
      'unit': '%',
      'unitCode': '%',
      'example': '98',
    },
    'body_temp': {
      'code': '8310-5',
      'display': 'Body temperature',
      'category': 'vital_signs',
      'unit': '°C',
      'unitCode': 'Cel',
      'example': '37.0',
    },
    'weight': {
      'code': '29463-7',
      'display': 'Weight',
      'category': 'vital_signs',
      'unit': 'kg',
      'unitCode': 'kg',
      'example': '70',
    },
    'height': {
      'code': '8302-2',
      'display': 'Height',
      'category': 'vital_signs',
      'unit': 'cm',
      'unitCode': 'cm',
      'example': '170',
    },
    'blood_glucose': {
      'code': '2339-0',
      'display': 'Blood glucose',
      'category': 'laboratory',
      'unit': 'mg/dL',
      'unitCode': 'mg/dL',
      'example': '95',
    },
  };

  @override
  void dispose() {
    _valueNumericController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final spec = _vitalSpecs[_selectedVitalType]!;
    final category = spec['category']!;
    final code = spec['code']!;
    final codeDisplay = spec['display']!;
    final unit = spec['unit']!;

    setState(() => _isLoading = true);

    try {
      if (_selectedVitalType == 'blood_pressure') {
        final sys = double.parse(_systolicController.text.trim());
        final dia = double.parse(_diastolicController.text.trim());
        if (!RefinementValidation.bloodPressure(sys, dia)) {
          setState(
            () => _errorMessage = localizedErrorCode(
              context,
              'BLOOD_PRESSURE_INVALID',
            ),
          );
          return;
        }

        await ref
            .read(observationsControllerProvider.notifier)
            .createObservation(
              category: category,
              code: code,
              codeSystem: 'http://loinc.org',
              unitCode: spec['unitCode'],
              codeDisplay: codeDisplay,
              unit: unit,
              components: [
                {
                  'code': '8480-6',
                  'display': 'Systolic',
                  'value': sys,
                  'unit': unit,
                  'unitCode': 'mm[Hg]',
                  'codeSystem': 'http://loinc.org',
                },
                {
                  'code': '8462-4',
                  'display': 'Diastolic',
                  'value': dia,
                  'unit': unit,
                  'unitCode': 'mm[Hg]',
                  'codeSystem': 'http://loinc.org',
                },
              ],
            );
      } else {
        final val = double.parse(_valueNumericController.text.trim());
        await ref
            .read(observationsControllerProvider.notifier)
            .createObservation(
              category: category,
              code: code,
              codeSystem: 'http://loinc.org',
              unitCode: spec['unitCode'],
              codeDisplay: codeDisplay,
              valueNumeric: val,
              unit: unit,
            );
      }

      if (mounted) {
        ref.invalidate(patientTimelineProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(context)['success'],
            behavior: SnackBarBehavior.floating,
            content: Text(
              context.l10n.mobileVitalSignReadingRecordedSuccessfully,
            ),
          ),
        );
        context.pop();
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
    final l10n = context.l10n;
    final reference = switch (_selectedVitalType) {
      'heart_rate' => l10n.referenceHeartRate,
      'blood_pressure' => l10n.referenceBloodPressure,
      'spo2' => l10n.referenceOxygen,
      'body_temp' => l10n.referenceTemperature,
      'blood_glucose' => l10n.referenceBloodGlucose,
      _ => null,
    };
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final spec = _vitalSpecs[_selectedVitalType]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addVital),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                padding: const EdgeInsets.all(DesignTokens.space20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.mobileSelectVitalSignType,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedVitalType,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.monitor_heart_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'heart_rate',
                          child: Text(context.l10n.mobileHeartRateBpm),
                        ),
                        DropdownMenuItem(
                          value: 'blood_pressure',
                          child: Text(context.l10n.mobileBloodPressureMmhg),
                        ),
                        DropdownMenuItem(
                          value: 'spo2',
                          child: Text(context.l10n.mobileOxygenSaturationSpo2),
                        ),
                        DropdownMenuItem(
                          value: 'body_temp',
                          child: Text(context.l10n.mobileBodyTemperatureC),
                        ),
                        DropdownMenuItem(
                          value: 'blood_glucose',
                          child: Text(context.l10n.mobileBloodGlucoseMgDl),
                        ),
                        DropdownMenuItem(
                          value: 'weight',
                          child: Text(context.l10n.mobileWeightKg),
                        ),
                        DropdownMenuItem(
                          value: 'height',
                          child: Text(context.l10n.mobileHeightCm),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedVitalType = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space16),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(DesignTokens.space12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(
                      DesignTokens.radiusMedium,
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),
              ],

              ClinicalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.mobileMeasurementInput,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        ClinicalStatusChip(
                          label: spec['unit']!,
                          type: ClinicalChipType.normal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (reference != null)
                      Text(
                        reference,
                        style: textTheme.bodySmall?.copyWith(
                          color: vitality.brandCyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: DesignTokens.space16),

                    if (_selectedVitalType == 'blood_pressure') ...[
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _systolicController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: context.l10n.mobileSystolicRequired,
                                hintText: '120',
                                suffixText: 'mmHg',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                final n = double.tryParse(v.trim());
                                if (!RefinementValidation.vital(
                                  '8480-6',
                                  n,
                                  'mm[Hg]',
                                )) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: DesignTokens.space12),
                          Expanded(
                            child: AppTextField(
                              controller: _diastolicController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: context.l10n.mobileDiastolicRequired,
                                hintText: '80',
                                suffixText: 'mmHg',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                final n = double.tryParse(v.trim());
                                if (!RefinementValidation.vital(
                                  '8462-4',
                                  n,
                                  'mm[Hg]',
                                )) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      AppTextField(
                        controller: _valueNumericController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              context.l10n.mobileMeasurementValueRequired,
                          hintText: switch (spec['example']) {
                            final String example => l10n.exampleIdentifier(
                              example,
                            ),
                            _ => null,
                          },
                          suffixText: spec['unit'],
                          prefixIcon: const Icon(Icons.speed_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return context
                                .l10n
                                .mobileMeasurementValueIsRequired;
                          }
                          final n = double.tryParse(v.trim());
                          if (!RefinementValidation.vital(
                            spec['code']!,
                            n,
                            spec['unitCode']!,
                          )) {
                            return localizedErrorCode(
                              context,
                              'VITAL_VALUE_OUT_OF_RANGE',
                            );
                          }
                          return null;
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space24),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleSave,
                icon: const Icon(Icons.save_rounded),
                label: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : Text(
                        context.l10n.mobileSaveVitalReading,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
