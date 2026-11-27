import '../../core/network/api_client.dart';
import '../../domain/entities/memory_profile.dart';
import '../../domain/repositories/i_memory_profile_repository.dart';
import '../models/memory_profile_model.dart';

class MemoryProfileRepository implements IMemoryProfileRepository {
  final ApiClient apiClient;

  const MemoryProfileRepository({required this.apiClient});

  @override
  Future<MemoryProfile> getProfile() async => (await apiClient.getMemoryProfile()).toDomain();

  @override
  Future<MemoryProfile> saveProfile(String content) async =>
      (await apiClient.updateMemoryProfile(MemoryProfileUpdateRequest(content: content))).toDomain();
}
