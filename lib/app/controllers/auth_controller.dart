import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taghyeer_task/domain/entities/user.dart';
import 'package:taghyeer_task/domain/usecases/login_usecase.dart';

class AuthController extends GetxController {
  final LoginUseCase _loginUseCase;

  AuthController(this._loginUseCase);

  // Observable variables
  final _isLoading = false.obs;
  final _errorMessage = ''.obs;
  final _isLoggedIn = false.obs;
  final _user = Rxn<User>();

  // Text editing controllers - nullable to allow re-initialization
  TextEditingController? _usernameController;
  TextEditingController? _passwordController;

  // Getters for controllers that ensure they exist
  TextEditingController get usernameController {
    _usernameController ??= TextEditingController();
    return _usernameController!;
  }

  TextEditingController get passwordController {
    _passwordController ??= TextEditingController();
    return _passwordController!;
  }

  // Form key
  final loginFormKey = GlobalKey<FormState>();

  // Password visibility
  final _isPasswordVisible = false.obs;
  bool get isPasswordVisible => _isPasswordVisible.value;

  void togglePasswordVisibility() {
    _isPasswordVisible.value = !_isPasswordVisible.value;
  }

  // Getters
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  bool get isLoggedIn => _isLoggedIn.value;
  User? get user => _user.value;

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  @override
  void onClose() {
    // Don't dispose controllers here as they may be needed if user navigates back
    // Controllers will be disposed when AuthController itself is disposed
    super.onClose();
  }

  Future<void> checkAuthStatus() async {
    _isLoading.value = true;
    // This will be called to check if user is already logged in
    // Implementation will check local storage
    _isLoading.value = false;
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    _isLoading.value = true;
    _errorMessage.value = '';

    final result = await _loginUseCase(
      username: usernameController.text.trim(),
      password: passwordController.text,
    );

    result.fold(
      (failure) {
        _errorMessage.value = failure.message;
        _isLoading.value = false;
      },
      (user) {
        _user.value = user;
        _isLoggedIn.value = true;
        _isLoading.value = false;
        Get.offAllNamed('/main');
      },
    );
  }

  void setUser(User user) {
    _user.value = user;
    _isLoggedIn.value = true;
  }

  void clearUser() {
    _user.value = null;
    _isLoggedIn.value = false;
    // Clear text fields for next login
    _usernameController?.clear();
    _passwordController?.clear();
    _errorMessage.value = '';
  }

  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter username';
    }
    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter password';
    }
    if (value.length < 4) {
      return 'Password must be at least 4 characters';
    }
    return null;
  }
}
