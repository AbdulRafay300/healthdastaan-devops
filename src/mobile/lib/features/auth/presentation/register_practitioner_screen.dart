import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/pakistani_phone_input_formatter.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/presentation/practitioner_reference_fields.dart';

/// Healthcare Practitioner Registration Screen with 3-step progressive wizard structure.
class RegisterPractitionerScreen extends ConsumerStatefulWidget {
  const RegisterPractitionerScreen({super.key});

  @override
  ConsumerState<RegisterPractitionerScreen> createState() =>
      _RegisterPractitionerScreenState();
}

class _RegisterPractitionerScreenState
    extends ConsumerState<RegisterPractitionerScreen> {
  final _formKey = GlobalKey<FormState>();

  int _currentStep =
      0; // 0: Medical License, 1: Personal & Bio, 2: Security & Terms

  final _regNumController = TextEditingController();
  String _selectedCategory = 'general_physician';
  String? _referenceCategory;
  String? _referenceQualification;
  String? _referenceSpecialization;
  DateTime? _birthDate;
  final _qualificationYear = TextEditingController();
  String _registrationAuthority = 'PMDC';
  String _registrationCountry = 'PK';

  final _givenNameController = TextEditingController();
  final _familyNameController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _bioController = TextEditingController();
  final String _selectedGender = 'male';

  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _acceptedTerms = false;

  String? _errorMessage;
  final _serverFields = <String, String>{};
  bool _duplicate = false;

  void _registrationError(AppException error) {
    final field = switch (error.errorCode) {
      'PHONE_ALREADY_REGISTERED' => 'phone',
      'EMAIL_ALREADY_REGISTERED' => 'email',
      'NATIONAL_ID_ALREADY_REGISTERED' => 'nationalId',
      _ => null,
    };
    setState(() {
      if (field != null) {
        _duplicate = true;
        _serverFields[field] = error.errorCode;
        _currentStep = 1;
      } else if (error is ApiException && error.details is List) {
        for (final item
            in (error.details as List).whereType<Map<String, Object?>>()) {
          final name = item['field'];
          final code = item['errorCode'];
          if (name is String && code is String) _serverFields[name] = code;
        }
        if (_serverFields.keys.any(
          (name) => ['phone', 'email', 'nationalId', 'cnic'].contains(name),
        )) {
          _currentStep = 1;
        }
        _errorMessage = localizedError(context, error);
      } else {
        _errorMessage = localizedError(context, error);
      }
    });
  }

  String? _fieldError(String field) {
    final code = _serverFields[field];
    return code == null ? null : localizedErrorCode(context, code);
  }

  @override
  void dispose() {
    _regNumController.dispose();
    _givenNameController.dispose();
    _familyNameController.dispose();
    _qualificationController.dispose();
    _qualificationYear.dispose();
    _bioController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  PasswordValidationResult get _pwValidation =>
      AuthValidator.validatePassword(_passwordController.text);

  void _validateStepAndProceed() {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_currentStep == 0) {
      final references = ref.read(practitionerReferencesProvider).asData?.value;
      if ((references?.categories.isNotEmpty ?? false) &&
          _referenceCategory == null) {
        setState(
          () => _errorMessage = localizedErrorCode(
            context,
            'PRACTITIONER_REFERENCE_UNAVAILABLE',
          ),
        );
        return;
      }
      if (_regNumController.text.trim().isEmpty) {
        setState(
          () => _errorMessage = context.l10n.requiredCouncilNumber,
        );
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (_referenceCategory != null &&
          (_referenceQualification == null ||
              _referenceSpecialization == null ||
              (_referenceQualification!.toUpperCase() == 'OTHER' &&
                  _qualificationController.text.trim().isEmpty))) {
        setState(
          () => _errorMessage = localizedErrorCode(
            context,
            'PRACTITIONER_QUALIFICATION_MISMATCH',
          ),
        );
        return;
      }
      if (_givenNameController.text.trim().isEmpty ||
          _familyNameController.text.trim().isEmpty) {
        setState(
          () => _errorMessage = context.l10n.requiredName,
        );
        return;
      }
      setState(() => _currentStep = 2);
    }
  }

  Future<void> _handleRegister() async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_acceptedTerms) {
      setState(() {
        _errorMessage = context.l10n.agreeCredentialTerms;
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = context.l10n.passwordMismatchSentence;
      });
      return;
    }

    if (!_pwValidation.isValid) {
      setState(() {
        _errorMessage = context.l10n.passwordCriteria;
      });
      return;
    }

    final rawEmail = _emailController.text.trim();
    final rawPhone = _phoneController.text.trim();

    if (rawEmail.isEmpty || rawPhone.isEmpty) {
      setState(() {
        _errorMessage = context.l10n.c1ContactRequired;
      });
      return;
    }

    final normalizedPhone = RefinementValidation.phone(rawPhone);

    try {
      await ref
          .read(authControllerProvider.notifier)
          .registerPractitioner(
            password: _passwordController.text,
            registrationNumber: _regNumController.text.trim(),
            category: _referenceCategory ?? _selectedCategory,
            categoryReferenceCode: _referenceCategory,
            qualificationCodes: [
              ?_referenceQualification,
            ],
            specializationCodes: [
              ?_referenceSpecialization,
            ],
            otherQualificationText:
                _referenceQualification?.toUpperCase() == 'OTHER'
                ? _qualificationController.text.trim()
                : null,
            qualificationYear: _referenceCategory == null
                ? null
                : int.tryParse(_qualificationYear.text.trim()),
            dateOfBirth: _birthDate?.toIso8601String().split('T').first,
            givenName: _givenNameController.text.trim(),
            familyName: _familyNameController.text.trim(),
            registrationAuthority: _registrationAuthority,
            registrationCountry: _registrationCountry,
            qualification: _qualificationController.text.trim(),
            bio: _bioController.text.trim(),
            email: RefinementValidation.email(rawEmail),
            phone: normalizedPhone,
            gender: _selectedGender,
            acceptedTerms: _acceptedTerms,
          );

      if (mounted) await context.push('/auth/verify-otp');
    } on AppException catch (e) {
      if (mounted) {
        _registrationError(e);
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _errorMessage = localizedError(context, e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authControllerProvider);
    final referencesAsync = ref.watch(practitionerReferencesProvider);
    final references = referencesAsync.asData?.value;
    final isLoading = authState is AuthLoading;
    final pwResult = _pwValidation;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobilePractitionerRegistration),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.space20,
            vertical: DesignTokens.space20,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: DesignTokens.space8,
                      ),
                      child: AppAssets.logoWidget(
                        isDark: isDark,
                        height: 44,
                      ),
                    ),
                  ),

                  // Step Progress Bar
                  ClinicalCard(
                    padding: const EdgeInsets.all(DesignTokens.space12),
                    child: Wrap(
                      spacing: DesignTokens.space16,
                      runSpacing: DesignTokens.space8,
                      children: [
                        _StepIndicator(
                          stepNumber: 1,
                          title: context.l10n.mobileLicense,
                          isActive: _currentStep >= 0,
                          isCurrent: _currentStep == 0,
                        ),
                        _StepIndicator(
                          stepNumber: 2,
                          title: context.l10n.mobileProfile,
                          isActive: _currentStep >= 1,
                          isCurrent: _currentStep == 1,
                        ),
                        _StepIndicator(
                          stepNumber: 3,
                          title: context.l10n.mobileSecurity,
                          isActive: _currentStep >= 2,
                          isCurrent: _currentStep == 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space16),

                  ClinicalCard(
                    telemetryState: _errorMessage != null
                        ? ClinicalTelemetryState.attention
                        : ClinicalTelemetryState.cleared,
                    padding: const EdgeInsets.all(DesignTokens.space20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Error Alert Banner
                        if (_duplicate)
                          Wrap(
                            children: [
                              TextButton(
                                onPressed: () => context.go('/auth/login'),
                                child: Text(context.l10n.mobileSignIn),
                              ),
                              TextButton(
                                onPressed: () =>
                                    context.push('/auth/forgot-password'),
                                child: Text(context.l10n.mobileForgotPassword),
                              ),
                            ],
                          ),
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

                        // STEP 0: License & Specialty Credentials
                        if (_currentStep == 0) ...[
                          Text(
                            context.l10n.mobileMedicalLicenseSpecialty,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _regNumController,
                            onChanged: (_) => setState(() {
                              _serverFields.remove('registrationNumber');
                            }),
                            validator: (value) =>
                                _registrationAuthority.toUpperCase() ==
                                        'PMDC' &&
                                    !RefinementValidation.pmdc(value)
                                ? localizedErrorCode(
                                    context,
                                    'PMDC_NUMBER_INVALID',
                                  )
                                : null,
                            decoration: InputDecoration(
                              errorText: _fieldError('registrationNumber'),
                              labelText: context
                                  .l10n
                                  .mobileCouncilRegistrationNumberRequired,
                              hintText: l10n.c1PmdcHint,
                              prefixIcon: Icon(
                                Icons.badge_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          if (references != null &&
                              references.categories.isNotEmpty)
                            ReferencePicker(
                              label: l10n.mobileCategory,
                              options: PractitionerReferences.options(
                                references.categories,
                              ),
                              value: _referenceCategory,
                              error: _fieldError('categoryReferenceCode'),
                              onChanged: (code) => setState(() {
                                _referenceCategory = code;
                                _referenceQualification = null;
                                _referenceSpecialization = null;
                              }),
                            )
                          else
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: _selectedCategory,
                              decoration: InputDecoration(
                                labelText: context
                                    .l10n
                                    .mobilePractitionerSpecialtyRequired,
                                prefixIcon: Icon(
                                  Icons.category_rounded,
                                  color: vitality.brandCyan,
                                ),
                              ),
                              items: AuthValidator
                                  .practitionerCategories
                                  .entries
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e.key,
                                      child: Text(e.value),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedCategory = val);
                                }
                              },
                            ),
                          const SizedBox(height: DesignTokens.space12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                initialValue: _registrationAuthority,
                                decoration: InputDecoration(
                                  labelText: context.l10n.mobileAuthority,
                                  prefixIcon: Icon(
                                    Icons.account_balance_rounded,
                                    color: vitality.brandCyan,
                                  ),
                                ),
                                onChanged: (val) =>
                                    _registrationAuthority = val,
                              ),
                              const SizedBox(height: DesignTokens.space12),
                              DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _registrationCountry,
                                decoration: InputDecoration(
                                  labelText: context.l10n.mobileCountry,
                                  prefixIcon: Icon(
                                    Icons.flag_rounded,
                                    color: vitality.brandCyan,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'PK',
                                    child: Text(context.l10n.mobilePakistan),
                                  ),
                                  DropdownMenuItem(
                                    value: 'AE',
                                    child: Text(context.l10n.mobileUae),
                                  ),
                                  DropdownMenuItem(
                                    value: 'SA',
                                    child: Text(
                                      context.l10n.mobileSaudiArabia,
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'GB',
                                    child: Text(context.l10n.mobileUk),
                                  ),
                                  DropdownMenuItem(
                                    value: 'US',
                                    child: Text(context.l10n.mobileUsa),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(
                                      () => _registrationCountry = val,
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: DesignTokens.space20),
                          ElevatedButton(
                            onPressed: _validateStepAndProceed,
                            child: Text(
                              context.l10n.mobileNextPractitionerProfile,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],

                        // STEP 1: Personal Profile & Qualifications
                        if (_currentStep == 1) ...[
                          Text(
                            context.l10n.mobilePersonalProfileQualifications,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _givenNameController,
                                  onChanged: (_) => setState(() {
                                    _serverFields.remove('givenName');
                                  }),
                                  validator: (value) =>
                                      !RefinementValidation.name(value)
                                      ? localizedErrorCode(
                                          context,
                                          'NAME_INVALID',
                                        )
                                      : null,
                                  decoration: InputDecoration(
                                    errorText: _fieldError('givenName'),
                                    labelText:
                                        context.l10n.mobileFirstNameRequired,
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                child: AppTextField(
                                  controller: _familyNameController,
                                  onChanged: (_) => setState(() {
                                    _serverFields.remove('familyName');
                                  }),
                                  validator: (value) =>
                                      !RefinementValidation.name(value)
                                      ? localizedErrorCode(
                                          context,
                                          'NAME_INVALID',
                                        )
                                      : null,
                                  decoration: InputDecoration(
                                    errorText: _fieldError('familyName'),
                                    labelText:
                                        context.l10n.mobileLastNameRequired,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          if (references != null &&
                              _referenceCategory != null) ...[
                            ReferencePicker(
                              label: l10n.mobilePersonalProfileQualifications,
                              options: references.compatible(
                                _referenceCategory,
                                qualification: true,
                              ),
                              value: _referenceQualification,
                              error: _fieldError('qualificationCodes'),
                              onChanged: (code) => setState(
                                () => _referenceQualification = code,
                              ),
                            ),
                            ReferencePicker(
                              label: l10n.c1Specialization,
                              options: references.compatible(
                                _referenceCategory,
                                qualification: false,
                              ),
                              value: _referenceSpecialization,
                              error: _fieldError('specializationCodes'),
                              onChanged: (code) => setState(
                                () => _referenceSpecialization = code,
                              ),
                            ),
                            ListTile(
                              title: Text(l10n.mobileDateOfBirthRequired),
                              subtitle: _birthDate == null
                                  ? null
                                  : Text(
                                      MaterialLocalizations.of(
                                        context,
                                      ).formatShortDate(_birthDate!),
                                    ),
                              trailing: const Icon(Icons.calendar_today),
                              onTap: () async {
                                final today = DateTime.now();
                                final date = await showDatePicker(
                                  context: context,
                                  firstDate: DateTime(
                                    today.year - 120,
                                    today.month,
                                    today.day,
                                  ),
                                  lastDate: today,
                                  initialDate:
                                      _birthDate ?? DateTime(today.year - 25),
                                );
                                if (mounted && date != null) {
                                  setState(() => _birthDate = date);
                                }
                              },
                            ),
                            AppTextField(
                              controller: _qualificationYear,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.c1Year,
                              ),
                              validator: (text) {
                                if (text == null || text.trim().isEmpty) {
                                  return null;
                                }
                                final year = int.tryParse(text.trim());
                                return year != null &&
                                        RefinementValidation.qualificationYear(
                                          year,
                                          _birthDate,
                                          DateTime.now().year,
                                        )
                                    ? null
                                    : localizedErrorCode(
                                        context,
                                        'QUALIFICATION_YEAR_INVALID',
                                      );
                              },
                            ),
                          ],
                          if (_referenceCategory == null ||
                              _referenceQualification?.toUpperCase() == 'OTHER')
                            AppTextField(
                              controller: _qualificationController,
                              decoration: InputDecoration(
                                labelText:
                                    context.l10n.mobileQualificationsOptional,
                                hintText:
                                    context.l10n.mobileEGMbbsFcpsCardiology,
                                prefixIcon: Icon(
                                  Icons.workspace_premium_rounded,
                                  color: vitality.brandCyan,
                                ),
                              ),
                            ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _bioController,
                            maxLines: 2,
                            maxLength: 300,
                            decoration: InputDecoration(
                              labelText: context.l10n.mobileClinicalBioOptional,
                              hintText: context
                                  .l10n
                                  .mobileBriefSummaryOfClinicalExpertise,
                              prefixIcon: const Icon(Icons.notes_rounded),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _currentStep = 0),
                                  child: Text(context.l10n.mobileBack),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: _validateStepAndProceed,
                                  child: Text(
                                    context.l10n.mobileNextAccountSecurity,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],

                        // STEP 2: Security Credentials & Terms
                        if (_currentStep == 2) ...[
                          Text(
                            context.l10n.mobileSecurityCredentialsTerms,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _phoneController,
                            inputFormatters: const [
                              PakistaniPhoneInputFormatter(),
                            ],
                            onChanged: (_) => setState(() {
                              _serverFields.remove('phone');
                            }),
                            validator: (value) =>
                                RefinementValidation.phone(value) == null
                                ? localizedErrorCode(
                                    context,
                                    'PHONE_NUMBER_INVALID',
                                  )
                                : null,
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              errorText: _fieldError('phone'),
                              labelText: context.l10n.mobileMobilePhone,
                              hintText: '0300-1234567',
                              prefixIcon: Icon(
                                Icons.phone_android_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _emailController,
                            onChanged: (_) => setState(() {
                              _serverFields.remove('email');
                            }),
                            validator: (value) =>
                                RefinementValidation.email(value) == null
                                ? localizedErrorCode(context, 'EMAIL_INVALID')
                                : null,
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              errorText: _fieldError('email'),
                              labelText: context.l10n.mobileEmailAddress,
                              hintText: 'doctor@example.com',
                              prefixIcon: Icon(
                                Icons.alternate_email_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _passwordController,
                            password: true,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: context.l10n.mobilePasswordRequired,
                              hintText: context
                                  .l10n
                                  .mobileEnterPasswordForYourAccount,
                              prefixIcon: Icon(
                                Icons.lock_outline_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                            validator: (value) =>
                                AuthValidator.validatePasswordField(
                                  value,
                                  requiredMessage:
                                      context.l10n.passwordRequiredHint,
                                  minimumMessage:
                                      context.l10n.passwordMinimumHint,
                                  complexityMessage:
                                      context.l10n.passwordComplexityHint,
                                ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              DesignTokens.radiusSmall,
                            ),
                            child: LinearProgressIndicator(
                              value: pwResult.score,
                              semanticsLabel:
                                  context.l10n.passwordStrengthLabel,
                              minHeight: 6,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                pwResult.score <= 0.4
                                    ? DesignTokens.paletteOf(context)['danger']!
                                    : pwResult.score <= 0.8
                                    ? DesignTokens.paletteOf(
                                        context,
                                      )['warning']!
                                    : DesignTokens.paletteOf(
                                        context,
                                      )['success']!,
                              ),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),

                          // Confirm Password Field
                          AppTextField(
                            controller: _confirmPasswordController,
                            password: true,
                            decoration: InputDecoration(
                              labelText:
                                  context.l10n.mobileConfirmPasswordRequired,
                              prefixIcon: Icon(
                                Icons.lock_clock_outlined,
                                color: vitality.brandCyan,
                              ),
                            ),
                            validator: (val) {
                              if (val != _passwordController.text) {
                                return context.l10n.passwordMismatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: DesignTokens.space12),

                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _acceptedTerms,
                            onChanged: (val) =>
                                setState(() => _acceptedTerms = val ?? false),
                            title: Text(
                              context
                                  .l10n
                                  .mobileICertifyThatMyMedicalRegistrationCredentialsAreActiveAndAccurateUnderPmdcRegulations,
                              style: textTheme.bodySmall,
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          const SizedBox(height: DesignTokens.space20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _currentStep = 1),
                                  child: Text(context.l10n.mobileBack),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _handleRegister,
                                  child: isLoading
                                      ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: colorScheme.onPrimary,
                                          ),
                                        )
                                      : Text(
                                          context
                                              .l10n
                                              .mobileSubmitDoctorCredentialing,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.stepNumber,
    required this.title,
    required this.isActive,
    required this.isCurrent,
  });

  final int stepNumber;
  final String title;
  final bool isActive;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;

    final color = isCurrent
        ? vitality.brandCyan
        : (isActive
              ? vitality.brandPrimary
              : colorScheme.outline.withValues(alpha: 0.5));

    final circleFg = colorScheme.onPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: color,
          child: Text(
            '$stepNumber',
            style: TextStyle(
              fontSize: DesignTokens.captionSize,
              color: circleFg,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: DesignTokens.captionSize,
            color: color,
            fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
