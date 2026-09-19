import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/contact_repository.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/i_contact_repository.dart';
import '../../domain/usecases/get_contact_detail.dart';
import '../../domain/usecases/get_contacts.dart';
import 'core_providers.dart';

final contactRepositoryProvider = Provider<IContactRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ContactRepository(apiClient: apiClient);
});

final getContactsUseCaseProvider = Provider<GetContacts>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return GetContacts(repository);
});

final getContactDetailUseCaseProvider = Provider<GetContactDetail>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return GetContactDetail(repository);
});

final contactFilterStatusProvider = StateProvider<String?>((ref) => null);

final contactListProvider = FutureProvider.autoDispose<List<Contact>>((ref) async {
  final status = ref.watch(contactFilterStatusProvider);
  final useCase = ref.watch(getContactsUseCaseProvider);
  return await useCase(status: status);
});

final contactDetailProvider =
    FutureProvider.autoDispose.family<Contact, int>((ref, contactId) async {
  final useCase = ref.watch(getContactDetailUseCaseProvider);
  return await useCase(contactId);
});
