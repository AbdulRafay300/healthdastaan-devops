import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/core/widgets/clinical_file_picker.dart';
import 'package:healthdastaan/features/phr/data/models/allergy_model.dart';
import 'package:healthdastaan/features/phr/data/models/condition_model.dart';
import 'package:healthdastaan/features/phr/data/models/document_reference_model.dart';
import 'package:healthdastaan/features/phr/data/models/medication_request_model.dart';
import 'package:healthdastaan/features/phr/data/models/medication_statement_model.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_contact_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_identifier_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/models/timeline_item_model.dart';

/// Abstract remote data source for PHR (Personal Health Record) API calls.
abstract class PhrRemoteDataSource {
  Future<PhrPaginatedList<TimelineItemModel>> getTimeline({
    String? type,
    int page = 1,
  });

  Future<DocumentReferenceModel> getDocument(String id);

  Future<PatientProfileModel> getPatientProfile();
  Future<PatientProfileModel> updatePatientProfile(Map<String, dynamic> body);
  Future<PatientIdentifierModel> addPatientIdentifier(
    Map<String, dynamic> body,
  );

  Future<PhrPaginatedList<ObservationModel>> getObservations({
    String? category,
    String? code,
    int page = 1,
    int limit = 20,
  });
  Future<ObservationModel> createObservation(Map<String, dynamic> body);
  Future<ObservationModel> updateObservation(
    String id,
    Map<String, dynamic> body,
  );

  Future<PhrPaginatedList<ConditionModel>> getConditions({
    String? clinicalStatus,
    int page = 1,
    int limit = 20,
  });
  Future<ConditionModel> createCondition(Map<String, dynamic> body);
  Future<ConditionModel> updateCondition(String id, Map<String, dynamic> body);

  Future<PhrPaginatedList<MedicationRequestModel>> getMedicationRequests({
    int page = 1,
    int limit = 20,
  });
  Future<PhrPaginatedList<MedicationStatementModel>> getMedicationStatements({
    int page = 1,
    int limit = 20,
  });
  Future<MedicationStatementModel> createMedicationStatement(
    Map<String, dynamic> body,
  );

  Future<List<PatientContactModel>> getContacts();
  Future<PatientContactModel> createContact(Map<String, dynamic> body);
  Future<PatientContactModel> updateContact(
    String id,
    Map<String, dynamic> body,
  );
  Future<void> deleteContact(String id);

  Future<Map<String, dynamic>> exportFhirEverything();

  Future<PhrPaginatedList<AllergyModel>> getAllergies({
    int page = 1,
    int limit = 20,
  });
  Future<AllergyModel> createAllergy(Map<String, dynamic> body);

  Future<PhrPaginatedList<DocumentReferenceModel>> getDocuments({
    int page = 1,
    int limit = 20,
  });
  Future<DocumentReferenceModel> uploadDocument({
    required List<int> bytes,
    required String fileName,
    required String docType,
    String? description,
  });
  Future<DocumentDownloadPayload> downloadDocument(
    String id, {
    String? downloadUrl,
  });
}

/// Concrete implementation connecting to NestJS `/v1/phr` endpoints.
class PhrRemoteDataSourceImpl implements PhrRemoteDataSource {
  PhrRemoteDataSourceImpl(this.dio);

  final Dio dio;

