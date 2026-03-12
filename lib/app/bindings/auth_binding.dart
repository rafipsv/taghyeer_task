import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:taghyeer_task/app/controllers/auth_controller.dart';
import 'package:taghyeer_task/core/network/dio_client.dart';
import 'package:taghyeer_task/core/network/network_info.dart';
import 'package:taghyeer_task/data/datasources/auth_local_datasource.dart';
import 'package:taghyeer_task/data/datasources/auth_remote_datasource.dart';
import 'package:taghyeer_task/data/repositories/auth_repository_impl.dart';
import 'package:taghyeer_task/domain/repositories/auth_repository.dart';
import 'package:taghyeer_task/domain/usecases/login_usecase.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Core
    Get.lazyPut<DioClient>(() => DioClient());
    Get.lazyPut<Dio>(() => Get.find<DioClient>().dio);
    Get.lazyPut<GetStorage>(() => GetStorage());
    Get.lazyPut<Connectivity>(() => Connectivity());
    Get.lazyPut<NetworkInfo>(() => NetworkInfoImpl(Get.find()));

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
  }
}
