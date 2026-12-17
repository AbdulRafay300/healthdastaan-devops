import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/data/models/auth_response_dto.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:healthdastaan/features/consent/data/models/shared_patient_model.dart';
import 'package:healthdastaan/features/phr/data/models/allergy_model.dart';
import 'package:healthdastaan/features/phr/data/models/condition_model.dart';
import 'package:healthdastaan/features/phr/data/models/medication_request_model.dart';
import 'package:healthdastaan/features/phr/data/models/medication_statement_model.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_contact_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/status/domain/health_status.dart';

void main() {
  group('OpenAPI Contract Model Parsing Tests', () {
    test('AuthResponseDto parses POST /v1/auth/login response', () {
      final dto = AuthResponseDto.fromJson({
        'accessToken': 'jwt.access.token',
        'refreshToken': 'refresh-uuid-123',
        'user': {
          'id': '11111111-1111-4111-8111-111111111111',
          'email': 'patient@test.local',
          'role': 'patient',
          'status': 'active',
        },
      });
      expect(dto.accessToken, 'jwt.access.token');
      expect(dto.refreshToken, 'refresh-uuid-123');
      expect(dto.user.role, 'patient');
    });

    test('PatientProfileModel parses GET /v1/phr/me response', () {
      final model = PatientProfileModel.fromJson(const <String, dynamic>{
        'id': '22222222-2222-4222-8222-222222222222',
        'givenName': 'Sara',
        'familyName': 'Khan',
        'gender': 'female',
        'bloodType': 'O+',
      });
      expect(model.givenName, 'Sara');
      expect(model.bloodType, 'O+');
    });

    test('ObservationModel parses POST /v1/phr/observations response', () {
      final model = ObservationModel.fromJson(const <String, dynamic>{
        'id': '33333333-3333-4333-8333-333333333333',
        'category': 'vital-signs',
        'code': '8867-4',
        'codeDisplay': 'Heart rate',
        'valueNumeric': 76,
        'unit': 'beats/minute',
        'effectiveTime': '2026-12-04T10:00:00.000Z',
      });
      expect(model.code, '8867-4');
      expect(model.valueNumeric, 76.0);
    });

    test('ConditionModel parses POST /v1/phr/conditions response', () {
      final model = ConditionModel.fromJson(const <String, dynamic>{
        'id': '44444444-4444-4444-8444-444444444444',
        'code': 'E11.9',
        'codeDisplay': 'Type 2 diabetes mellitus',
        'clinicalStatus': 'active',
      });
      expect(model.code, 'E11.9');
      expect(model.isActive, isTrue);
    });

    test('AllergyModel parses POST /v1/phr/allergies with category/type/criticality', () {
      final model = AllergyModel.fromJson(const <String, dynamic>{
        'id': '55555555-5555-4555-8555-555555555555',
        'substanceCode': '91936005',
        'substanceDisplay': 'Penicillin',
        'clinicalStatus': 'active',
        'severity': 'moderate',
        'category': 'medication',
        'type': 'allergy',
        'criticality': 'high',
        'reaction': 'Rash',
      });
      expect(model.category, 'medication');
      expect(model.type, 'allergy');
      expect(model.criticality, 'high');
    });

    test('MedicationStatementModel parses /v1/phr/medication-statements response', () {
      final model = MedicationStatementModel.fromJson(const <String, dynamic>{
        'id': '66666666-6666-4666-8666-666666666666',
        'code': '860975',
        'codeDisplay': 'Metformin 500mg',
        'dosageText': '1 tablet twice daily',
        'status': 'active',
      });
      expect(model.codeDisplay, 'Metformin 500mg');
      expect(model.isActive, isTrue);
    });

    test('MedicationRequestModel parses /v1/phr/medication-requests response', () {
      final model = MedicationRequestModel.fromJson(const <String, dynamic>{
        'id': '66666666-6666-4666-8666-666666666667',
        'code': '860975',
        'codeDisplay': 'Metformin 500mg',
        'status': 'active',
      });
      expect(model.codeDisplay, 'Metformin 500mg');
    });

    test('PatientContactModel parses /v1/phr/me/contacts response', () {
      final model = PatientContactModel.fromJson(const <String, dynamic>{
        'id': '77777777-7777-4777-8777-777777777777',
        'name': 'Zainab Khan',
        'relationship': 'sister',
        'phone': '+923001234567',
      });
      expect(model.name, 'Zainab Khan');
      expect(model.phone, '+923001234567');
    });

    test('ConsentModel parses /v1/consents with accessType read/write', () {
      final model = ConsentModel.fromJson(const <String, dynamic>{
        'id': '88888888-8888-4888-8888-888888888888',
        'patientId': '22222222-2222-4222-8222-222222222222',
        'granteeType': 'practitioner',
        'granteeId': '99999999-9999-4999-8999-999999999999',
        'dataType': 'vitals',
        'accessType': 'read',
        'purpose': 'treatment',
        'status': 'active',
        'periodStart': '2026-12-04T00:00:00.000Z',
        'periodEnd': '2026-12-11T00:00:00.000Z',
      });
      expect(model.accessType, 'read');
      expect(model.isActive, isTrue);
    });

    test('AccessLogModel parses /v1/access-log/me response', () {
      final model = AccessLogModel.fromJson(const <String, dynamic>{
        'id': 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        'actionCode': 'CONSENT_WITHDRAWN',
        'resourceType': 'Consent',
        'outcome': 'success',
        'recordedAt': '2026-12-04T12:00:00.000Z',
      });
      expect(model.actionCode, 'CONSENT_WITHDRAWN');
      expect(model.isGranted, isTrue);
    });

    test('SharedPatientModel & SharedPatientSummaryModel parse /v1/shared/patients/*', () {
      final patient = SharedPatientModel.fromJson(const <String, dynamic>{
        'patientId': '22222222-2222-4222-8222-222222222222',
        'minimalDemographics': <String, dynamic>{'fullName': 'Sara Khan', 'gender': 'female', 'age': 30},
        'consents': <Map<String, dynamic>>[
          <String, dynamic>{
            'dataType': 'vitals',
            'accessType': 'read',
            'purpose': 'treatment',
            'periodEnd': '2026-12-11T00:00:00.000Z',
          }
        ],
      });
      expect(patient.displayName, 'Sara Khan');
      expect(patient.consents.first.accessType, 'read');

      final summary = SharedPatientSummaryModel.fromJson(const <String, dynamic>{
        'patientId': '22222222-2222-4222-8222-222222222222',
        'allergies': <dynamic>[],
        'activeConditions': <dynamic>[],
        'latestVitals': <Map<String, dynamic>>[
          {'code': '8867-4', 'valueNumeric': 76, 'unit': 'beats/minute'},
        ],
        'currentMedications': <String, dynamic>{
          'statements': <dynamic>[],
          'prescriptions': <dynamic>[],
        },
      });
      expect(summary.latestVitals.length, 1);
    });

    test('DirectoryPractitionerModel parses /v1/directory/practitioners response', () {
      final doc = DirectoryPractitionerModel.fromJson(const <String, dynamic>{
        'id': '99999999-9999-4999-8999-999999999999',
        'givenName': 'Omar',
        'familyName': 'Siddiqui',
        'category': 'general_physician',
        'registrationNumber': 'PMDC-12345',
      });
      expect(doc.fullName, 'Omar Siddiqui');
      expect(doc.registrationNumber, 'PMDC-12345');
    });

    test('HealthStatus parses GET /v1/health response', () {
      final status = HealthStatus.fromApiResponse(const <String, dynamic>{
        'status': 'ok',
        'version': '1.0.0',
        'time': '2026-12-04T12:00:00.000Z',
        'db': 'ok',
        'ai': 'unconfigured',
      });
      expect(status.status, 'ok');
      expect(status.database, 'ok');
    });

    test('Urdu RTL localization is enabled', () {
      expect(AppLanguage.urdu.isRtl, isTrue);
      expect(AppLanguage.fromLocale(const Locale('ur')), AppLanguage.urdu);
    });
  });
}