  dynamic _extractEnvelopeData(Response<Map<String, dynamic>> response) {
    final body = response.data;
    if (body == null) return <String, dynamic>{};
    if (body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }

  (List<Map<String, dynamic>>, PhrMeta) _extractListAndMeta(
    Map<String, dynamic> body, {
    int page = 1,
    int limit = 20,
  }) {
    final dynamic envData = body.containsKey('data') ? body['data'] : body;

    var rawList = <dynamic>[];
    if (envData is List) {
      rawList = envData;
    } else if (envData is Map<String, dynamic> && envData['items'] is List) {
      rawList = envData['items'] as List;
    } else if (body['items'] is List) {
      rawList = body['items'] as List;
    } else if (body['data'] is List) {
      rawList = body['data'] as List;
    }

    final metaJson =
        envData is Map<String, dynamic> &&
            envData['meta'] is Map<String, dynamic>
        ? envData['meta'] as Map<String, dynamic>
        : (body['meta'] is Map<String, dynamic>
              ? body['meta'] as Map<String, dynamic>
              : null);

    final meta = metaJson != null
        ? PhrMeta.fromJson(metaJson)
        : PhrMeta(
            page: page,
            limit: limit,
            total: rawList.length,
            totalPages: 1,
          );

    final maps = rawList.whereType<Map<String, dynamic>>().toList();
    return (maps, meta);
  }

  @override
  Future<PhrPaginatedList<TimelineItemModel>> getTimeline({
    String? type,
    int page = 1,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/me/timeline',
        queryParameters: {'page': page, 'types': ?type},
      );
      final body = response.data;
      if (body == null || body['data'] is! List || body['meta'] is! Map) {
        throw const FormatException('Invalid timeline response');
      }
      final (items, meta) = _extractListAndMeta(body, page: page);
      return PhrPaginatedList(
        items: items.map(TimelineItemModel.fromJson).toList(),
        meta: meta,
      );
    } on DioException catch (error) {
      throw ErrorMapper.fromDioException(error);
    } on Object catch (error) {
      throw ErrorMapper.fromObject(error);
    }
  }

