import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementation of AuthRepository
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  final SecureStorageService _secureStorage;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
    required SecureStorageService secureStorage,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _networkInfo = networkInfo,
       _secureStorage = secureStorage;

  @override
  Future<Either<Failure, User>> login(LoginParams params) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final result = await _remoteDataSource.login(email: params.email, password: params.password);

      // Save tokens
      await _secureStorage.saveAccessToken(result.accessToken);
      if (result.refreshToken != null) {
        await _secureStorage.saveRefreshToken(result.refreshToken!);
      }

      // Cache user locally
      await _localDataSource.cacheUser(result.user);

      return Right(result.user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> register(RegisterParams params) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final result = await _remoteDataSource.register(
        email: params.email,
        password: params.password,
        displayName: params.displayName,
      );

      // Save tokens
      await _secureStorage.saveAccessToken(result.accessToken);
      if (result.refreshToken != null) {
        await _secureStorage.saveRefreshToken(result.refreshToken!);
      }

      // Cache user locally
      await _localDataSource.cacheUser(result.user);

      return Right(result.user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Try to logout from server
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.logout();
      }

      // Clear local data
      await _secureStorage.clearAuthData();
      await _localDataSource.clearUser();

      return const Right(null);
    } catch (e) {
      // Clear local data even if server logout fails
      await _secureStorage.clearAuthData();
      await _localDataSource.clearUser();
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      // Check for cached user first
      final cachedUser = await _localDataSource.getCachedUser();

      if (cachedUser != null) {
        // If online, verify with server
        if (await _networkInfo.isConnected) {
          try {
            final serverUser = await _remoteDataSource.getCurrentUser();
            await _localDataSource.cacheUser(serverUser);
            return Right(serverUser);
          } catch (_) {
            // Return cached user if server fails
            return Right(cachedUser);
          }
        }
        return Right(cachedUser);
      }

      // No cached user, try server
      if (await _networkInfo.isConnected) {
        final user = await _remoteDataSource.getCurrentUser();
        await _localDataSource.cacheUser(user);
        return Right(user);
      }

      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _secureStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> verifyEmail(String token) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.verifyEmail(token);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken == null) {
        return const Left(AuthenticationFailure(message: 'No refresh token'));
      }

      final newToken = await _remoteDataSource.refreshToken(refreshToken);
      await _secureStorage.saveAccessToken(newToken);
      return Right(newToken);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile({String? displayName, String? photoUrl}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final user = await _remoteDataSource.updateProfile(
        displayName: displayName,
        photoUrl: photoUrl,
      );
      await _localDataSource.cacheUser(user);
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.deleteAccount();
      await _secureStorage.clearAuthData();
      await _localDataSource.clearUser();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  // ═══════════════════════════════════════════════════════════
  // SOCIAL AUTHENTICATION
  // ═══════════════════════════════════════════════════════════

  @override
  Future<Either<Failure, User>> signInWithGoogle() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final result = await _remoteDataSource.signInWithGoogle();

      if (result == null) {
        return const Left(CancelledFailure(message: 'Sign-in cancelled by user'));
      }

      // Save tokens
      await _secureStorage.saveAccessToken(result.accessToken);
      if (result.refreshToken != null) {
        await _secureStorage.saveRefreshToken(result.refreshToken!);
      }

      // Cache user locally
      await _localDataSource.cacheUser(result.user);

      return Right(result.user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(AuthenticationFailure(message: 'Google sign-in failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithApple() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final result = await _remoteDataSource.signInWithApple();

      if (result == null) {
        return const Left(CancelledFailure(message: 'Sign-in cancelled by user'));
      }

      // Save tokens
      await _secureStorage.saveAccessToken(result.accessToken);
      if (result.refreshToken != null) {
        await _secureStorage.saveRefreshToken(result.refreshToken!);
      }

      // Cache user locally
      await _localDataSource.cacheUser(result.user);

      return Right(result.user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(AuthenticationFailure(message: 'Apple sign-in failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithSocialProvider(SocialAuthParams params) async {
    // Generic social provider sign-in
    // Can be extended to support more providers in the future
    switch (params.provider) {
      case AuthProvider.google:
        return signInWithGoogle();
      case AuthProvider.apple:
        return signInWithApple();
      default:
        return Left(ValidationFailure(message: 'Unsupported provider: ${params.provider}'));
    }
  }

  @override
  Future<Either<Failure, User>> linkGoogleAccount() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final result = await _remoteDataSource.linkGoogleAccount();

      if (result == null) {
        return const Left(CancelledFailure(message: 'Account linking cancelled'));
      }

      // Update cached user
      await _localDataSource.cacheUser(result.user);

      return Right(result.user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(AuthenticationFailure(message: 'Failed to link Google account: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> linkAppleAccount() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final result = await _remoteDataSource.linkAppleAccount();

      if (result == null) {
        return const Left(CancelledFailure(message: 'Account linking cancelled'));
      }

      // Update cached user
      await _localDataSource.cacheUser(result.user);

      return Right(result.user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(AuthenticationFailure(message: 'Failed to link Apple account: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> unlinkProvider(AuthProvider provider) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await _remoteDataSource.unlinkProvider(provider);

      // Refresh cached user
      final currentUser = await _localDataSource.getCachedUser();
      if (currentUser != null) {
        await _localDataSource.cacheUser(currentUser);
      }

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode.toString()));
    } catch (e) {
      return Left(AuthenticationFailure(message: 'Failed to unlink provider: ${e.toString()}'));
    }
  }
}

/// Server exception for API errors
class ServerException implements Exception {
  final String message;
  final int statusCode;

  ServerException({required this.message, this.statusCode = 500});
}

/// Network exception
class NetworkException implements Exception {}
