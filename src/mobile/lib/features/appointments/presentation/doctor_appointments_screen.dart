import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/presentation/appointment_labels.dart';

/// UC-16, UC-17 & UC-18: Doctor "Appointments" list with Complete (after start) and Cancel.
class DoctorAppointmentsScreen extends ConsumerStatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  ConsumerState<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState
    extends ConsumerState<DoctorAppointmentsScreen> {
  String _statusFilter = 'all';

  Future<void> _confirmCancel(AppointmentModel appt) async {
    final l10n = context.l10n;
    final reason = await showAppConfirmDialog(
      context,
      title: l10n.appointmentsConfirmCancelTitle,
      consequence: l10n.appointmentsConfirmCancelDesc,
      action: l10n.appointmentsCancelAction,
      requiresReason: true,
      onConfirmed: (cancelReason) async {
        await ref
            .read(doctorAppointmentsControllerProvider.notifier)
            .cancelAppointment(appointmentId: appt.id, reason: cancelReason);
      },
    );
    if (reason != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.appointmentsCancelSuccess)));
    }
  }

  Future<void> _confirmComplete(AppointmentModel appt) async {
    final l10n = context.l10n;
    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CompleteAppointmentDialog(appointmentId: appt.id),
    );
    if (completed == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.doctorCompleteSuccess)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final apptsAsync = ref.watch(doctorAppointmentsControllerProvider);
    final now = DateTime.now().toUtc();

    final filterOptions = [
      ('all', l10n.doctorAppointmentsFilterAll),
      ('booked', l10n.doctorAppointmentsFilterBooked),
      ('fulfilled', l10n.doctorAppointmentsFilterFulfilled),
      ('cancelled', l10n.doctorAppointmentsFilterCancelled),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.doctorAppointmentsTitle)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space16,
              vertical: DesignTokens.space8,
            ),
            child: Row(
              children: [
                for (final option in filterOptions) ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: DesignTokens.touchTarget,
                    ),
                    child: ChoiceChip(
                      label: Text(option.$2),
                      selected: _statusFilter == option.$1,
                      onSelected: (_) =>
                          setState(() => _statusFilter = option.$1),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.space8),
                ],
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref
                  .read(doctorAppointmentsControllerProvider.notifier)
                  .refresh(),
              child: apptsAsync.when(
                loading: () => const ClinicalListShimmer(),
                error: (err, _) => ListView(
                  padding: const EdgeInsets.all(DesignTokens.space20),
                  children: [
                    AppErrorState(
                      errorMessage: localizedError(context, err),
                      onRetry: () => ref
                          .read(doctorAppointmentsControllerProvider.notifier)
                          .refresh(),
                    ),
                  ],
                ),
                data: (items) {
                  final filtered = _statusFilter == 'all'
                      ? items
                      : items.where((a) => a.status == _statusFilter).toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(DesignTokens.space20),
                      children: [
                        AppEmptyState(
                          title: l10n.doctorAppointmentsEmpty,
                          description: l10n.doctorAppointmentsEmptyDesc,
                          icon: Icons.event_note_outlined,
                          actionLabel: _statusFilter == 'all'
                              ? null
                              : l10n.doctorAppointmentsFilterAll,
                          onActionPressed: _statusFilter == 'all'
                              ? null
                              : () => setState(() => _statusFilter = 'all'),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(DesignTokens.space16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: DesignTokens.space12),
                    itemBuilder: (ctx, idx) {
                      final appt = filtered[idx];
                      final canComplete = appt.canCompleteAt(now);
                      final canCancel = appt.canCancelAt(now);
                      final awaitingStart =
                          AppointmentModel.completableStatuses.contains(
                            appt.status,
                          ) &&
                          now.isBefore(appt.startTime);

                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        appt.patient?.displayName ??
                                            l10n.homePatient,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      if (appt.organizationName != null)
                                        Text(
                                          appt.organizationName!,
                                          style: Theme.of(
                                            ctx,
                                          ).textTheme.bodySmall,
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: DesignTokens.space8),
                                AppStatusChip(
                                  domain: StatusDomain.appointmentStatus,
                                  value: appt.status,
                                ),
                              ],
                            ),
                            const SizedBox(height: DesignTokens.space8),
                            Text(
                              '${DisplayFormats.pakistanDayHeader(appt.startTime, lang)} • ${DisplayFormats.pakistanTimeRange(appt.startTime, appt.endTime, lang)}',
                              style: Theme.of(ctx).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: DesignTokens.space8),
                            Wrap(
                              spacing: DesignTokens.space8,
                              runSpacing: DesignTokens.space4,
                              children: [
                                AppStatusBadge(
                                  label: appointmentTypeLabel(
                                    ctx,
                                    appt.appointmentType,
                                  ),
                                  type: appt.isOnline
                                      ? ClinicalChipType.review
                                      : ClinicalChipType.normal,
                                ),
                                AppStatusBadge(
                                  label:
                                      '${feeBandLabel(ctx, appt.feeBand)} • ${formatConsultationFee(ctx, appt.feeAmount, currency: appt.feeCurrency)}',
                                ),
                                if (appt.encounterId != null)
                                  AppStatusBadge(
                                    label: l10n.appointmentsEncounterLinked,
                                  ),
                              ],
                            ),
                            if (appt.reason != null &&
                                appt.reason!.isNotEmpty) ...[
                              const SizedBox(height: DesignTokens.space8),
                              Text(
                                l10n.appointmentsReasonPrefix(appt.reason!),
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                            ],
                            if (awaitingStart) ...[
                              const SizedBox(height: DesignTokens.space8),
                              Text(
                                l10n.doctorCompleteAfterStartHint,
                                style: Theme.of(ctx).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(ctx).colorScheme.outline,
                                    ),
                              ),
                            ],
                            if (canComplete) ...[
                              const SizedBox(height: DesignTokens.space12),
                              AppPrimaryButton(
                                icon: Icons.task_alt_rounded,
                                label: l10n.doctorCompleteAction,
                                onPressed: () => _confirmComplete(appt),
                              ),
                            ],
                            if (canCancel) ...[
                              const SizedBox(height: DesignTokens.space8),
                              AppButton(
                                variant: AppButtonVariant.destructive,
                                icon: Icons.cancel_outlined,
                                label: l10n.appointmentsCancelAction,
                                onPressed: () => _confirmCancel(appt),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompleteAppointmentDialog extends ConsumerStatefulWidget {
  const _CompleteAppointmentDialog({required this.appointmentId});

  final String appointmentId;

  @override
  ConsumerState<_CompleteAppointmentDialog> createState() =>
      _CompleteAppointmentDialogState();
}

class _CompleteAppointmentDialogState
    extends ConsumerState<_CompleteAppointmentDialog> {
  final _notesController = TextEditingController();
  bool _busy = false;
  String? _failure;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(doctorAppointmentsControllerProvider.notifier)
          .completeAppointment(
            appointmentId: widget.appointmentId,
            notes: _notesController.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (err) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = localizedError(context, err);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.doctorCompleteConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.doctorCompleteConfirmDesc),
          const SizedBox(height: DesignTokens.space12),
          AppTextField(
            controller: _notesController,
            enabled: !_busy,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.doctorCompleteNotesLabel),
          ),
          if (_failure case final msg?) ...[
            const SizedBox(height: DesignTokens.space8),
            Semantics(
              liveRegion: true,
              child: Text(
                msg,
                style: TextStyle(
                  color: DesignTokens.paletteOf(context)['danger'],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (_busy) ...[
            const SizedBox(height: DesignTokens.space8),
            LinearProgressIndicator(semanticsLabel: l10n.loadingContent),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(l10n.doctorCompleteAction),
        ),
      ],
    );
  }
}
