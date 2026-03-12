import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/core/utils/app_utils.dart';
import 'package:taghyeer_task/data/datasources/auth_local_datasource.dart';
import 'package:taghyeer_task/data/datasources/auth_remote_datasource.dart';
import 'package:taghyeer_task/data/models/user_model.dart';
import 'package:taghyeer_task/domain/entities/user.dart';
import 'package:taghyeer_task/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  }) async {
    try {
      final userModel = await _remoteDataSource.login(
        username: username,
        password: password,
      );
      await _localDataSource.cacheUser(userModel);
      return Right(userModel);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> getCachedUser() async {
    try {
      final userModel = await _localDataSource.getCachedUser();
      return Right(userModel);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cacheUser(User user) async {
    try {
      await _localDataSource.cacheUser(UserModel.fromEntity(user));
      return const Right(null);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _localDataSource.clearCachedUser();
      return const Right(null);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isLoggedIn() async {
    try {
      final loggedIn = await _localDataSource.isLoggedIn();
      return Right(loggedIn);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
