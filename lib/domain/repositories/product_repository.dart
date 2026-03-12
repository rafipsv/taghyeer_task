import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/domain/entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts({
    required int limit,
    required int skip,
  });

  Future<Either<Failure, Product>> getProductById(int id);
}
