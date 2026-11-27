import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/contact_repository.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/memory_event.dart';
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

final contactSearchQueryProvider = StateProvider<String>((ref) => '');

final contactListProvider = FutureProvider.autoDispose<List<Contact>>((ref) async {
  final status = ref.watch(contactFilterStatusProvider);
  final useCase = ref.watch(getContactsUseCaseProvider);
  return await useCase(status: status);
});

/// 套用本地搜尋後的清單（搜尋不重打 API）。
final filteredContactsProvider =
    Provider.autoDispose<AsyncValue<List<Contact>>>((ref) {
  final query = ref.watch(contactSearchQueryProvider).trim().toLowerCase();
  return ref.watch(contactListProvider).whenData((contacts) {
    if (query.isEmpty) return contacts;
    return contacts.where((c) {
      return c.igAccountId.toLowerCase().contains(query) ||
          (c.displayName?.toLowerCase().contains(query) ?? false) ||
          (c.nickname?.toLowerCase().contains(query) ?? false);
    }).toList();
  });
});

final contactDetailProvider =
    FutureProvider.autoDispose.family<Contact, int>((ref, contactId) async {
  final useCase = ref.watch(getContactDetailUseCaseProvider);
  return await useCase(contactId);
});

final contactEventsProvider =
    FutureProvider.autoDispose.family<List<MemoryEvent>, int>((ref, contactId) async {
  final events = await ref.watch(contactRepositoryProvider).getEvents(contactId);
  return List.of(events)
    ..sort((a, b) {
      final at = a.startTime, bt = b.startTime;
      if (at == null && bt == null) return b.id.compareTo(a.id);
      if (at == null) return 1;
      if (bt == null) return -1;
      return bt.compareTo(at);
    });
});
