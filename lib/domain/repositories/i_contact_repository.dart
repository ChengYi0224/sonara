import '../entities/contact.dart';
import '../entities/contact_actions.dart';
import '../entities/memory_event.dart';

abstract class IContactRepository {
  Future<List<Contact>> getContacts({String? status});

  Future<Contact> getContact(int id);

  Future<Contact> updateContact(
    int id, {
    String? nickname,
    String? relationshipNote,
  });

  Future<List<MemoryEvent>> getEvents(int id);

  Future<TrackResult> trackContact(String igAccountId, {int limit = 1000});

  Future<ExtractResult> extractContact(int id);
}
