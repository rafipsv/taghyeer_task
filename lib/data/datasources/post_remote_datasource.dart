import 'package:dio/dio.dart';
import 'package:taghyeer_task/core/constants/api_endpoints.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';
import 'package:taghyeer_task/core/network/network_info.dart';
import 'package:taghyeer_task/data/models/post_model.dart';

abstract class PostRemoteDataSource {
  Future<List<PostModel>> getPosts({
    required int limit,
    required int skip,
  });

  Future<PostModel> getPostById(int id);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final Dio _dio;
  final NetworkInfo _networkInfo;

  PostRemoteDataSourceImpl(this._dio, this._networkInfo);

  @override
  Future<List<PostModel>> getPosts({
    required int limit,
    required int skip,
  }) async {
    await _networkInfo.checkConnection();

    try {
      final response = await _dio.get(
        ApiEndpoints.posts,
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> postsJson = response.data['posts'] ?? [];
        return postsJson.map((json) => PostModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to load posts',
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
        message: e.response?.data['message'] ?? 'Failed to load posts',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PostModel> getPostById(int id) async {
    await _networkInfo.checkConnection();

    try {
      final response = await _dio.get('${ApiEndpoints.posts}/$id');

      if (response.statusCode == 200) {
        return PostModel.fromJson(response.data);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to load post',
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
        message: e.response?.data['message'] ?? 'Failed to load post',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
