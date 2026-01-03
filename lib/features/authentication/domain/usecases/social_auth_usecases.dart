import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Sign in with Google use case
class SignInWithGoogleUseCase {
  final AuthRepository _repository;

  SignInWithGoogleUseCase(this._repository);

  Future<Either<Failure, User>> call() {
    return _repository.signInWithGoogle();
  }
}

/// Sign in with Apple use case
class SignInWithAppleUseCase {
  final AuthRepository _repository;

  SignInWithAppleUseCase(this._repository);

  Future<Either<Failure, User>> call() {
    return _repository.signInWithApple();
  }
}

/// Link Google account use case
class LinkGoogleAccountUseCase {
  final AuthRepository _repository;

  LinkGoogleAccountUseCase(this._repository);

  Future<Either<Failure, User>> call() {
    return _repository.linkGoogleAccount();
  }
}

/// Link Apple account use case
class LinkAppleAccountUseCase {
  final AuthRepository _repository;

  LinkAppleAccountUseCase(this._repository);

  Future<Either<Failure, User>> call() {
    return _repository.linkAppleAccount();
  }
}

/// Unlink provider use case
class UnlinkProviderUseCase {
  final AuthRepository _repository;

  UnlinkProviderUseCase(this._repository);

  Future<Either<Failure, void>> call(AuthProvider provider) {
    return _repository.unlinkProvider(provider);
  }
}
