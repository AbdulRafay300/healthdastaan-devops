import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/data/models/practitioner_me_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';

/// Domain repository contract for M7-2 Appointments & Doctor Scheduling.
abstract class AppointmentsRepository {
  Future<DirectoryPractitionerModel> getDirectoryPractitionerById(
    String practitionerId,
  );

  Future<List<AvailabilitySlotModel>> getPublicDoctorSlots(
    String practitionerId, {
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 100,
  });

  Future<AppointmentModel> bookAppointment({
    required String slotId,
    required String reason,
    String? paymentMethod,
  });

  Future<List<AppointmentModel>> getMyPatientAppointments({
    String? status,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 50,
  });

  Future<AppointmentModel> cancelAppointment({
    required String appointmentId,
    required String reason,
  });

  Future<AppointmentModel> completeAppointment({
    required String appointmentId,
    String? notes,
  });

  Future<List<AvailabilitySlotModel>> getMyDoctorSlots({
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 100,
  });

  Future<List<AvailabilitySlotModel>> createDoctorSlots(
    List<CreateSlotInput> slots,
  );

  Future<void> deleteDoctorSlot(String slotId);

  Future<List<AppointmentModel>> getMyDoctorAppointments({
    String? status,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 50,
  });

  Future<PractitionerMeModel> getMyPractitionerProfile();

  Future<PractitionerMeModel> updateMyPractitionerFees({
    double? feeAmount,
    double? feeNightAmount,
    String? serviceMode,
    String? feeCurrency,
  });
}
