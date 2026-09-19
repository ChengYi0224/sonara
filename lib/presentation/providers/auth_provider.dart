import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import '../../domain/entities/token.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/usecases/login.dart';
import 'core_providers.dart';

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final storage = ref.watch(secureStorageProvider);
  return AuthRepository(apiClient: apiClient, storage: storage);
});

final loginUseCaseProvider = Provider<Login>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return Login(repository);
});

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;
  final Token? token;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
    this.token,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    Token? token,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      errorMessage: errorMessage,
      token: token ?? this.token,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Login loginUseCase;
  final IAuthRepository authRepository;

  AuthNotifier({
    required this.loginUseCase,
    required this.authRepository,
  }) : super(const AuthState()) {
    checkInitialAuth();
  }

  Future<void> checkInitialAuth() async {
    final isAuthed = await authRepository.isAuthenticated();
    state = state.copyWith(isAuthenticated: isAuthed);
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final token = await loginUseCase(
        username: username,
        password: password,
      );
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        token: token,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    state = const AuthState(isAuthenticated: false);
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final loginUseCase = ref.watch(loginUseCaseProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  return AuthNotifier(
    loginUseCase: loginUseCase,
    authRepository: authRepo,
  );
});
