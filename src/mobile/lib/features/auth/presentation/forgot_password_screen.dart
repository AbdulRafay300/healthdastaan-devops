import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Screen allowing patients and practitioners to request a password reset OTP code.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialIdentifier});

  final String? initialIdentifier;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _identifierController;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _identifierController = TextEditingController(
      text: widget.initialIdentifier ?? '',
    );
  }

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  bool get _isPhoneIdentifier {
    final text = _identifierController.text.trim();
    if (text.isEmpty) return false;
    return text.startsWith('+') || RegExp(r'^[0-9]+$').hasMatch(text);
  }

  Future<void> _handleRequestReset() async {
    setState(() => _errorMessage = null);
    ref.read(authControllerProvider.notifier).clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final raw = _identifierController.text.trim();
    final identifier = AuthValidator.normalizeIdentifier(raw);

    try {
      final userId = await ref
          .read(authControllerProvider.notifier)
          .forgotPassword(identifier: identifier);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(context)['success'],
            behavior: SnackBarBehavior.floating,
            content: Text(
              context
                  .l10n
                  .mobileIfThisAccountCanBeRecoveredAVerificationCodeWillArriveThroughItsVerifiedContact,
            ),
          ),
        );

        await context.push(
          Uri(
            path: '/auth/reset-password',
            queryParameters: {
              'userId': userId,
              'identifier': identifier,
            },
          ).toString(),
        );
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

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileResetAccountPassword),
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
                                Icons.lock_reset_rounded,
                                size: 36,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space16),
                        Text(
                          context.l10n.mobileForgotPassword,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context
                              .l10n
                              .mobileEnterYourRegisteredEmailAddressOrMobileNumberWeWillSendYouA6DigitVerificationCode,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.outline,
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

                        // Identifier field
                        AppTextField(
                          controller: _identifierController,
                          autocorrect: false,
                          enableSuggestions: false,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: context.l10n.mobileEmailPhoneOrCnic,
                            hintText: context.l10n.identifierExample(
                              '\u2066patient@example.com\u2069',
                              '\u2066+923001234567\u2069',
                            ),
                            prefixIcon: Icon(
                              _isPhoneIdentifier
                                  ? Icons.phone_android_rounded
                                  : Icons.alternate_email_rounded,
                              color: vitality.brandCyan,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return context.l10n.requiredIdentifier;
                            }
                            final trimmed = value.trim();
                            if (!AuthValidator.isValidIdentifier(trimmed)) {
                              return context.l10n.invalidIdentifier;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: DesignTokens.space24),

                        ElevatedButton(
                          onPressed: isLoading ? null : _handleRequestReset,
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
                                  context.l10n.mobileSendVerificationCode,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space20),
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: Text(context.l10n.mobileBackToLogin),
                      onPressed: () => context.pop(),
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
