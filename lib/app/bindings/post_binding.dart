import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:taghyeer_task/app/controllers/post_controller.dart';
import 'package:taghyeer_task/core/network/dio_client.dart';
import 'package:taghyeer_task/core/network/network_info.dart';
import 'package:taghyeer_task/data/datasources/post_remote_datasource.dart';
import 'package:taghyeer_task/data/repositories/post_repository_impl.dart';
import 'package:taghyeer_task/domain/repositories/post_repository.dart';
import 'package:taghyeer_task/domain/usecases/get_posts_usecase.dart';

class PostBinding extends Bindings {
  @override
  void dependencies() {
    // Core
    Get.lazyPut<DioClient>(() => DioClient());
    Get.lazyPut<Dio>(() => Get.find<DioClient>().dio);
    Get.lazyPut<Connectivity>(() => Connectivity());
    Get.lazyPut<NetworkInfo>(() => NetworkInfoImpl(Get.find()));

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
  }
}
