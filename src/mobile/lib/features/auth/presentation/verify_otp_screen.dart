import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/data/auth_remote_data_source.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  const VerifyOtpScreen({super.key, this.userId, this.identifier});

  final String? userId;
  final String? identifier;

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _codes = {
    'phone': TextEditingController(),
    'email': TextEditingController(),
  };
  final _errors = <String, String>{};
  final _verified = <String>{};
  late final Map<String, String> _targets;
  late final List<String> _channels;
  late final String _challenge;
  Timer? _timer;
  String? _busy;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authControllerProvider);
    final pending = auth is AuthOtpRequired ? auth : null;
    final identifier = widget.identifier ?? pending?.identifier;
    _challenge = widget.userId ?? pending?.userId ?? identifier ?? '';
    _targets = {
      'phone': ?pending?.phone,
      'email': ?pending?.email,
    };
    if (_targets.isEmpty && identifier != null) {
      _targets[identifier.contains('@') ? 'email' : 'phone'] = identifier;
    }
    _channels = _targets.isEmpty ? ['phone', 'email'] : _targets.keys.toList();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_channels.every((c) => _remaining(c) == 0)) {
        _timer?.cancel();
        _timer = null;
        return;
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final code in _codes.values) {
      code.dispose();
    }
    super.dispose();
  }

  Future<void> _verify(String channel) async {
    if (_busy != null || _verified.contains(channel)) return;
    final code = _codes[channel]!;
    if (!AuthValidator.isValidOtp(code.text)) {
      setState(() => _errors[channel] = context.l10n.otpIncomplete);
      return;
    }
    if (_challenge.isEmpty) {
      setState(() => _errors[channel] = context.l10n.errorOtpInvalid);
      return;
    }
    setState(() {
      _busy = channel;
      _errors.remove(channel);
    });
    try {
      final auth = ref.read(authControllerProvider.notifier);
      final remaining = await auth.verifyOtp(
        userId: _challenge,
        code: code.text,
        channel: channel,
      );
      if (!mounted) return;
      code.clear();
      setState(() {
        _verified.add(channel);
        if (remaining != null) {
          _verified.addAll(
            _channels.where((name) => !remaining.contains(name)),
          );
        }
      });
      if (remaining == null || remaining.isEmpty) {
        final hasApplication = await auth.hasApplicationSession();
        if (mounted) {
          if (!hasApplication) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.c1AccountVerifiedSignIn)),
            );
          }
          context.go(
            hasApplication ? '/auth/awaiting-approval' : '/auth/login',
          );
        }
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _errors[channel] = localizedError(context, error));
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _resend(String channel) async {
    if (_busy != null || _remaining(channel) > 0) return;
    setState(() {
      _busy = channel;
      _errors.remove(channel);
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .resendOtp(
            userId: _challenge,
            identifier: _targets[channel],
            channel: channel,
          );
      if (mounted) {
        _codes[channel]!.clear();
        _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted) return;
          if (_channels.every((c) => _remaining(c) == 0)) {
            _timer?.cancel();
            _timer = null;
            return;
          }
          setState(() {});
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _errors[channel] = localizedError(context, error));
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  int _remaining(String channel) =>
      ref.read(otpTimingProvider).remainingFor(channel);

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(strings.otpPageTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppPageHeader(strings.otpPageHeading),
            for (final channel in _channels) ...[
              const SizedBox(height: 16),
              Text(
                channel == 'phone'
                    ? strings.c1VerifyPhone
                    : strings.c1VerifyEmail,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_targets[channel] case final target?
                  when target.trim().isNotEmpty) ...[
                const SizedBox(height: DesignTokens.space4),
                Text(
                  channel == 'phone'
                      ? DisplayFormats.phone(target)
                      : DisplayFormats.email(target),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (_verified.contains(channel))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.check_circle_outline,
                    color: DesignTokens.paletteOf(context)['success'],
                  ),
                  title: Text(strings.c1Verified),
                )
              else ...[
                const SizedBox(height: DesignTokens.space8),
                AppOtpInput(
                  key: ValueKey('otp-$channel'),
                  controller: _codes[channel]!,
                  enabled: _busy == null,
                  onSubmitted: (_) => unawaited(_verify(channel)),
                ),
                if (_errors[channel] case final message?) ...[
                  const SizedBox(height: DesignTokens.space8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: DesignTokens.paletteOf(context)['danger'],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: DesignTokens.space12),
                AppPrimaryButton(
                  label: strings.otpVerify,
                  onPressed: _busy == null ? () => _verify(channel) : null,
                  isLoading: _busy == channel,
                ),
                TextButton(
                  onPressed:
                      _busy == null &&
                          _remaining(channel) == 0 &&
                          _challenge.isNotEmpty
                      ? () => _resend(channel)
                      : null,
                  child: Text(
                    _remaining(channel) > 0
                        ? strings.otpResendCountdown(_remaining(channel))
                        : strings.otpResend,
                  ),
                ),
              ],
            ],
            TextButton(
              onPressed: _busy == null ? () => context.go('/auth/login') : null,
              child: Text(strings.otpBack),
            ),
          ],
        ),
      ),
    );
  }
}
