import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/network/api_client.dart';
import '../../core/network/interceptors/auth_interceptor.dart';
import '../../domain/entities/system_status.dart';
import '../../domain/entities/token.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../models/auth_request_model.dart';
import '../models/user_model.dart';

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
  Future<Token> loginWithGoogle(String idToken) async {
    final model = await apiClient.loginWithGoogle(GoogleAuthRequest(idToken: idToken));
    await storage.write(key: AuthInterceptor.tokenKey, value: model.accessToken);
    return model.toDomain();
  }

  @override
  Future<User> register({
    required String username,
    required String password,
    String? email,
    String? displayName,
  }) async {
    final model = await apiClient.register(
      RegisterRequestModel(
        username: username,
        password: password,
        email: email,
        displayName: displayName,
      ),
    );
    return model.toDomain();
  }

  @override
  Future<User> getMe() async => (await apiClient.getMe()).toDomain();

  @override
  Future<SystemStatus> getStatus() async =>
      (await apiClient.getStatus()).toDomain();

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
