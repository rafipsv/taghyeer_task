import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:taghyeer_task/app/routes/app_pages.dart';
import 'package:taghyeer_task/app/routes/app_routes.dart';
import 'package:taghyeer_task/app/theme/app_theme.dart';
import 'package:taghyeer_task/app/theme/theme_controller.dart';
import 'package:taghyeer_task/core/constants/app_constants.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetStorage
  await GetStorage.init();

  // Initialize Theme Controller
  final themeController = Get.put(ThemeController());

  // Check if user is already logged in
  final storage = GetStorage();
  final userJson = storage.read<String>(AppConstants.userKey);
  final initialRoute = userJson != null ? AppRoutes.main : AppRoutes.login;

  runApp(MyApp(
    initialRoute: initialRoute,
    themeController: themeController,
  ));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  final ThemeController themeController;

  const MyApp({
    super.key,
    required this.initialRoute,
    required this.themeController,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeController.themeMode,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      defaultTransition: Transition.fade,
    );
  }
}
