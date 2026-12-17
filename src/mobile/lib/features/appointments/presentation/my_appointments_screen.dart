import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/presentation/appointment_labels.dart';
import 'package:healthdastaan/features/appointments/presentation/test_payment_sheet.dart';

/// UC-16 & UC-17: Patient "My appointments" (Upcoming / Past, AppStatusChip, Cancel with Reason & Confirmation).
class MyAppointmentsScreen extends ConsumerStatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  ConsumerState<MyAppointmentsScreen> createState() =>
      _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends ConsumerState<MyAppointmentsScreen> {
  bool _showUpcoming = true;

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
            .read(myPatientAppointmentsControllerProvider.notifier)
            .cancelAppointment(appointmentId: appt.id, reason: cancelReason);
      },
    );
    if (reason != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.appointmentsCancelRefundHint),
          action: SnackBarAction(
            label: l10n.appointmentsViewPastAction,
            onPressed: () {
              if (mounted) setState(() => _showUpcoming = false);
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final apptsAsync = ref.watch(myPatientAppointmentsControllerProvider);
    final now = DateTime.now().toUtc();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appointmentsMyTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.space16,
              DesignTokens.space12,
              DesignTokens.space16,
              DesignTokens.space8,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(l10n.appointmentsUpcomingTab),
                    icon: const Icon(Icons.upcoming_rounded),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(l10n.appointmentsPastTab),
                    icon: const Icon(Icons.history_rounded),
                  ),
                ],
                selected: {_showUpcoming},
                onSelectionChanged: (selection) {
                  setState(() => _showUpcoming = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref
                  .read(myPatientAppointmentsControllerProvider.notifier)
                  .refresh(),
              child: apptsAsync.when(
                loading: () => const ClinicalListShimmer(),
                error: (err, _) => ListView(
                  padding: const EdgeInsets.all(DesignTokens.space20),
                  children: [
                    AppErrorState(
                      errorMessage: localizedError(context, err),
                      onRetry: () => ref
                          .read(
                            myPatientAppointmentsControllerProvider.notifier,
                          )
                          .refresh(),
                    ),
                  ],
                ),
                data: (items) {
                  final filtered = items
                      .where(
                        (a) => _showUpcoming
                            ? a.isUpcomingAt(now)
                            : !a.isUpcomingAt(now),
                      )
                      .toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(DesignTokens.space20),
                      children: [
                        AppEmptyState(
                          title: _showUpcoming
                              ? l10n.appointmentsEmptyUpcoming
                              : l10n.appointmentsEmptyPast,
                          description: _showUpcoming
                              ? l10n.appointmentsEmptyUpcomingDesc
                              : l10n.appointmentsEmptyPastDesc,
                          icon: Icons.calendar_today_rounded,
                          actionLabel: l10n.appointmentsBrowseDoctors,
                          onActionPressed: () => context.go('/doctors'),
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
                      final canCancel = appt.canCancelAt(now);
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
                                        appt.practitioner?.displayName ??
                                            l10n.mobileHealthcareProvider,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      if (appt.organizationName != null)
                                        Text(
                                          [
                                            appt.organizationName!,
                                            if (appt.organizationCity != null)
                                              appt.organizationCity!,
                                          ].join(', '),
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
                              ],
                            ),
                            if (appt.paymentStatus != null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.c1PaymentStatus),
                                subtitle: Text(
                                  paymentStatusLabel(ctx, appt.paymentStatus),
                                ),
                                onTap:
                                    ref
                                                .watch(publicFeaturesProvider)
                                                .asData
                                                ?.value['payments'] ==
                                            true &&
                                        appt.status == 'pending_payment' &&
                                        (appt.paymentHoldUntil?.isAfter(
                                              DateTime.now(),
                                            ) ??
                                            false)
                                    ? () async {
                                        await showModalBottomSheet<void>(
                                          context: ctx,
                                          builder: (_) => TestPaymentSheet(
                                            appointment: appt,
                                          ),
                                        );
                                        if (ctx.mounted) {
                                          ref.invalidate(
                                            myPatientAppointmentsControllerProvider,
                                          );
                                        }
                                      }
                                    : null,
                              ),
                            if (appt.reason != null &&
                                appt.reason!.isNotEmpty) ...[
                              const SizedBox(height: DesignTokens.space8),
                              Text(
                                l10n.appointmentsReasonPrefix(appt.reason!),
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                            ],
                            if (appt.meetingLink != null &&
                                appt.meetingLink!.isNotEmpty &&
                                appt.isOnline) ...[
                              const SizedBox(height: DesignTokens.space4),
                              Text(
                                '${l10n.appointmentsMeetingLinkLabel}: ${appt.meetingLink!}',
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                            ],
                            if (appt.cancelReason != null &&
                                appt.cancelReason!.isNotEmpty) ...[
                              const SizedBox(height: DesignTokens.space4),
                              Text(
                                l10n.appointmentsCancelReasonPrefix(
                                  appt.cancelReason!,
                                ),
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                            ],
                            if (canCancel) ...[
                              const SizedBox(height: DesignTokens.space12),
                              AppButton(
                                variant: AppButtonVariant.destructive,
                                icon: Icons.cancel_outlined,
                                label: l10n.appointmentsCancelAction,
                                onPressed: () => _confirmCancel(appt),
                              ),
                            ] else if (!AppointmentModel.terminalStatuses
                                .contains(appt.status)) ...[
                              const SizedBox(height: DesignTokens.space8),
                              Text(
                                l10n.appointmentsCancelClosedHint,
                                style: Theme.of(ctx).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(ctx).colorScheme.outline,
                                    ),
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
