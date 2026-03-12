import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:taghyeer_task/core/constants/app_constants.dart';

class ThemeController extends GetxController {
  final _storage = GetStorage();

  final _themeMode = ThemeMode.light.obs;

  ThemeMode get themeMode => _themeMode.value;

  bool get isDarkMode => _themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  void _loadTheme() {
    final themeString = _storage.read<String>(AppConstants.themeKey);
    if (themeString != null) {
      _themeMode.value =
          themeString == 'dark' ? ThemeMode.dark : ThemeMode.light;
      Get.changeThemeMode(_themeMode.value);
    }
  }

  void toggleTheme() {
    if (_themeMode.value == ThemeMode.light) {
      _themeMode.value = ThemeMode.dark;
      _storage.write(AppConstants.themeKey, 'dark');
    } else {
      _themeMode.value = ThemeMode.light;
      _storage.write(AppConstants.themeKey, 'light');
    }
    Get.changeThemeMode(_themeMode.value);
    update();
  }

  void setTheme(ThemeMode mode) {
    _themeMode.value = mode;
    _storage.write(
        AppConstants.themeKey, mode == ThemeMode.dark ? 'dark' : 'light');
    Get.changeThemeMode(_themeMode.value);
    update();
  }
}
