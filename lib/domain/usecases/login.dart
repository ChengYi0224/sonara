import '../entities/token.dart';
import '../repositories/i_auth_repository.dart';

class Login {
  final IAuthRepository repository;

  const Login(this.repository);

  Future<Token> call({
    required String username,
    required String password,
  }) async {
    final trimmedUser = username.trim();
    final trimmedPass = password.trim();

    if (trimmedUser.isEmpty || trimmedPass.isEmpty) {
      throw ArgumentError('Username and password cannot be empty');
    }

    return await repository.login(
      username: trimmedUser,
      password: trimmedPass,
    );
  }
}
