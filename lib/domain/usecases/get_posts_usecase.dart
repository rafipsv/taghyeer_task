import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/domain/entities/post.dart';
import 'package:taghyeer_task/domain/repositories/post_repository.dart';

class GetPostsUseCase {
  final PostRepository _repository;

  GetPostsUseCase(this._repository);

  Future<Either<Failure, List<Post>>> call({
    required int limit,
    required int skip,
  }) {
    return _repository.getPosts(limit: limit, skip: skip);
  }
}

class GetPostByIdUseCase {
  final PostRepository _repository;

  GetPostByIdUseCase(this._repository);

  Future<Either<Failure, Post>> call(int id) {
    return _repository.getPostById(id);
  }
}
