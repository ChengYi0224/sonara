import '../entities/memory_profile.dart';

abstract class IMemoryProfileRepository {
  Future<MemoryProfile> getProfile();
  Future<MemoryProfile> saveProfile(String content);
}
