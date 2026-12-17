import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/consent/data/consent_remote_data_source.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:healthdastaan/features/consent/data/models/shared_patient_model.dart';
import 'package:healthdastaan/features/consent/domain/consent_repository.dart';

/// Implementation of [ConsentRepository] wiring remote APIs with domain requirements.
class ConsentRepositoryImpl implements ConsentRepository {
  ConsentRepositoryImpl(this._remoteDataSource);

  final ConsentRemoteDataSource _remoteDataSource;

  @override
  Future<ConsentModel> grantConsent({
    required String granteeType,
    required String granteeId,
    required String dataType,
    required String purpose,
    required String periodEnd,
    String accessType = 'read',
    String? periodStart,
    String? notes,
  }) {
    final body = <String, dynamic>{
      'granteeType': granteeType,
      'granteeId': granteeId.trim(),
      'dataType': dataType,
      'accessType': accessType,
      'purpose': purpose,
      'periodEnd': periodEnd,
      if (periodStart?.isNotEmpty ?? false) 'periodStart': periodStart,
      if (notes?.trim().isNotEmpty ?? false) 'notes': notes!.trim(),
    };
    return _remoteDataSource.grantConsent(body);
  }

  @override
  Future<ConsentPaginatedList<ConsentModel>> getMyConsents({
    String? status,
    String? granteeType,
    String? dataType,
    String? purpose,
    int page = 1,
    int limit = 20,
  }) {
    return _remoteDataSource.getMyConsents(
      status: status,
      granteeType: granteeType,
      dataType: dataType,
      purpose: purpose,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<ConsentModel> withdrawConsent(
    String id, {
    String? withdrawnReason,
  }) {
    final body = <String, dynamic>{
      if (withdrawnReason?.trim().isNotEmpty ?? false)
        'withdrawnReason': withdrawnReason!.trim(),
    };
    return _remoteDataSource.withdrawConsent(id, body);
  }

  @override
  Future<ConsentPaginatedList<ConsentModel>> getReceivedConsents({
    String? status,
    int page = 1,
    int limit = 20,
  }) {
    return _remoteDataSource.getReceivedConsents(
      status: status,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<ConsentPaginatedList<AccessLogModel>> getAccessLog({
    String? actionCode,
    String? outcome,
    int page = 1,
    int limit = 20,
  }) {
    return _remoteDataSource.getAccessLog(
      actionCode: actionCode,
      outcome: outcome,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<List<DirectoryPractitionerModel>> getDirectoryPractitioners({
    String? search,
    String? category,
  }) {
    return _remoteDataSource.getDirectoryPractitioners(
      search: search,
      category: category,
    );
  }

  @override
  Future<List<SharedPatientModel>> getSharedPatients() {
    return _remoteDataSource.getSharedPatients();
  }

  @override
  Future<SharedPatientSummaryModel> getSharedPatientSummary(String patientId) {
    return _remoteDataSource.getSharedPatientSummary(patientId);
  }
}

/// Provider for [ConsentRepository].
final consentRepositoryProvider = Provider<ConsentRepository>((ref) {
  final remote = ref.watch(consentRemoteDataSourceProvider);
  return ConsentRepositoryImpl(remote);
});
