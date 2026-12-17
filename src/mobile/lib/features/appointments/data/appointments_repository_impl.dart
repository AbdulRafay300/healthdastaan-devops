import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/appointments/data/appointments_remote_data_source.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/data/models/practitioner_me_model.dart';
import 'package:healthdastaan/features/appointments/domain/appointments_repository.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';

class AppointmentsRepositoryImpl implements AppointmentsRepository {
  AppointmentsRepositoryImpl(this._remote);

  final AppointmentsRemoteDataSource _remote;

  @override
  Future<DirectoryPractitionerModel> getDirectoryPractitionerById(
    String practitionerId,
  ) => _remote.getDirectoryPractitionerById(practitionerId);

  @override
  Future<List<AvailabilitySlotModel>> getPublicDoctorSlots(
    String practitionerId, {
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 100,
  }) => _remote.getPublicDoctorSlots(
    practitionerId,
    from: from,
    to: to,
    page: page,
    limit: limit,
  );

  @override
  Future<AppointmentModel> bookAppointment({
    required String slotId,
    required String reason,
    String? paymentMethod,
  }) => _remote.bookAppointment(
    slotId: slotId,
    reason: reason,
    paymentMethod: paymentMethod,
  );

  @override
  Future<List<AppointmentModel>> getMyPatientAppointments({
    String? status,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 50,
  }) => _remote.getMyPatientAppointments(
    status: status,
    from: from,
    to: to,
    page: page,
    limit: limit,
  );

  @override
  Future<AppointmentModel> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) => _remote.cancelAppointment(
    appointmentId: appointmentId,
    reason: reason,
  );

  @override
  Future<AppointmentModel> completeAppointment({
    required String appointmentId,
    String? notes,
  }) => _remote.completeAppointment(
    appointmentId: appointmentId,
    notes: notes,
  );

  @override
  Future<List<AvailabilitySlotModel>> getMyDoctorSlots({
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 100,
  }) => _remote.getMyDoctorSlots(from: from, to: to, page: page, limit: limit);

  @override
  Future<List<AvailabilitySlotModel>> createDoctorSlots(
    List<CreateSlotInput> slots,
  ) => _remote.createDoctorSlots(slots);

  @override
  Future<void> deleteDoctorSlot(String slotId) =>
      _remote.deleteDoctorSlot(slotId);

  @override
  Future<List<AppointmentModel>> getMyDoctorAppointments({
    String? status,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 50,
  }) => _remote.getMyDoctorAppointments(
    status: status,
    from: from,
    to: to,
    page: page,
    limit: limit,
  );

  @override
  Future<PractitionerMeModel> getMyPractitionerProfile() =>
      _remote.getMyPractitionerProfile();

  @override
  Future<PractitionerMeModel> updateMyPractitionerFees({
    double? feeAmount,
    double? feeNightAmount,
    String? serviceMode,
    String? feeCurrency,
  }) => _remote.updateMyPractitionerFees(
    feeAmount: feeAmount,
    feeNightAmount: feeNightAmount,
    serviceMode: serviceMode,
    feeCurrency: feeCurrency,
  );
}

final appointmentsRepositoryProvider = Provider<AppointmentsRepository>((ref) {
  return AppointmentsRepositoryImpl(
    ref.watch(appointmentsRemoteDataSourceProvider),
  );
});
