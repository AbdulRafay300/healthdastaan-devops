import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Screen for entering 6-digit reset OTP code and setting a new secure password.
/// Features 6 separate PIN boxes, clipboard auto-paste, and clean email/phone display.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.userId,
    this.identifier,
  });

  final String? userId;
  final String? identifier;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final String _internalUserId;

  final _otpController = TextEditingController();

  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _errorMessage;
  int _resendSeconds = 0;
  bool _isResending = false;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _internalUserId = widget.userId ?? widget.identifier ?? '';
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String get _otpCode => _otpController.text;

  String get _displayIdentifier {
    final raw = widget.identifier?.trim();
    final digits = raw?.replaceAll('-', '');
    if (digits != null && AuthValidator.isValidCnic(digits)) {
      return DisplayFormats.cnic(digits);
    }
    if (raw != null && raw.isNotEmpty) {
      if (raw.contains('@')) return DisplayFormats.email(raw);
      if (raw.startsWith('+') || RegExp(r'^\d+$').hasMatch(raw)) {
        return DisplayFormats.phone(raw);
      }
    }
    return '—';
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _handleResendCode() async {
    final id = widget.identifier?.trim() ?? '';
    if (id.isEmpty || _isResending || _resendSeconds > 0) return;
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).forgotPassword(identifier: id);
      if (mounted) {
        _startResendCooldown();
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  PasswordValidationResult get _pwValidation =>
      AuthValidator.validatePassword(_newPasswordController.text);

  Future<void> _handleReset() async {
    setState(() => _errorMessage = null);
    ref.read(authControllerProvider.notifier).clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final code = _otpCode;
    if (!AuthValidator.isValidOtp(code)) {
      setState(() {
        _errorMessage = context.l10n.requiredResetCode;
      });
      return;
    }

    if (!_pwValidation.isValid) {
      setState(() {
        _errorMessage = context.l10n.passwordCriteria;
      });
      return;
    }

    try {
      await ref
          .read(authControllerProvider.notifier)
          .resetPassword(
            userId: _internalUserId.trim(),
            identifier: widget.identifier,
            code: code,
            newPassword: _newPasswordController.text,
          );

      if (mounted) {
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
                    context
                        .l10n
                        .mobilePasswordResetSuccessfullyPleaseLogInWithYourNewCredentials,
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
        context.go('/auth/login');
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = localizedError(context, e));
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
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;
    final pwResult = _pwValidation;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileNewPassword),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.space24,
            vertical: DesignTokens.space20,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClinicalCard(
                    telemetryState: _errorMessage != null
                        ? ClinicalTelemetryState.attention
                        : ClinicalTelemetryState.monitoring,
                    padding: const EdgeInsets.all(DesignTokens.space24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              gradient: vitality.brandGradient,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.password_rounded,
                                size: 36,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space16),
                        Text(
                          context.l10n.mobileSetNewPassword,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.l10n.mobileEnterThe6DigitResetCodeSentTo,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: DesignTokens.space4),
                        Text(
                          _displayIdentifier,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: vitality.brandPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: DesignTokens.space20),

                        // Error Banner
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
                              border: Border.all(
                                color: colorScheme.error.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  color: colorScheme.error,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onErrorContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],

                        AppOtpInput(
                          controller: _otpController,
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: DesignTokens.space16),
                        AppTextField(
                          controller: _newPasswordController,
                          password: true,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: context.l10n.mobileNewPasswordRequired,
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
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
                        const SizedBox(height: DesignTokens.space8),

                        // Password Strength Bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusSmall,
                          ),
                          child: LinearProgressIndicator(
                            value: pwResult.score,
                            semanticsLabel: context.l10n.passwordStrengthLabel,
                            minHeight: 6,
                            backgroundColor:
                                colorScheme.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              pwResult.score <= 0.4
                                  ? DesignTokens.paletteOf(context)['danger']!
                                  : pwResult.score <= 0.8
                                  ? DesignTokens.paletteOf(context)['warning']!
                                  : DesignTokens.paletteOf(context)['success']!,
                            ),
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space16),

                        // Confirm Password
                        AppTextField(
                          controller: _confirmPasswordController,
                          password: true,
                          decoration: InputDecoration(
                            labelText:
                                context.l10n.mobileConfirmPasswordRequired,
                            prefixIcon: const Icon(Icons.lock_clock_outlined),
                          ),
                          validator: (val) {
                            if (val != _newPasswordController.text) {
                              return context.l10n.passwordMismatch;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: DesignTokens.space24),

                        ElevatedButton(
                          onPressed: isLoading ? null : _handleReset,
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
                                  context.l10n.mobileUpdatePassword,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                        if ((widget.identifier ?? '').trim().isNotEmpty) ...[
                          const SizedBox(height: DesignTokens.space8),
                          TextButton(
                            onPressed:
                                !isLoading && !_isResending && _resendSeconds == 0
                                    ? _handleResendCode
                                    : null,
                            child: Text(
                              _resendSeconds > 0
                                  ? context.l10n.otpResendCountdown(_resendSeconds)
                                  : context.l10n.otpResend,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space20),
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: Text(context.l10n.mobileBackToLogin),
                      onPressed: () => context.go('/auth/login'),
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
