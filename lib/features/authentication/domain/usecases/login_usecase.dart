import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Login use case - handles user login business logic
class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase({required AuthRepository repository}) : _repository = repository;

  /// Execute login with validation
  Future<Either<Failure, User>> call(LoginParams params) async {
    // Validate email
    if (!_isValidEmail(params.email)) {
      return const Left(ValidationFailure(message: 'Please enter a valid email address'));
    }

    // Validate password
    if (params.password.isEmpty) {
      return const Left(ValidationFailure(message: 'Password cannot be empty'));
    }

    if (params.password.length < 6) {
      return const Left(ValidationFailure(message: 'Password must be at least 6 characters'));
    }

    // Execute login
    return await _repository.login(params);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
