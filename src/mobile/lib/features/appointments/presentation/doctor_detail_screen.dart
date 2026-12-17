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
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/presentation/appointment_labels.dart';
import 'package:healthdastaan/features/appointments/presentation/test_payment_sheet.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';

/// UC-14 & UC-15: Doctor Profile with Free Slots Grouped by Day (Asia/Karachi) and Booking Flow.
class DoctorDetailScreen extends ConsumerWidget {
  const DoctorDetailScreen({
    required this.practitionerId,
    this.initialDoctor,
    super.key,
  });

  final String practitionerId;
  final DirectoryPractitionerModel? initialDoctor;

  Future<void> _openBookingSheet(
    BuildContext context,
    WidgetRef ref,
    DirectoryPractitionerModel doctor,
    AvailabilitySlotModel slot,
  ) async {
    final booked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _BookSlotSheet(doctor: doctor, slot: slot),
    );
    if (booked == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.appointmentsBookingSuccess)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final doctorAsync = ref.watch(doctorDetailProvider(practitionerId));
    final slotsAsync = ref.watch(publicDoctorSlotsProvider(practitionerId));
    final doctor = doctorAsync.value ?? initialDoctor;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appointmentsDoctorProfileTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(doctorDetailProvider(practitionerId))
            ..invalidate(publicDoctorSlotsProvider(practitionerId));
        },
        child: ListView(
          padding: const EdgeInsets.all(DesignTokens.space16),
          children: [
            if (doctorAsync.isLoading && doctor == null)
              const ClinicalListShimmer()
            else if (doctorAsync.hasError && doctor == null)
              AppErrorState(
                errorMessage: localizedError(context, doctorAsync.error!),
                onRetry: () =>
                    ref.invalidate(doctorDetailProvider(practitionerId)),
              )
            else if (doctor != null)
              AppCard(
                telemetryState: ClinicalTelemetryState.cleared,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          color: DesignTokens.paletteOf(context)['success'],
                        ),
                        const SizedBox(width: DesignTokens.space8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doctor.fullName,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                [
                                  doctor.category,
                                  if (doctor.qualification != null &&
                                      doctor.qualification!.isNotEmpty)
                                    doctor.qualification!,
                                ].join(' • '),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (doctor.bio != null && doctor.bio!.isNotEmpty) ...[
                      const SizedBox(height: DesignTokens.space8),
                      Text(
                        doctor.bio!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: DesignTokens.space12),
                    Wrap(
                      spacing: DesignTokens.space8,
                      runSpacing: DesignTokens.space8,
                      children: [
                        if (doctor.serviceMode != null)
                          AppStatusBadge(
                            label: appointmentTypeLabel(
                              context,
                              doctor.serviceMode!,
                            ),
                          ),
                        if (doctor.feeAmount != null)
                          AppStatusBadge(
                            label:
                                '${l10n.appointmentsFeeBandDay}: ${formatConsultationFee(context, doctor.feeAmount, currency: doctor.feeCurrency ?? 'PKR')}',
                          ),
                        if (doctor.feeNightAmount != null)
                          AppStatusBadge(
                            label:
                                '${l10n.appointmentsFeeBandNight}: ${formatConsultationFee(context, doctor.feeNightAmount, currency: doctor.feeCurrency ?? 'PKR')}',
                            type: ClinicalChipType.review,
                          ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.space12),
                    AppSecondaryButton(
                      onPressed: () => context.push('/consent/grant'),
                      icon: Icons.shield_outlined,
                      label: l10n.mobileGrantConsent,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: DesignTokens.space20),
            AppSectionHeader(title: l10n.appointmentsAvailableSlots),
            slotsAsync.when(
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.invalidate(publicDoctorSlotsProvider(practitionerId)),
              ),
              data: (slots) {
                if (slots.isEmpty) {
                  return AppEmptyState(
                    title: l10n.appointmentsNoFreeSlots,
                    description: l10n.appointmentsNoFreeSlotsDesc,
                    icon: Icons.event_busy_rounded,
                  );
                }

                final grouped = <String, List<AvailabilitySlotModel>>{};
                for (final slot in slots) {
                  final key = DisplayFormats.pakistanDayKey(slot.startTime);
                  grouped.putIfAbsent(key, () => []).add(slot);
                }
                final orderedKeys = grouped.keys.toList()..sort();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final dayKey in orderedKeys) ...[
                      Padding(
                        padding: const EdgeInsets.only(
                          top: DesignTokens.space12,
                          bottom: DesignTokens.space8,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(
                            DisplayFormats.pakistanDayHeader(
                              grouped[dayKey]!.first.startTime,
                              lang,
                            ),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      for (final slot in grouped[dayKey]!) ...[
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      DisplayFormats.pakistanTimeRange(
                                        slot.startTime,
                                        slot.endTime,
                                        lang,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  AppStatusBadge(
                                    label: formatConsultationFee(
                                      context,
                                      slot.feeAmount,
                                      currency: slot.feeCurrency,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: DesignTokens.space8),
                              Wrap(
                                spacing: DesignTokens.space8,
                                runSpacing: DesignTokens.space4,
                                children: [
                                  AppStatusBadge(
                                    label: appointmentTypeLabel(
                                      context,
                                      slot.slotType,
                                    ),
                                    type: slot.isOnline
                                        ? ClinicalChipType.review
                                        : ClinicalChipType.normal,
                                  ),
                                  AppStatusBadge(
                                    label: feeBandLabel(context, slot.feeBand),
                                    type: slot.isNightBand
                                        ? ClinicalChipType.urgent
                                        : ClinicalChipType.normal,
                                  ),
                                  if (slot.organizationName != null)
                                    Text(
                                      [
                                        slot.organizationName!,
                                        if (slot.organizationCity != null)
                                          slot.organizationCity!,
                                      ].join(', '),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                ],
                              ),
                              if (doctor != null) ...[
                                const SizedBox(height: DesignTokens.space12),
                                AppPrimaryButton(
                                  onPressed: () => _openBookingSheet(
                                    context,
                                    ref,
                                    doctor,
                                    slot,
                                  ),
                                  icon: Icons.event_available_rounded,
                                  label: l10n.appointmentsBookButton,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space12),
                      ],
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BookSlotSheet extends ConsumerStatefulWidget {
  const _BookSlotSheet({required this.doctor, required this.slot});

  final DirectoryPractitionerModel doctor;
  final AvailabilitySlotModel slot;

  @override
  ConsumerState<_BookSlotSheet> createState() => _BookSlotSheetState();
}

class _BookSlotSheetState extends ConsumerState<_BookSlotSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  bool _submitting = false;
  String? _inlineError;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submitBooking({bool online = false}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final reason = _reasonController.text.trim();
    final formattedDate = DisplayFormats.pakistanDateTime(
      widget.slot.startTime,
      lang,
      includeTimezone: true,
    );
    final formattedFee = formatConsultationFee(
      context,
      widget.slot.feeAmount,
      currency: widget.slot.feeCurrency,
    );
    final typeLabel = appointmentTypeLabel(context, widget.slot.slotType);

    Object? confirmFailure;
    AppointmentModel? created;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.appointmentsConfirmBookingTitle,
      consequence: l10n.appointmentsConfirmBookingDesc(
        typeLabel,
        widget.doctor.fullName,
        formattedDate,
        formattedFee,
      ),
      action: l10n.appointmentsConfirmBookingAction,
      onConfirmed: (_) async {
        setState(() {
          _submitting = true;
          _inlineError = null;
        });
        try {
          created = await ref
              .read(myPatientAppointmentsControllerProvider.notifier)
              .bookAppointment(
                slotId: widget.slot.id,
                reason: reason,
                practitionerId: widget.doctor.id,
                paymentMethod: online ? 'online_test' : 'pay_at_clinic',
              );
        } on Object catch (err) {
          confirmFailure = err;
          if (mounted) {
            setState(() {
              _submitting = false;
              _inlineError = localizedError(context, err);
            });
          }
          rethrow;
        }
      },
    );

    if (!mounted) return;
    if (confirmFailure != null) {
      ref.invalidate(publicDoctorSlotsProvider(widget.doctor.id));
    }
    if (confirmed != null) {
      if (mounted) setState(() => _submitting = false);
      if (online && created != null) {
        final appointment = created!;
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (context) => TestPaymentSheet(appointment: appointment),
        );
        if (!mounted) return;
        ref
          ..invalidate(myPatientAppointmentsControllerProvider)
          ..invalidate(publicDoctorSlotsProvider(widget.doctor.id));
      }
      Navigator.of(context).pop(created != null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final flags = ref.watch(publicFeaturesProvider).asData?.value;
    final bookingDisabled =
        flags?['appointments'] == false ||
        flags?['appointments.create'] == false;
    final lang = Localizations.localeOf(context).languageCode;
    final formattedFee = formatConsultationFee(
      context,
      widget.slot.feeAmount,
      currency: widget.slot.feeCurrency,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        DesignTokens.space20,
        DesignTokens.space20,
        DesignTokens.space20,
        MediaQuery.of(context).viewInsets.bottom + DesignTokens.space20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(
              l10n.appointmentsBookSlotTitle,
              subtitle:
                  '\u2068${widget.doctor.fullName}\u2069 • ${DisplayFormats.pakistanDateTime(widget.slot.startTime, lang, includeTimezone: true)}',
            ),
            const SizedBox(height: DesignTokens.space12),
            Wrap(
              spacing: DesignTokens.space8,
              runSpacing: DesignTokens.space8,
              children: [
                AppStatusBadge(
                  label: appointmentTypeLabel(context, widget.slot.slotType),
                ),
                AppStatusBadge(
                  label:
                      '${feeBandLabel(context, widget.slot.feeBand)} • $formattedFee',
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space16),
            AppTextField(
              controller: _reasonController,
              enabled: !_submitting,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.appointmentsReasonLabel,
                hintText: l10n.appointmentsReasonHint,
              ),
              validator: (value) => (value?.trim().isNotEmpty == true)
                  ? null
                  : l10n.appointmentsReasonRequired,
            ),
            if (bookingDisabled)
              Semantics(
                liveRegion: true,
                child: Text(localizedErrorCode(context, 'FEATURE_DISABLED')),
              ),
            if (_inlineError case final message?) ...[
              const SizedBox(height: DesignTokens.space12),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: TextStyle(
                    color: DesignTokens.paletteOf(context)['danger'],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: DesignTokens.space16),
            AppPrimaryButton(
              onPressed: _submitting || bookingDisabled ? null : _submitBooking,
              isLoading: _submitting,
              icon: Icons.check_circle_outline_rounded,
              label: l10n.c1PayClinic,
            ),
            if (!bookingDisabled && flags?['payments'] == true) ...[
              const SizedBox(height: DesignTokens.space12),
              AppPrimaryButton(
                onPressed: _submitting
                    ? null
                    : () => _submitBooking(online: true),
                label: l10n.c1PayNow,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
