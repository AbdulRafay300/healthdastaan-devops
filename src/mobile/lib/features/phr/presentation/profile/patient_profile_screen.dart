import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/presentation/cnic_reveal.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';

/// Screen rendering authenticated patient demographics, blood type, phone, and national identity credentials.
class PatientProfileScreen extends ConsumerStatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  ConsumerState<PatientProfileScreen> createState() =>
      _PatientProfileScreenState();
}

class _PatientProfileScreenState extends ConsumerState<PatientProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _givenNameController = TextEditingController();
  final _familyNameController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedBloodType = 'Unknown';
  String _selectedGender = 'female';
  String? _cnicDisplayValue;
  bool _isEditing = false;
  bool _serverLocked = false;
  String? _errorMessage;

  static const List<String> _bloodTypeOptions = [
    'Unknown',
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  @override
  void dispose() {
    _givenNameController.dispose();
    _familyNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _populateFields(PatientProfileModel profile) {
    final authState = ref.read(authControllerProvider);
    final userCnic = authState is Authenticated
        ? authState.user.formattedCnic
        : null;

    if (_cnicDisplayValue == null || _cnicDisplayValue!.isEmpty) {
      if (userCnic != null && userCnic.isNotEmpty) {
        _cnicDisplayValue = userCnic;
      } else {
        final cnicItem = profile.identifiers
            .where((id) => id.isCnic)
            .firstOrNull;
        if (cnicItem != null &&
            cnicItem.displayValue.isNotEmpty &&
            !cnicItem.displayValue.startsWith('v1:')) {
          _cnicDisplayValue = cnicItem.displayValue;
        }
      }
    }

    if (!_isEditing) {
      _givenNameController.text = profile.givenName ?? '';
      _familyNameController.text = profile.familyName ?? '';
      _selectedGender = profile.gender ?? 'female';

      if (authState is Authenticated && authState.user.phoneNumber != null) {
        _phoneController.text = DisplayFormats.phone(
          authState.user.phoneNumber!,
        );
      }

      if (profile.bloodType != null &&
          profile.bloodType!.isNotEmpty &&
          _bloodTypeOptions.contains(profile.bloodType)) {
        _selectedBloodType = profile.bloodType!;
      } else {
        _selectedBloodType = 'Unknown';
      }
    }
  }

  Future<void> _handleSaveProfile() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final profile = ref.read(patientProfileControllerProvider).value;
    if (profile != null) {
      final currentGiven = profile.givenName ?? '';
      final currentFamily = profile.familyName ?? '';
      final currentBlood =
          (profile.bloodType != null && profile.bloodType!.isNotEmpty)
          ? profile.bloodType!
          : 'Unknown';
      final currentGender = profile.gender ?? 'female';

      final newGiven = _givenNameController.text.trim();
      final newFamily = _familyNameController.text.trim();
      final newBlood = _selectedBloodType;
      final newGender = _selectedGender;

      if (newGiven == currentGiven &&
          newFamily == currentFamily &&
          newBlood == currentBlood &&
          newGender == currentGender) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(context)['info'],
            behavior: SnackBarBehavior.floating,
            content: Text(context.l10n.mobileNoChangesDetectedInDemographics),
          ),
        );
        return;
      }
    }

    try {
      await ref
          .read(patientProfileControllerProvider.notifier)
          .updateDemographics(
            givenName: _givenNameController.text.trim(),
            familyName: _familyNameController.text.trim(),
            bloodType: _selectedBloodType == 'Unknown'
                ? null
                : _selectedBloodType,
            gender: _selectedGender,
          );
      final failure = ref.read(patientProfileControllerProvider).error;
      if (failure != null) throw ErrorMapper.fromObject(failure);
      await ref.read(authControllerProvider.notifier).refreshProfile();

      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(context)['success'],
            behavior: SnackBarBehavior.floating,
            content: Text(context.l10n.mobilePatientProfileUpdatedSuccessfully),
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          if (e.errorCode == 'FIELD_LOCKED') _serverLocked = true;
          _errorMessage = localizedError(context, e);
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(patientProfileControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final userCnic = authState is Authenticated
        ? authState.user.formattedCnic
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobilePatientDemographics),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(110, 48),
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.space12,
              ),
            ),
            icon: Icon(
              _isEditing ? Icons.close_rounded : Icons.edit_outlined,
              size: 18,
            ),
            label: Text(
              _isEditing
                  ? context.l10n.mobileCancel
                  : context.l10n.mobileEditProfile,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                _errorMessage = null;
              });
            },
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(patientProfileControllerProvider.notifier).refresh(),
        child: profileAsync.when(
          loading: () => const ClinicalListShimmer(itemCount: 3),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(DesignTokens.space20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () => ref
                    .read(patientProfileControllerProvider.notifier)
                    .refresh(),
              ),
            ],
          ),
          data: (profile) {
            final identityLocked =
                _serverLocked ||
                profile.identifiers.any(
                  (identifier) => identifier.verifiedStatus == 'verified',
                );
            _populateFields(profile);

            final displayVal = DisplayFormats.cnic(
              _cnicDisplayValue ?? userCnic ?? '',
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(DesignTokens.space20),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Avatar & Hero Banner
                    AppCard(
                      telemetryState: ClinicalTelemetryState.cleared,
                      padding: const EdgeInsets.all(DesignTokens.space20),
                      child: Row(
                        children: [
                          ClinicalAvatarImage(
                            initials: profile.initials,
                            size: 60,
                          ),
                          const SizedBox(width: DesignTokens.space16),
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
                                const SizedBox(height: DesignTokens.space4),
                                Text(
                                  context.l10n.profileFhirReference(profile.id),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                AppStatusBadge(
                                  label:
                                      '${context.l10n.bloodTypeLabel}: ${profile.bloodType ?? context.l10n.unrecordedBloodType}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space20),

                    // Error Alert Banner
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(DesignTokens.space12),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(
                            alpha: 0.7,
                          ),
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusMedium,
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: DesignTokens.space16),
                    ],

                    if (identityLocked)
                      ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: Text(context.l10n.c1Locked),
                        subtitle: Text(context.l10n.c1RequestChange),
                        onTap: () => context.push('/profile/change-requests'),
                      ),
                    // Demographics Form Card
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.mobileClinicalDemographics,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space16),

                          // First Name
                          AppTextField(
                            controller: _givenNameController,
                            enabled: _isEditing && !identityLocked,
                            decoration: InputDecoration(
                              labelText: context.l10n.mobileFirstNameRequired,
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return context.l10n.mobileFirstNameIsRequired;
                              }
                              return AuthValidator.validateName(
                                v,
                                label: context.l10n.mobileFirstName,
                              );
                            },
                          ),
                          const SizedBox(height: 14),

                          // Last Name
                          AppTextField(
                            controller: _familyNameController,
                            enabled: _isEditing && !identityLocked,
                            decoration: InputDecoration(
                              labelText: context.l10n.mobileLastNameRequired,
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return context.l10n.mobileLastNameIsRequired;
                              }
                              return AuthValidator.validateName(
                                v,
                                label: context.l10n.mobileLastName,
                              );
                            },
                          ),
                          const SizedBox(height: 14),

                          // Mobile Phone Number (Read-only)
                          AppTextField(
                            controller: _phoneController,
                            enabled: false,
                            decoration: InputDecoration(
                              labelText: context.l10n.mobileMobilePhoneNumber,
                              helperText: context
                                  .l10n
                                  .mobileMobileNumberIsTiedToYourAccountLoginAndCannotBeAlteredFromDemographicRecords,
                              prefixIcon: const Icon(
                                Icons.phone_android_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Gender & Blood Type
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _selectedGender,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.mobileGender,
                                    prefixIcon: const Icon(
                                      Icons.transgender_rounded,
                                    ),
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: 'male',
                                      child: Text(context.l10n.mobileMale),
                                    ),
                                    DropdownMenuItem(
                                      value: 'female',
                                      child: Text(context.l10n.mobileFemale),
                                    ),
                                    DropdownMenuItem(
                                      value: 'other',
                                      child: Text(context.l10n.mobileOther),
                                    ),
                                  ],
                                  onChanged: _isEditing && !identityLocked
                                      ? (val) => setState(
                                          () => _selectedGender = val!,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _selectedBloodType,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.bloodTypeLabel,
                                    prefixIcon: const Icon(
                                      Icons.invert_colors_rounded,
                                    ),
                                  ),
                                  items: _bloodTypeOptions
                                      .map(
                                        (b) => DropdownMenuItem(
                                          value: b,
                                          child: Text(b),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _isEditing
                                      ? (val) => setState(
                                          () => _selectedBloodType = val!,
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space20),

                    // National Identity Credential Card (Read-Only Permanent CNIC)
                    AppCard(
                      telemetryState: ClinicalTelemetryState.monitoring,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  context.l10n.mobileNationalIdentifiersCnic,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (displayVal.isNotEmpty &&
                                  displayVal != 'XXXXX-XXXXXXX-X')
                                AppStatusBadge(
                                  label: context.l10n.mobileCnicVerified,
                                ),
                            ],
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          Container(
                            padding: const EdgeInsets.all(DesignTokens.space8),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(
                                DesignTokens.radiusMedium,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.badge_rounded,
                                  color: vitality.brandEmerald,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.l10n.mobilePakistaniCnic,
                                        style: textTheme.labelSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        displayVal,
                                        textDirection: TextDirection.ltr,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (canRevealCnic &&
                                    displayVal.isNotEmpty &&
                                    displayVal != 'XXXXX-XXXXXXX-X')
                                  TextButton.icon(
                                    onPressed: () => showDialog<void>(
                                      context: context,
                                      builder: (_) => CnicRevealDialog(
                                        masked: displayVal,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.visibility_outlined,
                                      size: 18,
                                    ),
                                    label: Text(context.l10n.c1RevealCnic),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: DesignTokens.space24),
                      AppPrimaryButton(
                        onPressed: _handleSaveProfile,
                        label: context.l10n.mobileSaveProfileChanges,
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
