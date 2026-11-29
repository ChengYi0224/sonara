import '../../core/network/api_client.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/contact_actions.dart';
import '../../domain/entities/memory_event.dart';
import '../../domain/repositories/i_contact_repository.dart';
import '../models/action_models.dart';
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

  @override
  Future<List<MemoryEvent>> getEvents(int id) async {
    final models = await apiClient.getContactEvents(id);
    return models.map((m) => m.toDomain()).toList();
  }

  @override
  Future<TrackResult> trackContact(String igAccountId, {int limit = 1000}) async {
    final model = await apiClient.trackContact(
      TrackRequestModel(igAccountId: igAccountId, limit: limit),
    );
    return model.toDomain();
  }

  @override
  Future<ContactRefresh> startRefresh(int id) async {
    return (await apiClient.startContactRefresh(id)).toDomain();
  }

  @override
  Future<ContactRefresh> refreshStatus(int id) async {
    return (await apiClient.getContactRefresh(id)).toDomain();
  }
}
