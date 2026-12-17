import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/patient_contact_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing patient emergency contacts via /v1/phr/me/contacts.
class ContactsController extends AsyncNotifier<List<PatientContactModel>> {
  @override
  Future<List<PatientContactModel>> build() async {
    return _fetch();
  }

  Future<List<PatientContactModel>> _fetch() {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    return repository.getContacts();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> addContact({
    required String name,
    required String relationship,
    required String phone,
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.createContact(
      name: name,
      relationship: relationship,
      phone: phone,
    );
    await refresh();
  }

  Future<void> updateContact({
    required String id,
    String? name,
    String? relationship,
    String? phone,
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.updateContact(
      id: id,
      name: name,
      relationship: relationship,
      phone: phone,
    );
    await refresh();
  }

  Future<void> deleteContact(String id) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.deleteContact(id);
    await refresh();
  }
}

final contactsControllerProvider =
    AsyncNotifierProvider<ContactsController, List<PatientContactModel>>(
  ContactsController.new,
);
