import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:taghyeer_task/app/controllers/auth_controller.dart';
import 'package:taghyeer_task/app/controllers/product_controller.dart';
import 'package:taghyeer_task/app/controllers/post_controller.dart';
import 'package:taghyeer_task/app/controllers/settings_controller.dart';
import 'package:taghyeer_task/app/theme/theme_controller.dart';
import 'package:taghyeer_task/core/network/dio_client.dart';
import 'package:taghyeer_task/core/network/network_info.dart';
import 'package:taghyeer_task/data/datasources/auth_local_datasource.dart';
import 'package:taghyeer_task/data/datasources/auth_remote_datasource.dart';
import 'package:taghyeer_task/data/datasources/product_remote_datasource.dart';
import 'package:taghyeer_task/data/datasources/post_remote_datasource.dart';
import 'package:taghyeer_task/data/repositories/auth_repository_impl.dart';
import 'package:taghyeer_task/data/repositories/product_repository_impl.dart';
import 'package:taghyeer_task/data/repositories/post_repository_impl.dart';
import 'package:taghyeer_task/domain/repositories/auth_repository.dart';
import 'package:taghyeer_task/domain/repositories/product_repository.dart';
import 'package:taghyeer_task/domain/repositories/post_repository.dart';
import 'package:taghyeer_task/domain/usecases/login_usecase.dart';
import 'package:taghyeer_task/domain/usecases/get_products_usecase.dart';
import 'package:taghyeer_task/domain/usecases/get_posts_usecase.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core
    Get.lazyPut<DioClient>(() => DioClient());
    Get.lazyPut<Dio>(() => Get.find<DioClient>().dio);
    Get.lazyPut<GetStorage>(() => GetStorage());
    Get.lazyPut<Connectivity>(() => Connectivity());
    Get.lazyPut<NetworkInfo>(() => NetworkInfoImpl(Get.find()));

    // Theme Controller
    Get.lazyPut<ThemeController>(() => ThemeController());

    // Auth
    Get.lazyPut<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(Get.find()),
    );
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(Get.find<Dio>(), Get.find()),
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find(), Get.find()),
    );
    Get.lazyPut<LoginUseCase>(() => LoginUseCase(Get.find()));
    Get.lazyPut<AuthController>(() => AuthController(Get.find()));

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

    // Posts
    Get.lazyPut<PostRemoteDataSource>(
      () => PostRemoteDataSourceImpl(Get.find<Dio>(), Get.find()),
    );
    Get.lazyPut<PostRepository>(
      () => PostRepositoryImpl(Get.find()),
    );
    Get.lazyPut<GetPostsUseCase>(() => GetPostsUseCase(Get.find()));
    Get.lazyPut<PostController>(
      () => PostController(Get.find()),
    );

    // Settings
    Get.lazyPut<SettingsController>(
      () => SettingsController(Get.find(), Get.find(), Get.find()),
    );
  }
}
