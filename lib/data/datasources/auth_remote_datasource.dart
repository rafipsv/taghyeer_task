import 'package:dio/dio.dart';
import 'package:taghyeer_task/core/constants/api_endpoints.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';
import 'package:taghyeer_task/core/network/network_info.dart';
import 'package:taghyeer_task/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String username,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  final NetworkInfo _networkInfo;

  AuthRemoteDataSourceImpl(this._dio, this._networkInfo);

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    // Check network connectivity
    await _networkInfo.checkConnection();

    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 30,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Login failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw const NetworkException(
          message: 'No internet connection. Please check your network.',
        );
      }
      throw ServerException(
        message: e.response?.data['message'] ?? 'Login failed',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
