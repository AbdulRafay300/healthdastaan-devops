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

/// Abstract domain repository interface for patient health record (PHR) operations.
abstract class PhrRepository {
  Future<PhrPaginatedList<TimelineItemModel>> getTimeline({
    String? type,
    int page = 1,
  });

  Future<DocumentReferenceModel> getDocument(String id);

  Future<PatientProfileModel> getPatientProfile();
  Future<PatientProfileModel> updatePatientProfile({
    String? givenName,
    String? familyName,
    String? bloodType,
    String? gender,
  });
  Future<PatientIdentifierModel> addNationalIdentifier({
    required String value,
    String idType = 'cnic',
    String system = 'https://nadra.gov.pk/cnic',
  });

  Future<PhrPaginatedList<ObservationModel>> getObservations({
    String? category,
    String? code,
    int page = 1,
    int limit = 20,
  });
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
  });
  Future<ObservationModel> softDeleteObservation(String id);

  Future<PhrPaginatedList<ConditionModel>> getConditions({
    String? clinicalStatus,
    int page = 1,
    int limit = 20,
  });
  Future<ConditionModel> createCondition({
    required String code,
    required String codeDisplay,
    String clinicalStatus = 'active',
    String verificationStatus = 'confirmed',
    String? onsetDate,
  });
  Future<ConditionModel> resolveCondition(String id);

  Future<PhrPaginatedList<MedicationRequestModel>> getMedicationRequests({
    int page = 1,
    int limit = 20,
  });
  Future<PhrPaginatedList<MedicationStatementModel>> getMedicationStatements({
    int page = 1,
    int limit = 20,
  });
  Future<MedicationStatementModel> createMedicationStatement({
    required String code,
    required String codeDisplay,
    String? dosageText,
    String status = 'active',
  });

  Future<List<PatientContactModel>> getContacts();
  Future<PatientContactModel> createContact({
    required String name,
    required String relationship,
    required String phone,
  });
  Future<PatientContactModel> updateContact({
    required String id,
    String? name,
    String? relationship,
    String? phone,
  });
  Future<void> deleteContact(String id);

  Future<Map<String, dynamic>> exportFhirEverything();

  Future<PhrPaginatedList<AllergyModel>> getAllergies({
    int page = 1,
    int limit = 20,
  });
  Future<AllergyModel> createAllergy({
    required String substanceCode,
    required String substanceDisplay,
    String clinicalStatus = 'active',
    String severity = 'moderate',
    String? category,
    String? type,
    String? criticality,
    String? reaction,
  });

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
