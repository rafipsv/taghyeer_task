import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taghyeer_task/app/controllers/settings_controller.dart';
import 'package:taghyeer_task/presentation/widgets/settings/logout_tile.dart';
import 'package:taghyeer_task/presentation/widgets/settings/theme_toggle_tile.dart';
import 'package:taghyeer_task/presentation/widgets/settings/user_profile_card.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info Section
            Obx(() => UserProfileCard(user: controller.currentUser)),
            const SizedBox(height: 24),
            // Theme Section
            Obx(
              () => ThemeToggleTile(
                isDarkMode: controller.isDarkMode,
                onToggle: controller.toggleTheme,
              ),
            ),
            const SizedBox(height: 24),
            // Logout Section
            Obx(
              () => LogoutTile(
                isLoggingOut: controller.isLoggingOut,
                onLogout: controller.logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
