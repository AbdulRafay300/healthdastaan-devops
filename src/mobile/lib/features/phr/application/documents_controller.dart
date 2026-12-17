import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/document_reference_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing document references list and multipart file uploads.
class DocumentsController extends AsyncNotifier<PhrPaginatedList<DocumentReferenceModel>> {
  @override
  Future<PhrPaginatedList<DocumentReferenceModel>> build() async {
    return _fetch();
  }

  Future<PhrPaginatedList<DocumentReferenceModel>> _fetch({int page = 1}) {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    return repository.getDocuments(page: page);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<DocumentReferenceModel> uploadDocument({
    required List<int> bytes,
    required String fileName,
    required String docType,
    String? description,
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    final doc = await repository.uploadDocument(
      bytes: bytes,
      fileName: fileName,
      docType: docType,
      description: description,
    );
    await refresh();
    return doc;
  }
}

/// Provider for [DocumentsController].
final documentsControllerProvider =
    AsyncNotifierProvider<DocumentsController, PhrPaginatedList<DocumentReferenceModel>>(
  DocumentsController.new,
);
