import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:healthdastaan/features/phr/data/phr_remote_data_source.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

class PhrRepositoryImpl implements PhrRepository {
  PhrRepositoryImpl({required this.remoteDataSource});

  final PhrRemoteDataSource remoteDataSource;

  @override
  Future<PhrPaginatedList<TimelineItemModel>> getTimeline({
    String? type,
    int page = 1,
  }) => remoteDataSource.getTimeline(type: type, page: page);

  @override
  Future<DocumentReferenceModel> getDocument(String id) =>
      remoteDataSource.getDocument(id);

  @override
  Future<PatientProfileModel> getPatientProfile() {
    return remoteDataSource.getPatientProfile();
  }

  @override
  Future<PatientProfileModel> updatePatientProfile({
    String? givenName,
    String? familyName,
    String? bloodType,
    String? gender,
  }) {
    final body = <String, dynamic>{
      if (givenName?.trim().isNotEmpty ?? false) 'givenName': givenName!.trim(),
      if (familyName?.trim().isNotEmpty ?? false)
        'familyName': familyName!.trim(),
      if (bloodType?.trim().isNotEmpty ?? false) 'bloodType': bloodType!.trim(),
      if (gender?.trim().isNotEmpty ?? false) 'gender': gender!.trim(),
    };
    return remoteDataSource.updatePatientProfile(body);
  }

  @override
  Future<PatientIdentifierModel> addNationalIdentifier({
    required String value,
    String idType = 'cnic',
    String system = 'https://nadra.gov.pk/cnic',
  }) {
    final body = <String, dynamic>{
      'idType': idType,
      'system': system,
      'value': value.trim(),
    };
    return remoteDataSource.addPatientIdentifier(body);
  }

