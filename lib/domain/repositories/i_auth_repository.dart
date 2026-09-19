import '../entities/token.dart';

abstract class IAuthRepository {
  Future<Token> login({
    required String username,
    required String password,
  });

  Future<void> logout();

  Future<String?> getAccessToken();

  Future<bool> isAuthenticated();
}
