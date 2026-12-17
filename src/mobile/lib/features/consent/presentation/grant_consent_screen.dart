import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/grant_consent_controller.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';

/// Form screen allowing patients to grant time-bound and purpose-restricted clinical consent.
/// Features an HCI-focused Searchable Practitioner/Facility Selector Modal.
class GrantConsentScreen extends ConsumerStatefulWidget {
  const GrantConsentScreen({super.key});

  @override
  ConsumerState<GrantConsentScreen> createState() => _GrantConsentScreenState();
}

class _GrantConsentScreenState extends ConsumerState<GrantConsentScreen> {
  final _formKey = GlobalKey<FormState>();

  String _granteeType = 'practitioner';
  final _granteeIdController = TextEditingController();
  String? _selectedGranteeName;

  String _dataType = 'all';
  String _accessType = 'read';
  String _purpose = 'treatment';
  DateTime _periodEnd = DateTime.now().add(const Duration(days: 7));
  final _notesController = TextEditingController();

  String? _errorMessage;

  @override
  void dispose() {
    _granteeIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _periodEnd,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _periodEnd = picked);
    }
  }

  void _showGranteeSearchModal() {
    if (_granteeType == 'organization') {
      final orgIdCtrl = TextEditingController(text: _granteeIdController.text);
      unawaited(
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(context.l10n.mobileEnterOrganizationId),
            content: TextField(
              controller: orgIdCtrl,
              decoration: InputDecoration(
                labelText: context.l10n.mobileVerifiedOrganizationUuid,
                hintText: context.l10n.exampleIdentifier(
                  '550e8400-e29b-41d4-a716-446655440000',
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(context.l10n.mobileCancel),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _granteeIdController.text = orgIdCtrl.text.trim();
                    _selectedGranteeName = orgIdCtrl.text.trim();
                  });
                  Navigator.of(ctx).pop();
                },
                child: Text(context.l10n.mobileSelect),
              ),
            ],
          ),
        ),
      );
      return;
    }

    final searchController = TextEditingController();
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignTokens.radiusXLarge),
          ),
        ),
        builder: (modalCtx) {
          return Consumer(
            builder: (ctx, modalRef, _) {
              final dirAsync = modalRef.watch(directoryPractitionersProvider);
              return StatefulBuilder(
                builder: (ctx, setModalState) {
                  return Padding(
                    padding: EdgeInsets.only(
                      top: 20,
                      left: 20,
                      right: 20,
                      bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              context.l10n.mobileSelectApprovedDoctor,
                              style: Theme.of(ctx).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => Navigator.of(ctx).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: DesignTokens.space12),
                        TextField(
                          controller: searchController,
                          decoration: InputDecoration(
                            hintText: context
                                .l10n
                                .mobileSearchByDoctorNameOrSpecialty,
                            prefixIcon: const Icon(Icons.search_rounded),
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                        const SizedBox(height: DesignTokens.space16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 280),
                          child: dirAsync.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (err, _) => AppErrorState(
                              errorMessage: localizedError(context, err),
                              onRetry: () => modalRef.invalidate(
                                directoryPractitionersProvider,
                              ),
                            ),
                            data: (practitioners) {
                              final q = searchController.text
                                  .toLowerCase()
                                  .trim();
                              final filtered = practitioners.where((p) {
                                if (q.isEmpty) return true;
                                return p.fullName.toLowerCase().contains(q) ||
                                    p.category.toLowerCase().contains(q);
                              }).toList();
                              if (filtered.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.all(
                                    DesignTokens.space24,
                                  ),
                                  child: Center(
                                    child: Text(
                                      context
                                          .l10n
                                          .mobileNoApprovedPractitionersFound,
                                    ),
                                  ),
                                );
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                itemCount: filtered.length,
                                itemBuilder: (ctx, index) {
                                  final item = filtered[index];
                                  return ListTile(
                                    minVerticalPadding: 12,
                                    title: Text(
                                      item.fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${item.category} • ${item.registrationNumber ?? context.l10n.statusClinicHospitalStatusVerified}',
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _granteeIdController.text = item.id;
                                        _selectedGranteeName = item.fullName;
                                      });
                                      Navigator.of(ctx).pop();
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ).whenComplete(searchController.dispose),
    );
  }

  Future<void> _submitGrant() async {
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final res = await ref
          .read(grantConsentControllerProvider.notifier)
          .grantConsent(
            granteeType: _granteeType,
            granteeId: _granteeIdController.text.trim(),
            dataType: _dataType,
            accessType: _accessType,
            purpose: _purpose,
            periodEnd: _periodEnd.toUtc().toIso8601String(),
            notes: _notesController.text.trim(),
          );

      if (res == null && mounted) {
        final controllerError = ref.read(grantConsentControllerProvider).error;
        if (controllerError is AppException &&
            controllerError.statusCode == 404) {
          setState(
            () => _errorMessage = localizedError(context, controllerError),
          );
        } else if (controllerError != null) {
          setState(
            () => _errorMessage = localizedError(context, controllerError),
          );
        } else {
          setState(
            () => _errorMessage = context.l10n.errorFallback,
          );
        }
        return;
      }

      if (res != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(
              context,
            )['success-background'],
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: DesignTokens.paletteOf(context)['success'],
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.mobileConsentPolicyGrantedSuccessfully,
                    style: TextStyle(
                      color: DesignTokens.paletteOf(context)['success'],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        if (e.statusCode == 404) {
          setState(
            () => _errorMessage =
                'Selected practitioner is not currently registered in the live database. In local demo mode, please use verified practitioner credentials or register a doctor account first.',
          );
        } else {
          setState(() => _errorMessage = localizedError(context, e));
        }
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _errorMessage = localizedError(context, e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final grantState = ref.watch(grantConsentControllerProvider);
    final isLoading = grantState is AsyncLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileGrantNewAccessConsent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClinicalCard(
                telemetryState: _errorMessage != null
                    ? ClinicalTelemetryState.attention
                    : ClinicalTelemetryState.cleared,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: vitality.brandEmerald,
                          size: 28,
                        ),
                        const SizedBox(width: DesignTokens.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.mobilePatientPrivacyAuthorization,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                context
                                    .l10n
                                    .mobileServerEnforcedAccessBoundaryWithCryptographicAuditing,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space20),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(DesignTokens.space12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(
                      DesignTokens.radiusMedium,
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: colorScheme.onErrorContainer),
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),
              ],

              // 1. Grantee Type Choice
              Text(
                context.l10n.mobileTargetGranteeType,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: DesignTokens.space8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: Text(context.l10n.mobilePractitioner),
                      ),
                      selected: _granteeType == 'practitioner',
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _granteeType = 'practitioner';
                            _granteeIdController.clear();
                            _selectedGranteeName = null;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: DesignTokens.space12),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: Text(context.l10n.mobileInstitutionFacility),
                      ),
                      selected: _granteeType == 'organization',
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _granteeType = 'organization';
                            _granteeIdController.clear();
                            _selectedGranteeName = null;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Searchable Grantee Selection Field
              FormField<String>(
                key: ValueKey('grantee-${_granteeIdController.text}'),
                initialValue: _granteeIdController.text,
                validator: (_) {
                  if (_granteeIdController.text.trim().isEmpty) {
                    return context.l10n.invalidGrantee;
                  }
                  return null;
                },
                builder: (field) => InkWell(
                  onTap: _showGranteeSearchModal,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusLarge),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: _granteeType == 'practitioner'
                          ? context.l10n.mobileSelectDoctorPractitioner
                          : context.l10n.mobileSelectFacilityInstitution,
                      errorText: field.errorText,
                      prefixIcon: Icon(
                        _granteeType == 'practitioner'
                            ? Icons.badge_outlined
                            : Icons.business_outlined,
                      ),
                      suffixIcon: const Icon(Icons.search_rounded),
                    ),
                    child: Text(
                      _selectedGranteeName ??
                          (_granteeType == 'practitioner'
                              ? context.l10n.mobileSelectDoctorPractitioner
                              : context.l10n.mobileSelectFacilityInstitution),
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: _selectedGranteeName != null
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: _selectedGranteeName != null
                            ? colorScheme.onSurface
                            : colorScheme.outline,
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Clinical Data Scope
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _dataType,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileClinicalDataScope,
                  prefixIcon: const Icon(Icons.folder_special_outlined),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(context.l10n.mobileAllClinicalRecords),
                  ),
                  DropdownMenuItem(
                    value: 'vitals',
                    child: Text(context.l10n.mobileVitalSignsTelemetry),
                  ),
                  DropdownMenuItem(
                    value: 'allergies',
                    child: Text(context.l10n.mobileAllergiesIntolerances),
                  ),
                  DropdownMenuItem(
                    value: 'conditions',
                    child: Text(context.l10n.mobileDiagnosesActiveConditions),
                  ),
                  DropdownMenuItem(
                    value: 'medications',
                    child: Text(context.l10n.mobileMedications),
                  ),
                  DropdownMenuItem(
                    value: 'labs',
                    child: Text(context.l10n.mobileLaboratoryDiagnosticReports),
                  ),
                  DropdownMenuItem(
                    value: 'documents',
                    child: Text(context.l10n.mobileClinicalAttachments),
                  ),
                  DropdownMenuItem(
                    value: 'mental_health',
                    child: Text(context.l10n.mobileMentalHealthScreening),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _dataType = val);
                },
              ),
              const SizedBox(height: 18),

              // 3b. Access Type (Read vs Write)
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _accessType,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileAccessType,
                  prefixIcon: const Icon(Icons.lock_open_outlined),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'read',
                    child: Text(context.l10n.mobileReadOnlyViewRecords),
                  ),
                  DropdownMenuItem(
                    value: 'write',
                    child: Text(context.l10n.mobileWriteSubmitClinicRecords),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _accessType = val);
                },
              ),
              const SizedBox(height: 18),

              // 4. Authorized Purpose
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _purpose,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileAuthorizedPurpose,
                  prefixIcon: const Icon(Icons.verified_outlined),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'treatment',
                    child: Text(context.l10n.mobileMedicalTreatment),
                  ),
                  DropdownMenuItem(
                    value: 'care_coordination',
                    child: Text(context.l10n.mobileCareTeamCoordination),
                  ),
                  DropdownMenuItem(
                    value: 'ai_recommendation',
                    child: Text(context.l10n.mobileAiDiagnosticRecommendation),
                  ),
                  DropdownMenuItem(
                    value: 'emergency_access',
                    child: Text(context.l10n.mobileEmergencyAccess),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _purpose = val);
                },
              ),
              const SizedBox(height: 18),

              // 5. Expiry Date Picker
              Wrap(
                spacing: DesignTokens.space8,
                children: [
                  ActionChip(
                    label: Text(context.l10n.consentDurationSevenDays),
                    onPressed: () {
                      setState(() {
                        _periodEnd = DateTime.now().add(
                          const Duration(days: 7),
                        );
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: DesignTokens.space8),
              InkWell(
                onTap: _selectExpiryDate,
                borderRadius: BorderRadius.circular(DesignTokens.radiusLarge),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: context.l10n.mobileConsentExpiryDate,
                    prefixIcon: const Icon(Icons.calendar_month_rounded),
                    suffixIcon: const Icon(Icons.edit_calendar_rounded),
                  ),
                  child: Text(
                    DisplayFormats.pakistanDayHeader(
                      _periodEnd,
                      Localizations.localeOf(context).languageCode,
                    ),
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 6. Optional Notes
              AppTextField(
                controller: _notesController,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText:
                      context.l10n.mobileConsentAuthorizationNotesOptional,
                  hintText: context
                      .l10n
                      .mobileEGConsentGrantedForOngoingCardiologyConsultation,
                  prefixIcon: const Icon(Icons.note_alt_outlined),
                ),
              ),
              const SizedBox(height: DesignTokens.space24),

              // Submit Button
              ElevatedButton(
                onPressed: isLoading ? null : _submitGrant,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(
                        context.l10n.mobileAuthorizeGrantConsent,
                        style: const TextStyle(
                          fontSize: DesignTokens.bodySize,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
