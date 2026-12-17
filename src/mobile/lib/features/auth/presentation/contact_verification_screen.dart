import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/pakistani_phone_input_formatter.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

class ContactVerificationScreen extends ConsumerWidget {
  const ContactVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.c1Contacts)),
      body: auth is Authenticated
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final channel in ['phone', 'email'])
                  _ContactChannel(
                    key: ValueKey(channel),
                    channel: channel,
                    verified: !auth.user.unverifiedChannels.contains(channel),
                  ),
              ],
            )
          : const SizedBox.shrink(),
    );
  }
}

class _ContactChannel extends ConsumerStatefulWidget {
  const _ContactChannel({
    required this.channel,
    required this.verified,
    super.key,
  });
  final String channel;
  final bool verified;

  @override
  ConsumerState<_ContactChannel> createState() => _ContactChannelState();
}

class _ContactChannelState extends ConsumerState<_ContactChannel> {
  final _value = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  Object? _error;
  String? _inputError;

  @override
  void dispose() {
    _value.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final value = _value.text.trim();
    final phone = widget.channel == 'phone';
    final validated = value.isEmpty
        ? null
        : phone
        ? AuthValidator.normalizePhone(value)
        : value.toLowerCase();
    if (!_sent &&
        value.isNotEmpty &&
        (validated == null ||
            (phone
                ? !RegExp(r'^\+923\d{9}$').hasMatch(validated)
                : !AuthValidator.isValidEmail(validated)))) {
      setState(
        () => _inputError = localizedErrorCode(
          context,
          phone ? 'PHONE_NUMBER_INVALID' : 'EMAIL_INVALID',
        ),
      );
      return;
    }
    if (_sent && !AuthValidator.isValidOtp(_code.text)) {
      setState(() => _inputError = context.l10n.otpIncomplete);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _inputError = null;
    });
    try {
      await ref
          .read(refinementApiProvider)
          .request(
            _sent ? '/auth/me/verify/confirm' : '/auth/me/verify/start',
            method: 'POST',
            body: {
              'channel': widget.channel,
              if (_sent) 'code': _code.text.trim(),
              if (!_sent && validated != null) 'newValue': validated,
            },
          );
      if (!mounted) return;
      if (_sent) {
        _code.clear();
        _value.clear();
        await ref.read(authControllerProvider.notifier).refreshProfile();
        if (!mounted) return;
        setState(() => _sent = false);
      } else {
        setState(() => _sent = true);
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phone = widget.channel == 'phone';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              phone ? l10n.c1VerifyPhone : l10n.c1VerifyEmail,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (widget.verified) Text(l10n.c1Verified),
            TextField(
              controller: _sent ? _code : _value,
              inputFormatters: !_sent && phone
                  ? const [PakistaniPhoneInputFormatter()]
                  : null,
              enabled: !_busy,
              keyboardType: _sent
                  ? TextInputType.number
                  : phone
                  ? TextInputType.phone
                  : TextInputType.emailAddress,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: _sent
                    ? l10n.otpVerify
                    : phone
                    ? l10n.c1NewPhone
                    : l10n.c1NewEmail,
                errorText: _inputError,
              ),
            ),
            if (_error case final error?)
              Semantics(
                liveRegion: true,
                child: Text(localizedError(context, error)),
              ),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_sent ? l10n.c1ConfirmCode : l10n.c1SendCode),
            ),
            if (_sent)
              TextButton(
                onPressed: _busy
                    ? null
                    : () {
                        _code.clear();
                        setState(() => _sent = false);
                      },
                child: Text(l10n.mobileCancel),
              ),
          ],
        ),
      ),
    );
  }
}
