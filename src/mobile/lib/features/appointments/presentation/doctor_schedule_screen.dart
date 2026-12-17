import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/presentation/appointment_labels.dart';

/// UC-13: Doctor "My schedule" — create single or bulk slots (Asia/Karachi), list, and delete free slots.
class DoctorScheduleScreen extends ConsumerStatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  ConsumerState<DoctorScheduleScreen> createState() =>
      _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends ConsumerState<DoctorScheduleScreen> {
  final _meetingLinkController = TextEditingController();
  late DateTime _selectedPktDate;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 12, minute: 0);
  String _slotType = 'in_person';
  bool _bulkMode = true;
  int _intervalMinutes = 30;
  bool _submitting = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    final tomorrowPkt = DisplayFormats.toPakistanTime(
      DateTime.now().toUtc().add(const Duration(days: 1)),
    );
    _selectedPktDate = DateTime.utc(
      tomorrowPkt.year,
      tomorrowPkt.month,
      tomorrowPkt.day,
    );
  }

  @override
  void dispose() {
    _meetingLinkController.dispose();
    super.dispose();
  }

  String _formatPktTimeOfDay(TimeOfDay t, String lang) {
    final instant = DisplayFormats.pakistanWallClockToUtc(
      _selectedPktDate.year,
      _selectedPktDate.month,
      _selectedPktDate.day,
      t.hour,
      t.minute,
    );
    return DisplayFormats.pakistanTime(instant, lang);
  }

  List<CreateSlotInput> _buildRequestedSlots() {
    final link = _slotType == 'online' ? _meetingLinkController.text : null;
    if (_bulkMode) {
      return CreateSlotInput.generateBulkPkt(
        year: _selectedPktDate.year,
        month: _selectedPktDate.month,
        day: _selectedPktDate.day,
        startHour: _startTime.hour,
        startMinute: _startTime.minute,
        endHour: _endTime.hour,
        endMinute: _endTime.minute,
        intervalMinutes: _intervalMinutes,
        slotType: _slotType,
        meetingLink: link,
      );
    }

    final startUtc = DisplayFormats.pakistanWallClockToUtc(
      _selectedPktDate.year,
      _selectedPktDate.month,
      _selectedPktDate.day,
      _startTime.hour,
      _startTime.minute,
    );
    final endUtc = DisplayFormats.pakistanWallClockToUtc(
      _selectedPktDate.year,
      _selectedPktDate.month,
      _selectedPktDate.day,
      _endTime.hour,
      _endTime.minute,
    );
    if (!endUtc.isAfter(startUtc)) return const [];
    return [
      CreateSlotInput(
        startTime: startUtc,
        endTime: endUtc,
        slotType: _slotType,
        meetingLink: link,
      ),
    ];
  }

  Future<void> _pickDate() async {
    final todayPkt = DisplayFormats.toPakistanTime(DateTime.now().toUtc());
    final firstDate = DateTime(todayPkt.year, todayPkt.month, todayPkt.day);
    final initial = DateTime(
      _selectedPktDate.year,
      _selectedPktDate.month,
      _selectedPktDate.day,
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 180)),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedPktDate = DateTime.utc(picked.year, picked.month, picked.day);
        _inlineError = null;
      });
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null && mounted) {
      setState(() {
        _startTime = picked;
        _inlineError = null;
      });
    }
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
    );
    if (picked != null && mounted) {
      setState(() {
        _endTime = picked;
        _inlineError = null;
      });
    }
  }

  Future<void> _submitSlots() async {
    final l10n = context.l10n;
    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    if (endMinutes <= startMinutes) {
      setState(() => _inlineError = l10n.doctorInvalidTimeRange);
      return;
    }

    final slots = _buildRequestedSlots();
    if (slots.isEmpty) {
      setState(() => _inlineError = l10n.doctorInvalidBulkDuration);
      return;
    }

    setState(() {
      _submitting = true;
      _inlineError = null;
    });

    try {
      await ref
          .read(doctorScheduleControllerProvider.notifier)
          .createSlots(slots);
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.doctorSlotsCreatedToast)));
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _inlineError = localizedError(context, err);
      });
    }
  }

  Future<void> _confirmDeleteSlot(AvailabilitySlotModel slot) async {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final label =
        '${DisplayFormats.pakistanDayHeader(slot.startTime, lang)} • ${DisplayFormats.pakistanTimeRange(slot.startTime, slot.endTime, lang)}';
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.doctorDeleteSlotTitle,
      consequence: l10n.doctorDeleteSlotDesc(label),
      action: l10n.doctorDeleteSlotAction,
      onConfirmed: (_) async {
        await ref
            .read(doctorScheduleControllerProvider.notifier)
            .deleteSlot(slot.id);
      },
    );
    if (confirmed != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.doctorSlotDeletedToast)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final slotsAsync = ref.watch(doctorScheduleControllerProvider);
    final previewSlots = _buildRequestedSlots();
    final dateDisplay = DisplayFormats.pakistanDayHeader(
      DisplayFormats.pakistanWallClockToUtc(
        _selectedPktDate.year,
        _selectedPktDate.month,
        _selectedPktDate.day,
        12,
        0,
      ),
      lang,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.doctorScheduleTitle),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size.square(DesignTokens.touchTarget),
            ),
            onPressed: () => context.push('/doctor/appointments'),
            icon: const Icon(Icons.event_note_outlined),
            label: Text(l10n.doctorAppointmentsTitle),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(doctorScheduleControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(DesignTokens.space16),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppPageHeader(l10n.doctorCreateSlotsSection),
                  const SizedBox(height: DesignTokens.space12),
                  AppSecondaryButton(
                    onPressed: _submitting ? null : _pickDate,
                    icon: Icons.calendar_today_outlined,
                    label: '${l10n.doctorDateLabel}: $dateDisplay',
                  ),
                  const SizedBox(height: DesignTokens.space12),
                  Row(
                    children: [
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: DesignTokens.touchTarget,
                          ),
                          child: OutlinedButton.icon(
                            onPressed: _submitting ? null : _pickStartTime,
                            icon: const Icon(Icons.schedule_rounded),
                            label: Text(
                              '${l10n.doctorStartTimeLabel}: ${_formatPktTimeOfDay(_startTime, lang)}',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: DesignTokens.space8),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: DesignTokens.touchTarget,
                          ),
                          child: OutlinedButton.icon(
                            onPressed: _submitting ? null : _pickEndTime,
                            icon: const Icon(Icons.schedule_outlined),
                            label: Text(
                              '${l10n.doctorEndTimeLabel}: ${_formatPktTimeOfDay(_endTime, lang)}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.space12),
                  Text(
                    l10n.doctorSlotTypeLabel,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: DesignTokens.space8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: [
                        ButtonSegment<String>(
                          value: 'in_person',
                          label: Text(appointmentTypeLabel(context, 'in_person')),
                          icon: const Icon(Icons.local_hospital_outlined),
                        ),
                        ButtonSegment<String>(
                          value: 'online',
                          label: Text(appointmentTypeLabel(context, 'online')),
                          icon: const Icon(Icons.videocam_outlined),
                        ),
                      ],
                      selected: {_slotType},
                      onSelectionChanged: _submitting
                          ? null
                          : (sel) => setState(() => _slotType = sel.first),
                    ),
                  ),
                  if (_slotType == 'online') ...[
                    const SizedBox(height: DesignTokens.space12),
                    AppTextField(
                      controller: _meetingLinkController,
                      enabled: !_submitting,
                      autocorrect: false,
                      enableSuggestions: false,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: l10n.doctorMeetingLinkLabel,
                        hintText: l10n.doctorMeetingLinkHint,
                      ),
                    ),
                  ],
                  const SizedBox(height: DesignTokens.space8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _bulkMode,
                    title: Text(l10n.doctorBulkModeSwitch),
                    onChanged: _submitting
                        ? null
                        : (v) => setState(() => _bulkMode = v),
                  ),
                  if (_bulkMode) ...[
                    const SizedBox(height: DesignTokens.space8),
                    DropdownButtonFormField<int>(
                      initialValue: _intervalMinutes,
                      decoration: InputDecoration(
                        labelText: l10n.doctorSlotDurationLabel,
                      ),
                      items: [15, 20, 30, 45, 60]
                          .map(
                            (mins) => DropdownMenuItem<int>(
                              value: mins,
                              child: Text(l10n.doctorDurationMinutes(mins)),
                            ),
                          )
                          .toList(),
                      onChanged: _submitting
                          ? null
                          : (v) {
                              if (v != null) {
                                setState(() {
                                  _intervalMinutes = v;
                                  _inlineError = null;
                                });
                              }
                            },
                    ),
                    const SizedBox(height: DesignTokens.space8),
                    Text(
                      l10n.doctorBulkPreviewCount(previewSlots.length),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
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
                    onPressed: _submitting ? null : _submitSlots,
                    isLoading: _submitting,
                    icon: Icons.add_circle_outline_rounded,
                    label: l10n.doctorCreateSlotsButton,
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignTokens.space20),
            AppSectionHeader(title: l10n.doctorUpcomingSlotsHeader),
            slotsAsync.when(
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () => ref
                    .read(doctorScheduleControllerProvider.notifier)
                    .refresh(),
              ),
              data: (slots) {
                if (slots.isEmpty) {
                  return AppEmptyState(
                    title: l10n.doctorSlotsEmpty,
                    description: l10n.doctorSlotsEmptyDesc,
                    icon: Icons.calendar_month_outlined,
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
                        child: Text(
                          DisplayFormats.pakistanDayHeader(
                            grouped[dayKey]!.first.startTime,
                            lang,
                          ),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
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
                                    label: slot.isBooked
                                        ? l10n.doctorSlotBookedBadge
                                        : l10n.doctorSlotFreeBadge,
                                    type: slot.isBooked
                                        ? ClinicalChipType.review
                                        : ClinicalChipType.normal,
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
                                  ),
                                  AppStatusBadge(
                                    label:
                                        '${feeBandLabel(context, slot.feeBand)} • ${formatConsultationFee(context, slot.feeAmount, currency: slot.feeCurrency)}',
                                    type: ClinicalChipType.review,
                                  ),
                                ],
                              ),
                              if (!slot.isBooked) ...[
                                const SizedBox(height: DesignTokens.space12),
                                AppButton(
                                  variant: AppButtonVariant.destructive,
                                  icon: Icons.delete_outline_rounded,
                                  label: l10n.doctorDeleteSlotAction,
                                  onPressed: () => _confirmDeleteSlot(slot),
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
