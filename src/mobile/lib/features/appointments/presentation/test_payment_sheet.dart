import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/presentation/appointment_labels.dart';

String paymentStatusLabel(BuildContext context, String? status) {
  final l10n = context.l10n;
  return switch (status) {
    'paid' => l10n.c1Paid,
    'failed' => l10n.c1Failed,
    'cancelled' => l10n.c1Cancelled,
    'refunded' => l10n.c1Refunded,
    'refund_pending' => l10n.c1RefundPending,
    'pay_at_clinic' => l10n.c1PayClinic,
    'pending' => l10n.c1Pending,
    _ => l10n.c1Unavailable,
  };
}

class TestPaymentSheet extends ConsumerStatefulWidget {
  const TestPaymentSheet({required this.appointment, super.key});

  final AppointmentModel appointment;

  @override
  ConsumerState<TestPaymentSheet> createState() => _TestPaymentSheetState();
}

class _TestPaymentSheetState extends ConsumerState<TestPaymentSheet> {
  String? _paymentId;
  String? _status;
  Object? _error;
  bool _busy = false;
  Timer? _ticker;

  Duration get _remaining =>
      widget.appointment.paymentHoldUntil?.difference(DateTime.now()) ??
      Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
      if (_remaining <= Duration.zero) _ticker?.cancel();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _simulate(String outcome) async {
    if (_busy || _remaining <= Duration.zero || _status != null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final api = ref.read(refinementApiProvider);
    try {
      final appointment = widget.appointment;
      if (_paymentId == null) {
        final checkout = await api.request(
          '/payments',
          method: 'POST',
          body: {
            'appointmentId': appointment.id,
            'idempotencyKey': appointment.id,
          },
        );
        if (!mounted) return;
        if (checkout is! Map || checkout['id'] is! String) {
          throw const FormatException('Invalid payment response');
        }
        _paymentId = checkout['id'] as String;
        if (checkout['status'] case final String status
            when status != 'pending') {
          setState(() => _status = status);
          return;
        }
      }
      final result = await api.request(
        '/payments/$_paymentId/test-result',
        method: 'POST',
        body: {'outcome': outcome},
      );
      if (result is! Map || result['status'] is! String) {
        throw const FormatException('Invalid payment result');
      }
      if (mounted) setState(() => _status = result['status'] as String);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final time = _remaining.inSeconds.clamp(0, 24 * 60 * 60);
    final minutes = (time ~/ 60).toString().padLeft(2, '0');
    final seconds = (time % 60).toString().padLeft(2, '0');
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.c1TestMode,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              formatConsultationFee(
                context,
                widget.appointment.feeAmount,
                currency: widget.appointment.feeCurrency,
              ),
            ),
            if (_status != null) ...[
              const SizedBox(height: DesignTokens.space12),
              Text(l10n.c1PaymentResult),
              const SizedBox(height: DesignTokens.space4),
              Semantics(
                liveRegion: true,
                child: Text(
                  paymentStatusLabel(context, _status),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space16),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/appointments');
                },
                child: Text(l10n.c1ViewAppointments),
              ),
              const SizedBox(height: DesignTokens.space8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.c1Done),
              ),
            ] else ...[
              if (_remaining > Duration.zero)
                Text('$minutes:$seconds', textDirection: TextDirection.ltr)
              else
                Text(l10n.c1Unavailable),
              for (final entry in {
                'success': l10n.c1SimulateSuccess,
                'failure': l10n.c1SimulateFailure,
                'cancel': l10n.c1SimulateCancel,
              }.entries)
                FilledButton(
                  onPressed: _busy || _remaining <= Duration.zero
                      ? null
                      : () => _simulate(entry.key),
                  child: Text(entry.value),
                ),
            ],
            if (_busy) const LinearProgressIndicator(),
            if (_error case final error?)
              Semantics(
                liveRegion: true,
                child: Text(localizedError(context, error)),
              ),
          ],
        ),
      ),
    );
  }
}
