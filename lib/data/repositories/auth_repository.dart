import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/network/api_client.dart';
import '../../core/network/interceptors/auth_interceptor.dart';
import '../../domain/entities/token.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../models/auth_request_model.dart';

class AuthRepository implements IAuthRepository {
  final ApiClient apiClient;
  final FlutterSecureStorage storage;

  const AuthRepository({
    required this.apiClient,
    required this.storage,
  });

  @override
  Future<Token> login({
    required String username,
    required String password,
  }) async {
    final model = await apiClient.login(
      LoginRequest(username: username, password: password),
    );
    await storage.write(key: AuthInterceptor.tokenKey, value: model.accessToken);
    return model.toDomain();
  }

  @override
  Future<void> logout() async {
    await storage.delete(key: AuthInterceptor.tokenKey);
  }

  @override
  Future<String?> getAccessToken() async {
    return await storage.read(key: AuthInterceptor.tokenKey);
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
