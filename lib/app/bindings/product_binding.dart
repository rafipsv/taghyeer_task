import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:taghyeer_task/app/controllers/product_controller.dart';
import 'package:taghyeer_task/core/network/dio_client.dart';
import 'package:taghyeer_task/core/network/network_info.dart';
import 'package:taghyeer_task/data/datasources/product_remote_datasource.dart';
import 'package:taghyeer_task/data/repositories/product_repository_impl.dart';
import 'package:taghyeer_task/domain/repositories/product_repository.dart';
import 'package:taghyeer_task/domain/usecases/get_products_usecase.dart';

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    // Core
    Get.lazyPut<DioClient>(() => DioClient());
    Get.lazyPut<Dio>(() => Get.find<DioClient>().dio);
    Get.lazyPut<Connectivity>(() => Connectivity());
    Get.lazyPut<NetworkInfo>(() => NetworkInfoImpl(Get.find()));

    // Products
    Get.lazyPut<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(Get.find<Dio>(), Get.find()),
    );
    Get.lazyPut<ProductRepository>(
      () => ProductRepositoryImpl(Get.find()),
    );
    Get.lazyPut<GetProductsUseCase>(() => GetProductsUseCase(Get.find()));
    Get.lazyPut<ProductController>(
      () => ProductController(Get.find()),
    );
  }
}
