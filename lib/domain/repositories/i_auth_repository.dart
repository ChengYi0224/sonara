import '../entities/system_status.dart';
import '../entities/token.dart';
import '../entities/user.dart';

abstract class IAuthRepository {
  Future<Token> login({
    required String username,
    required String password,
  });

  /// 用 Google 簽發的 ID Token 登入；後端會依信箱對應到既有帳號或建立新帳號。
  Future<Token> loginWithGoogle(String idToken);

  Future<User> register({
    required String username,
    required String password,
    String? email,
    String? displayName,
  });

  Future<User> getMe();

  Future<SystemStatus> getStatus();

  Future<void> logout();

  Future<String?> getAccessToken();

  Future<bool> isAuthenticated();
}
