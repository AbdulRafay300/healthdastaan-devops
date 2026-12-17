import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/data/models/practitioner_me_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';

/// Remote data source backed exclusively by `/v1` NestJS endpoints.
abstract class AppointmentsRemoteDataSource {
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

class AppointmentsRemoteDataSourceImpl implements AppointmentsRemoteDataSource {
  AppointmentsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  List<dynamic> _extractItems(dynamic responseBody) {
    if (responseBody is Map<String, dynamic>) {
      final data = responseBody['data'];
      if (data is List<dynamic>) return data;
      if (data is Map<String, dynamic> && data['items'] is List<dynamic>) {
        return data['items'] as List<dynamic>;
      }
      if (responseBody['items'] is List<dynamic>) {
        return responseBody['items'] as List<dynamic>;
      }
    }
    return const [];
  }

  Map<String, dynamic> _extractObject(dynamic responseBody) {
    if (responseBody is Map<String, dynamic>) {
      final data = responseBody['data'];
      if (data is Map<String, dynamic>) return data;
      return responseBody;
    }
    return const {};
  }

  @override
  Future<DirectoryPractitionerModel> getDirectoryPractitionerById(
    String practitionerId,
  ) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/directory/practitioners/$practitionerId',
      );
      return DirectoryPractitionerModel.fromJson(_extractObject(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<List<AvailabilitySlotModel>> getPublicDoctorSlots(
    String practitionerId, {
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/directory/practitioners/$practitionerId/slots',
        queryParameters: <String, dynamic>{
          'page': page,
          'limit': limit,
          if (from != null) 'from': from.toUtc().toIso8601String(),
          if (to != null) 'to': to.toUtc().toIso8601String(),
        },
      );
      return _extractItems(response.data)
          .whereType<Map<String, dynamic>>()
          .map(AvailabilitySlotModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<AppointmentModel> bookAppointment({
    required String slotId,
    required String reason,
    String? paymentMethod,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/appointments',
        data: <String, dynamic>{
          'slotId': slotId,
          'reason': reason.trim(),
          'paymentMethod': ?paymentMethod,
        },
      );
      return AppointmentModel.fromJson(_extractObject(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<List<AppointmentModel>> getMyPatientAppointments({
    String? status,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/appointments/me',
        queryParameters: <String, dynamic>{
          'page': page,
          'limit': limit,
          if (status?.isNotEmpty ?? false) 'status': status,
          if (from != null) 'from': from.toUtc().toIso8601String(),
          if (to != null) 'to': to.toUtc().toIso8601String(),
        },
      );
      return _extractItems(response.data)
          .whereType<Map<String, dynamic>>()
          .map(AppointmentModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<AppointmentModel> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/appointments/$appointmentId/cancel',
        data: <String, dynamic>{'reason': reason.trim()},
      );
      return AppointmentModel.fromJson(_extractObject(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<AppointmentModel> completeAppointment({
    required String appointmentId,
    String? notes,
  }) async {
    try {
      final trimmedNotes = notes?.trim();
      final response = await _dio.post<Map<String, dynamic>>(
        '/appointments/$appointmentId/complete',
        data: <String, dynamic>{
          if (trimmedNotes != null && trimmedNotes.isNotEmpty)
            'notes': trimmedNotes,
        },
      );
      return AppointmentModel.fromJson(_extractObject(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<List<AvailabilitySlotModel>> getMyDoctorSlots({
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/practitioners/me/slots',
        queryParameters: <String, dynamic>{
          'page': page,
          'limit': limit,
          if (from != null) 'from': from.toUtc().toIso8601String(),
          if (to != null) 'to': to.toUtc().toIso8601String(),
        },
      );
      return _extractItems(response.data)
          .whereType<Map<String, dynamic>>()
          .map(AvailabilitySlotModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<List<AvailabilitySlotModel>> createDoctorSlots(
    List<CreateSlotInput> slots,
  ) async {
    try {
      final payload = slots.length == 1
          ? slots.first.toJson()
          : <String, dynamic>{
              'slots': slots.map((s) => s.toJson()).toList(),
            };
      final response = await _dio.post<Map<String, dynamic>>(
        '/practitioners/me/slots',
        data: payload,
      );
      return _extractItems(response.data)
          .whereType<Map<String, dynamic>>()
          .map(AvailabilitySlotModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<void> deleteDoctorSlot(String slotId) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '/practitioners/me/slots/$slotId',
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<List<AppointmentModel>> getMyDoctorAppointments({
    String? status,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/practitioners/me/appointments',
        queryParameters: <String, dynamic>{
          'page': page,
          'limit': limit,
          if (status?.isNotEmpty ?? false) 'status': status,
          if (from != null) 'from': from.toUtc().toIso8601String(),
          if (to != null) 'to': to.toUtc().toIso8601String(),
        },
      );
      return _extractItems(response.data)
          .whereType<Map<String, dynamic>>()
          .map(AppointmentModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<PractitionerMeModel> getMyPractitionerProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/practitioners/me',
      );
      return PractitionerMeModel.fromJson(_extractObject(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<PractitionerMeModel> updateMyPractitionerFees({
    double? feeAmount,
    double? feeNightAmount,
    String? serviceMode,
    String? feeCurrency,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/practitioners/me',
        data: <String, dynamic>{
          'feeAmount': ?feeAmount,
          'feeNightAmount': ?feeNightAmount,
          if (serviceMode != null && serviceMode.isNotEmpty)
            'serviceMode': serviceMode,
          if (feeCurrency != null && feeCurrency.isNotEmpty)
            'feeCurrency': feeCurrency,
        },
      );
      return PractitionerMeModel.fromJson(_extractObject(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }
}

final appointmentsRemoteDataSourceProvider =
    Provider<AppointmentsRemoteDataSource>((ref) {
      return AppointmentsRemoteDataSourceImpl(ref.watch(dioProvider));
    });
