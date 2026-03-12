import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/core/utils/app_utils.dart';
import 'package:taghyeer_task/data/datasources/post_remote_datasource.dart';
import 'package:taghyeer_task/domain/entities/post.dart';
import 'package:taghyeer_task/domain/repositories/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource _remoteDataSource;

  PostRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Post>>> getPosts({
    required int limit,
    required int skip,
  }) async {
    try {
      final posts = await _remoteDataSource.getPosts(
        limit: limit,
        skip: skip,
      );
      return Right(posts);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Post>> getPostById(int id) async {
    try {
      final post = await _remoteDataSource.getPostById(id);
      return Right(post);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
