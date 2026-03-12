import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/domain/entities/post.dart';

abstract class PostRepository {
  Future<Either<Failure, List<Post>>> getPosts({
    required int limit,
    required int skip,
  });

  Future<Either<Failure, Post>> getPostById(int id);
}
