import 'package:get/get.dart';
import 'package:taghyeer_task/app/controllers/auth_controller.dart';
import 'package:taghyeer_task/app/routes/app_routes.dart';
import 'package:taghyeer_task/app/theme/theme_controller.dart';
import 'package:taghyeer_task/domain/entities/user.dart';
import 'package:taghyeer_task/domain/repositories/auth_repository.dart';

class SettingsController extends GetxController {
  final AuthRepository _authRepository;
  final ThemeController _themeController;
  final AuthController _authController;

  SettingsController(
    this._authRepository,
    this._themeController,
    this._authController,
  );

  // Observable variables
  final _isLoading = false.obs;
  final _isLoggingOut = false.obs;

  // Getters
  bool get isLoading => _isLoading.value;
  bool get isLoggingOut => _isLoggingOut.value;
  bool get isDarkMode => _themeController.isDarkMode;
  User? get currentUser => _authController.user;

  void toggleTheme() {
    _themeController.toggleTheme();
  }

  Future<void> logout() async {
    _isLoggingOut.value = true;

    final result = await _authRepository.logout();

    result.fold(
      (failure) {
        _isLoggingOut.value = false;
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (_) {
        _isLoggingOut.value = false;
        // Clear user data first
        _authController.clearUser();
        // Delete the old AuthController instance to ensure clean state
        Get.delete<AuthController>();
        // Navigate to login screen - AuthBinding will create fresh controller
        Get.offAllNamed(AppRoutes.login);
      },
    );
  }
}
