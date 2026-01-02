import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/network_info.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';

part 'auth_providers.g.dart';

/// Provider for SharedPreferences
@Riverpod(keepAlive: true)
Future<SharedPreferences> sharedPrefs(Ref ref) async {
  return await SharedPreferences.getInstance();
}

/// Provider for AuthRemoteDataSource
@Riverpod(keepAlive: true)
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  // Use mock implementation for development
  // Replace with real implementation for production
  return MockAuthRemoteDataSource();
}

/// Provider for AuthLocalDataSource
@Riverpod(keepAlive: true)
Future<AuthLocalDataSource> authLocalDataSource(Ref ref) async {
  final prefs = await ref.watch(sharedPrefsProvider.future);
  return AuthLocalDataSourceImpl(prefs: prefs);
}

/// Provider for AuthRepository
@Riverpod(keepAlive: true)
Future<AuthRepository> authRepository(Ref ref) async {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final localDataSource = await ref.watch(authLocalDataSourceProvider.future);
  final networkInfo = ref.watch(networkInfoProvider);
  final secureStorage = ref.watch(secureStorageProvider);

  return AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
    networkInfo: networkInfo,
    secureStorage: secureStorage,
  );
}

/// Provider for LoginUseCase
@riverpod
Future<LoginUseCase> loginUseCase(Ref ref) async {
  final repository = await ref.watch(authRepositoryProvider.future);
  return LoginUseCase(repository: repository);
}

/// Provider for RegisterUseCase
@riverpod
Future<RegisterUseCase> registerUseCase(Ref ref) async {
  final repository = await ref.watch(authRepositoryProvider.future);
  return RegisterUseCase(repository: repository);
}

/// Provider for LogoutUseCase
@riverpod
Future<LogoutUseCase> logoutUseCase(Ref ref) async {
  final repository = await ref.watch(authRepositoryProvider.future);
  return LogoutUseCase(repository: repository);
}

/// Authentication state notifier
@Riverpod(keepAlive: true)
class AuthState extends _$AuthState {
  @override
  Future<AuthStatus> build() async {
    // Check if user is authenticated on app start
    final repository = await ref.watch(authRepositoryProvider.future);
    final isAuthenticated = await repository.isAuthenticated();

    if (isAuthenticated) {
      final userResult = await repository.getCurrentUser();
      return userResult.fold(
        (failure) => const AuthStatus.unauthenticated(),
        (user) => user != null
            ? AuthStatus.authenticated(user)
            : const AuthStatus.unauthenticated(),
      );
    }

    return const AuthStatus.unauthenticated();
  }

  /// Login user
  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();

    final loginUseCase = await ref.read(loginUseCaseProvider.future);
    final result = await loginUseCase(LoginParams(email: email, password: password));

    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (user) => AsyncValue.data(AuthStatus.authenticated(user)),
    );
  }

  /// Register user
  Future<void> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AsyncValue.loading();

    final registerUseCase = await ref.read(registerUseCaseProvider.future);
    final result = await registerUseCase(RegisterParams(
      email: email,
      password: password,
      displayName: displayName,
    ));

    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (user) => AsyncValue.data(AuthStatus.authenticated(user)),
    );
  }

  /// Logout user
  Future<void> logout() async {
    state = const AsyncValue.loading();

    final logoutUseCase = await ref.read(logoutUseCaseProvider.future);
    await logoutUseCase();

    state = const AsyncValue.data(AuthStatus.unauthenticated());
  }
}

/// Provider to check if user is authenticated
@riverpod
bool isAuthenticated(Ref ref) {
  final authState = ref.watch(authStateProvider);
  final status = authState.value;
  if (status == null) return false;
  
  return switch (status) {
    AuthStatusAuthenticated() => true,
    _ => false,
  };
}

/// Provider to get current user
@riverpod
User? currentUser(Ref ref) {
  final authState = ref.watch(authStateProvider);
  final status = authState.value;
  if (status == null) return null;
  
  return switch (status) {
    AuthStatusAuthenticated(:final user) => user,
    _ => null,
  };
}
