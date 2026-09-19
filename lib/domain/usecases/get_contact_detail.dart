import '../entities/contact.dart';
import '../repositories/i_contact_repository.dart';

class GetContactDetail {
  final IContactRepository repository;

  const GetContactDetail(this.repository);

  Future<Contact> call(int id) async {
    return await repository.getContact(id);
  }
}
