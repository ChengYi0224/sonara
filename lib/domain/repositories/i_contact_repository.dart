import '../entities/contact.dart';

abstract class IContactRepository {
  Future<List<Contact>> getContacts({String? status});

  Future<Contact> getContact(int id);

  Future<Contact> updateContact(
    int id, {
    String? nickname,
    String? relationshipNote,
  });
}