  @override
  Future<DocumentReferenceModel> getDocument(String id) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/documents/${Uri.encodeComponent(id)}',
      );
      final data = _extractEnvelopeData(response);
      if (data is! Map<String, dynamic> || data['id'] != id) {
        throw const FormatException('Invalid document response');
      }
      return DocumentReferenceModel.fromJson(data);
    } on DioException catch (error) {
      throw ErrorMapper.fromDioException(error);
    } on Object catch (error) {
      throw ErrorMapper.fromObject(error);
    }
  }

  @override
  Future<PatientProfileModel> getPatientProfile() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/phr/me');
      final data = _extractEnvelopeData(response);
      return PatientProfileModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PatientProfileModel> updatePatientProfile(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/phr/me',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return PatientProfileModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PatientIdentifierModel> addPatientIdentifier(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/phr/me/identifiers',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return PatientIdentifierModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<ObservationModel>> getObservations({
    String? category,
    String? code,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (category != null && category.isNotEmpty) 'category': category,
        if (code != null && code.isNotEmpty) 'code': code,
      };
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/observations',
        queryParameters: query,
      );
      final body = response.data ?? {};
      final (rawList, meta) = _extractListAndMeta(
        body,
        page: page,
        limit: limit,
      );
      final items = rawList.map(ObservationModel.fromJson).toList();
      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ObservationModel> createObservation(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/phr/observations',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return ObservationModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ObservationModel> updateObservation(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/phr/observations/$id',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return ObservationModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<ConditionModel>> getConditions({
    String? clinicalStatus,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (clinicalStatus != null && clinicalStatus.isNotEmpty)
          'clinicalStatus': clinicalStatus,
      };
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/conditions',
        queryParameters: query,
      );
      final body = response.data ?? {};
      final (rawList, meta) = _extractListAndMeta(
        body,
        page: page,
        limit: limit,
      );
      final items = rawList.map(ConditionModel.fromJson).toList();
      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ConditionModel> createCondition(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/phr/conditions',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return ConditionModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ConditionModel> updateCondition(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/phr/conditions/$id',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return ConditionModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<MedicationRequestModel>> getMedicationRequests({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/medication-requests',
        queryParameters: query,
      );
      final body = response.data ?? {};
      final (rawList, meta) = _extractListAndMeta(
        body,
        page: page,
        limit: limit,
      );
      final items = rawList.map(MedicationRequestModel.fromJson).toList();
      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<MedicationStatementModel>> getMedicationStatements({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/medication-statements',
        queryParameters: query,
      );
      final body = response.data ?? {};
      final (rawList, meta) = _extractListAndMeta(
        body,
        page: page,
        limit: limit,
      );
      final items = rawList.map(MedicationStatementModel.fromJson).toList();
      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<MedicationStatementModel> createMedicationStatement(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/phr/medication-statements',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return MedicationStatementModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<List<PatientContactModel>> getContacts() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/phr/me/contacts');
      final body = response.data ?? {};
      final (rawList, _) = _extractListAndMeta(body, limit: 100);
      return rawList.map(PatientContactModel.fromJson).toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PatientContactModel> createContact(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/phr/me/contacts',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return PatientContactModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PatientContactModel> updateContact(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/phr/me/contacts/$id',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return PatientContactModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<void> deleteContact(String id) async {
    try {
      await dio.delete<Map<String, dynamic>>('/phr/me/contacts/$id');
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<Map<String, dynamic>> exportFhirEverything() async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        r'/fhir/me/$everything',
      );
      return response.data ?? {};
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<AllergyModel>> getAllergies({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/allergies',
        queryParameters: query,
      );
      final body = response.data ?? {};
      final (rawList, meta) = _extractListAndMeta(
        body,
        page: page,
        limit: limit,
      );
      final items = rawList.map(AllergyModel.fromJson).toList();
      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<AllergyModel> createAllergy(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/phr/allergies',
        data: body,
      );
      final data = _extractEnvelopeData(response);
      return AllergyModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<DocumentReferenceModel>> getDocuments({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      final response = await dio.get<Map<String, dynamic>>(
        '/phr/documents',
        queryParameters: query,
      );
      final body = response.data ?? {};
      final (rawList, meta) = _extractListAndMeta(
        body,
        page: page,
        limit: limit,
      );
      final items = rawList.map(DocumentReferenceModel.fromJson).toList();
      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<DocumentReferenceModel> uploadDocument({
    required List<int> bytes,
    required String fileName,
    required String docType,
    String? description,
  }) async {
    try {
      final formData = FormData.fromMap({
        'docType': docType,
        if (description != null && description.isNotEmpty)
          'description': description,
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: DioMediaType.parse(ClinicalFile.mimeFor(fileName)),
        ),
      });

      final response = await dio.post<Map<String, dynamic>>(
        '/phr/documents',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      final data = _extractEnvelopeData(response);
      return DocumentReferenceModel.fromJson(
        data is Map<String, dynamic> ? data : response.data ?? {},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<DocumentDownloadPayload> downloadDocument(
    String id, {
    String? downloadUrl,
  }) async {
    try {
      var requestPath = '/phr/documents/$id/download';
      if (downloadUrl != null && downloadUrl.isNotEmpty) {
        if (downloadUrl.startsWith('/v1/')) {
          requestPath = downloadUrl.substring(3);
        } else if (downloadUrl.startsWith('/')) {
          requestPath = downloadUrl;
        }
      }

      final response = await dio.get<List<int>>(
        requestPath,
        options: Options(responseType: ResponseType.bytes),
      );
      final rawBytes = response.data;
      if (rawBytes == null || rawBytes.isEmpty) {
        throw Exception('Document binary payload is empty.');
      }

      final rawContentType =
          response.headers.value('content-type') ?? 'application/octet-stream';
      final normalizedType = rawContentType
          .split(';')
          .first
          .trim()
          .toLowerCase();
      final disposition = response.headers.value('content-disposition') ?? '';
      final match = RegExp('filename="([^"]+)"').firstMatch(disposition);
      final fileName = match?.group(1) ?? 'document';

      return DocumentDownloadPayload(
        bytes: Uint8List.fromList(rawBytes),
        contentType: normalizedType,
        fileName: fileName,
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }
}

/// Provider for [PhrRemoteDataSource].
final phrRemoteDataSourceProvider = Provider<PhrRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return PhrRemoteDataSourceImpl(dio);
});
