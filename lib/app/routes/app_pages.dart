import 'package:get/get.dart';
import 'package:taghyeer_task/app/routes/app_routes.dart';
import 'package:taghyeer_task/app/bindings/auth_binding.dart';
import 'package:taghyeer_task/app/bindings/initial_binding.dart';
import 'package:taghyeer_task/app/bindings/product_binding.dart';
import 'package:taghyeer_task/app/bindings/post_binding.dart';
import 'package:taghyeer_task/presentation/screens/auth/login_screen.dart';
import 'package:taghyeer_task/presentation/screens/main/main_screen.dart';
import 'package:taghyeer_task/presentation/screens/products/products_screen.dart';
import 'package:taghyeer_task/presentation/screens/posts/posts_screen.dart';
import 'package:taghyeer_task/presentation/screens/settings/settings_screen.dart';

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      binding: InitialBinding(),
    ),
    GetPage(
      name: AppRoutes.products,
      page: () => const ProductsScreen(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: AppRoutes.posts,
      page: () => const PostsScreen(),
      binding: PostBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
    ),
  ];
}
