import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/error_message.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/entities/system_status.dart';
import '../../domain/entities/token.dart';
import '../../domain/entities/user.dart';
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
  /// 啟動時讀取 secure storage 期間為 true，路由會停在 splash。
  final bool isInitializing;
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;
  final Token? token;

  const AuthState({
    this.isInitializing = false,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
    this.token,
  });

  AuthState copyWith({
    bool? isInitializing,
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    Token? token,
  }) {
    return AuthState(
      isInitializing: isInitializing ?? this.isInitializing,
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
  StreamSubscription<void>? _expiredSub;

  AuthNotifier({
    required this.loginUseCase,
    required this.authRepository,
    Stream<void>? sessionExpired,
  }) : super(const AuthState(isInitializing: true)) {
    _expiredSub = sessionExpired?.listen((_) {
      if (state.isAuthenticated) logout();
    });
    checkInitialAuth();
  }

  Future<void> checkInitialAuth() async {
    var isAuthed = false;
    try {
      isAuthed = await authRepository.isAuthenticated();
    } catch (_) {
      // secure storage 讀取失敗時視為未登入
    }
    if (!mounted) return;
    state = state.copyWith(isInitializing: false, isAuthenticated: isAuthed);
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
        errorMessage: statusCodeOf(e) == 401 ? '帳號或密碼錯誤' : describeError(e),
      );
      return false;
    }
  }

  Future<bool> loginWithGoogle(String idToken) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final token = await authRepository.loginWithGoogle(idToken);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        token: token,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: describeError(e));
      return false;
    }
  }

  /// 註冊成功後直接登入。
  Future<bool> register({
    required String username,
    required String password,
    String? email,
    String? displayName,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await authRepository.register(
        username: username.trim(),
        password: password,
        email: email,
        displayName: displayName,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: describeError(e));
      return false;
    }
    return login(username, password);
  }

  Future<void> logout() async {
    await authRepository.logout();
    state = const AuthState(isAuthenticated: false);
  }

  @override
  void dispose() {
    _expiredSub?.cancel();
    super.dispose();
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final loginUseCase = ref.watch(loginUseCaseProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  return AuthNotifier(
    loginUseCase: loginUseCase,
    authRepository: authRepo,
    sessionExpired: ref.watch(sessionExpiredProvider).stream,
  );
});

final currentUserProvider = FutureProvider.autoDispose<User>((ref) async {
  return ref.watch(authRepositoryProvider).getMe();
});

final systemStatusProvider = FutureProvider.autoDispose<SystemStatus>((ref) async {
  return ref.watch(authRepositoryProvider).getStatus();
});
