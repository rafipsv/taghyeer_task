import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/domain/entities/product.dart';
import 'package:taghyeer_task/domain/repositories/product_repository.dart';

class GetProductsUseCase {
  final ProductRepository _repository;

  GetProductsUseCase(this._repository);

  Future<Either<Failure, List<Product>>> call({
    required int limit,
    required int skip,
  }) {
    return _repository.getProducts(limit: limit, skip: skip);
  }
}

class GetProductByIdUseCase {
  final ProductRepository _repository;

  GetProductByIdUseCase(this._repository);

  Future<Either<Failure, Product>> call(int id) {
    return _repository.getProductById(id);
  }
}
