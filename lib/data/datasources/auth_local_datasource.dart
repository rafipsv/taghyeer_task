import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:taghyeer_task/core/constants/app_constants.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';
import 'package:taghyeer_task/data/models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<UserModel> getCachedUser();

  Future<void> cacheUser(UserModel user);

  Future<void> clearCachedUser();

  Future<bool> isLoggedIn();

  Future<String?> getToken();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final GetStorage _storage;

  AuthLocalDataSourceImpl(this._storage);

  @override
  Future<UserModel> getCachedUser() async {
    final userJson = _storage.read<String>(AppConstants.userKey);
    if (userJson != null) {
      final Map<String, dynamic> userMap = json.decode(userJson);
      return UserModel.fromJson(userMap);
    } else {
      throw const CacheException(message: 'No cached user found');
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    final userJson = json.encode(user.toJson());
    await _storage.write(AppConstants.userKey, userJson);
    if (user.token != null) {
      await _storage.write(AppConstants.tokenKey, user.token);
    }
  }

  @override
  Future<void> clearCachedUser() async {
    await _storage.remove(AppConstants.userKey);
    await _storage.remove(AppConstants.tokenKey);
  }

  @override
  Future<bool> isLoggedIn() async {
    final userJson = _storage.read<String>(AppConstants.userKey);
    return userJson != null;
  }

  @override
  Future<String?> getToken() async {
    return _storage.read<String>(AppConstants.tokenKey);
  }
}