  @override
  Future<PhrPaginatedList<ObservationModel>> getObservations({
    String? category,
    String? code,
    int page = 1,
    int limit = 20,
  }) {
    return remoteDataSource.getObservations(
      category: category,
      code: code,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<ObservationModel> createObservation({
    required String category,
    required String code,
    required String codeDisplay,
    double? valueNumeric,
    String? valueString,
    String? unit,
    String? unitCode,
    String? codeSystem,
    String? effectiveTime,
    List<Map<String, dynamic>>? components,
  }) {
    final body = <String, dynamic>{
      'category': category,
      'code': code,
      'codeDisplay': codeDisplay,

      /// Ignore null-aware elements rule for map entry
      // ignore: use_null_aware_elements
      if (valueNumeric != null) 'valueNumeric': valueNumeric,
      if (valueString != null && valueString.isNotEmpty)
        'valueString': valueString,
      if (unit != null && unit.isNotEmpty) 'unit': unit,
      'unitCode': ?unitCode,
      'codeSystem': ?codeSystem,
      'effectiveTime': effectiveTime ?? DateTime.now().toIso8601String(),
      if (components != null && components.isNotEmpty) 'components': components,
    };
    return remoteDataSource.createObservation(body);
  }

  @override
  Future<ObservationModel> softDeleteObservation(String id) {
    return remoteDataSource.updateObservation(id, {'isActive': false});
  }

  @override
  Future<PhrPaginatedList<ConditionModel>> getConditions({
    String? clinicalStatus,
    int page = 1,
    int limit = 20,
  }) {
    return remoteDataSource.getConditions(
      clinicalStatus: clinicalStatus,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<ConditionModel> createCondition({
    required String code,
    required String codeDisplay,
    String clinicalStatus = 'active',
    String verificationStatus = 'confirmed',
    String? onsetDate,
  }) {
    final body = <String, dynamic>{
      'code': code,
      'codeDisplay': codeDisplay,
      'clinicalStatus': clinicalStatus,
      'verificationStatus': verificationStatus,
      if (onsetDate?.isNotEmpty ?? false) 'onsetDate': onsetDate,
    };
    return remoteDataSource.createCondition(body);
  }

  @override
  Future<ConditionModel> resolveCondition(String id) {
    return remoteDataSource.updateCondition(id, {
      'clinicalStatus': 'resolved',
      'abatementDate': DateTime.now().toIso8601String().substring(0, 10),
    });
  }

  @override
  Future<PhrPaginatedList<MedicationRequestModel>> getMedicationRequests({
    int page = 1,
    int limit = 20,
  }) {
    return remoteDataSource.getMedicationRequests(page: page, limit: limit);
  }

  @override
  Future<PhrPaginatedList<MedicationStatementModel>> getMedicationStatements({
    int page = 1,
    int limit = 20,
  }) {
    return remoteDataSource.getMedicationStatements(page: page, limit: limit);
  }

  @override
  Future<MedicationStatementModel> createMedicationStatement({
    required String code,
    required String codeDisplay,
    String? dosageText,
    String status = 'active',
  }) {
    final body = <String, dynamic>{
      'code': code,
      'codeDisplay': codeDisplay,
      if (dosageText != null && dosageText.isNotEmpty) 'dosageText': dosageText,
      'status': status,
    };
    return remoteDataSource.createMedicationStatement(body);
  }

  @override
  Future<List<PatientContactModel>> getContacts() {
    return remoteDataSource.getContacts();
  }

  @override
  Future<PatientContactModel> createContact({
    required String name,
    required String relationship,
    required String phone,
  }) {
    return remoteDataSource.createContact({
      'name': name.trim(),
      'relationship': relationship.trim(),
      'phone': phone.trim(),
    });
  }

  @override
  Future<PatientContactModel> updateContact({
    required String id,
    String? name,
    String? relationship,
    String? phone,
  }) {
    return remoteDataSource.updateContact(id, {
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (relationship != null && relationship.trim().isNotEmpty)
        'relationship': relationship.trim(),
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
    });
  }

  @override
  Future<void> deleteContact(String id) {
    return remoteDataSource.deleteContact(id);
  }

  @override
  Future<Map<String, dynamic>> exportFhirEverything() {
    return remoteDataSource.exportFhirEverything();
  }

  @override
  Future<PhrPaginatedList<AllergyModel>> getAllergies({
    int page = 1,
    int limit = 20,
  }) {
    return remoteDataSource.getAllergies(page: page, limit: limit);
  }

  @override
  Future<AllergyModel> createAllergy({
    required String substanceCode,
    required String substanceDisplay,
    String clinicalStatus = 'active',
    String severity = 'moderate',
    String? category,
    String? type,
    String? criticality,
    String? reaction,
  }) {
    final body = <String, dynamic>{
      'substanceCode': substanceCode,
      'substanceDisplay': substanceDisplay,
      'clinicalStatus': clinicalStatus,
      'severity': severity,
      if (category != null && category.isNotEmpty) 'category': category,
      if (type != null && type.isNotEmpty) 'type': type,
      if (criticality != null && criticality.isNotEmpty)
        'criticality': criticality,
      if (reaction != null && reaction.isNotEmpty) 'reaction': reaction,
    };
    return remoteDataSource.createAllergy(body);
  }

  @override
  Future<PhrPaginatedList<DocumentReferenceModel>> getDocuments({
    int page = 1,
    int limit = 20,
  }) {
    return remoteDataSource.getDocuments(page: page, limit: limit);
  }

  @override
  Future<DocumentReferenceModel> uploadDocument({
    required List<int> bytes,
    required String fileName,
    required String docType,
    String? description,
  }) {
    return remoteDataSource.uploadDocument(
      bytes: bytes,
      fileName: fileName,
      docType: docType,
      description: description,
    );
  }

  @override
  Future<DocumentDownloadPayload> downloadDocument(
    String id, {
    String? downloadUrl,
  }) {
    return remoteDataSource.downloadDocument(id, downloadUrl: downloadUrl);
  }
}

/// Provider for [PhrRepository].
final phrRepositoryProvider = Provider<PhrRepository>((ref) {
  final remoteDataSource = ref.watch(phrRemoteDataSourceProvider);
  return PhrRepositoryImpl(remoteDataSource: remoteDataSource);
});
