import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  });

  Future<Either<Failure, User>> getCachedUser();

  Future<Either<Failure, void>> cacheUser(User user);

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, bool>> isLoggedIn();
}
