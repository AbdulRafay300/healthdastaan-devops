import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:healthdastaan/features/appointments/data/appointments_repository_impl.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/data/models/practitioner_me_model.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';

/// Public practitioner detail provider for Doctors tab profile screen.
final FutureProviderFamily<DirectoryPractitionerModel, String>
doctorDetailProvider =
    FutureProvider.family<DirectoryPractitionerModel, String>(
      (ref, practitionerId) => ref
          .read(appointmentsRepositoryProvider)
          .getDirectoryPractitionerById(practitionerId),
    );

/// Public free future slots with computed day/night fees for a practitioner.
final FutureProviderFamily<List<AvailabilitySlotModel>, String>
publicDoctorSlotsProvider =
    FutureProvider.family<List<AvailabilitySlotModel>, String>(
      (ref, practitionerId) => ref
          .read(appointmentsRepositoryProvider)
          .getPublicDoctorSlots(practitionerId),
    );

/// Patient appointments controller (`GET /appointments/me`, book, cancel).
class MyPatientAppointmentsController
    extends AsyncNotifier<List<AppointmentModel>> {
  @override
  Future<List<AppointmentModel>> build() {
    return ref.read(appointmentsRepositoryProvider).getMyPatientAppointments();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(appointmentsRepositoryProvider).getMyPatientAppointments(),
    );
  }

  Future<AppointmentModel> bookAppointment({
    required String slotId,
    required String reason,
    String? paymentMethod,
    String? practitionerId,
  }) async {
    final created = await ref
        .read(appointmentsRepositoryProvider)
        .bookAppointment(
          slotId: slotId,
          reason: reason,
          paymentMethod: paymentMethod,
        );
    if (practitionerId != null && practitionerId.isNotEmpty) {
      ref.invalidate(publicDoctorSlotsProvider(practitionerId));
    }
    await refresh();
    return created;
  }

  Future<AppointmentModel> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    final updated = await ref
        .read(appointmentsRepositoryProvider)
        .cancelAppointment(appointmentId: appointmentId, reason: reason);
    await refresh();
    return updated;
  }
}

final myPatientAppointmentsControllerProvider =
    AsyncNotifierProvider<
      MyPatientAppointmentsController,
      List<AppointmentModel>
    >(MyPatientAppointmentsController.new);

/// Doctor schedule controller (`GET/POST/DELETE /practitioners/me/slots`).
class DoctorScheduleController
    extends AsyncNotifier<List<AvailabilitySlotModel>> {
  @override
  Future<List<AvailabilitySlotModel>> build() {
    return ref.read(appointmentsRepositoryProvider).getMyDoctorSlots();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(appointmentsRepositoryProvider).getMyDoctorSlots(),
    );
  }

  Future<List<AvailabilitySlotModel>> createSlots(
    List<CreateSlotInput> slots,
  ) async {
    final created = await ref
        .read(appointmentsRepositoryProvider)
        .createDoctorSlots(slots);
    await refresh();
    return created;
  }

  Future<void> deleteSlot(String slotId) async {
    await ref.read(appointmentsRepositoryProvider).deleteDoctorSlot(slotId);
    await refresh();
  }
}

final doctorScheduleControllerProvider =
    AsyncNotifierProvider<
      DoctorScheduleController,
      List<AvailabilitySlotModel>
    >(DoctorScheduleController.new);

/// Doctor appointments controller (`GET /practitioners/me/appointments`, complete, cancel).
class DoctorAppointmentsController
    extends AsyncNotifier<List<AppointmentModel>> {
  @override
  Future<List<AppointmentModel>> build() {
    return ref.read(appointmentsRepositoryProvider).getMyDoctorAppointments();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(appointmentsRepositoryProvider).getMyDoctorAppointments(),
    );
  }

  Future<AppointmentModel> completeAppointment({
    required String appointmentId,
    String? notes,
  }) async {
    final updated = await ref
        .read(appointmentsRepositoryProvider)
        .completeAppointment(appointmentId: appointmentId, notes: notes);
    await refresh();
    return updated;
  }

  Future<AppointmentModel> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    final updated = await ref
        .read(appointmentsRepositoryProvider)
        .cancelAppointment(appointmentId: appointmentId, reason: reason);
    await refresh();
    return updated;
  }
}

final doctorAppointmentsControllerProvider =
    AsyncNotifierProvider<DoctorAppointmentsController, List<AppointmentModel>>(
      DoctorAppointmentsController.new,
    );

/// Practitioner profile day/night fees controller (`GET/PATCH /practitioners/me`).
class PractitionerFeesController extends AsyncNotifier<PractitionerMeModel> {
  @override
  Future<PractitionerMeModel> build() {
    return ref.read(appointmentsRepositoryProvider).getMyPractitionerProfile();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(appointmentsRepositoryProvider).getMyPractitionerProfile(),
    );
  }

  Future<PractitionerMeModel> saveFees({
    double? feeAmount,
    double? feeNightAmount,
    String? serviceMode,
  }) async {
    final updated = await ref
        .read(appointmentsRepositoryProvider)
        .updateMyPractitionerFees(
          feeAmount: feeAmount,
          feeNightAmount: feeNightAmount,
          serviceMode: serviceMode,
        );
    state = AsyncData(updated);
    ref
      ..invalidate(directoryPractitionersProvider)
      ..invalidate(doctorScheduleControllerProvider);
    return updated;
  }
}

final practitionerFeesControllerProvider =
    AsyncNotifierProvider<PractitionerFeesController, PractitionerMeModel>(
      PractitionerFeesController.new,
    );
