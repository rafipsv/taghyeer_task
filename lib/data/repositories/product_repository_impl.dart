import 'package:dartz/dartz.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';
import 'package:taghyeer_task/core/errors/failures.dart';
import 'package:taghyeer_task/core/utils/app_utils.dart';
import 'package:taghyeer_task/data/datasources/product_remote_datasource.dart';
import 'package:taghyeer_task/domain/entities/product.dart';
import 'package:taghyeer_task/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;

  ProductRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    required int limit,
    required int skip,
  }) async {
    try {
      final products = await _remoteDataSource.getProducts(
        limit: limit,
        skip: skip,
      );
      return Right(products);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(int id) async {
    try {
      final product = await _remoteDataSource.getProductById(id);
      return Right(product);
    } on AppException catch (e) {
      return Left(AppUtils.exceptionToFailure(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
