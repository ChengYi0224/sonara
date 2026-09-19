import '../../core/network/api_client.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/i_contact_repository.dart';
import '../models/contact_model.dart';

class ContactRepository implements IContactRepository {
  final ApiClient apiClient;

  const ContactRepository({required this.apiClient});

  @override
  Future<List<Contact>> getContacts({String? status}) async {
    final models = await apiClient.getContacts(status: status);
    return models.map((m) => m.toDomain()).toList();
  }

  @override
  Future<Contact> getContact(int id) async {
    final model = await apiClient.getContact(id);
    return model.toDomain();
  }

  @override
  Future<Contact> updateContact(
    int id, {
    String? nickname,
    String? relationshipNote,
  }) async {
    final model = await apiClient.updateContact(
      id,
      ContactUpdateRequestModel(
        nickname: nickname,
        relationshipNote: relationshipNote,
      ),
    );
    return model.toDomain();
  }
}
