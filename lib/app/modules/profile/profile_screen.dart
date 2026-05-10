import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smarttrip_planner/app/core/constants/app_colors.dart';
import 'package:smarttrip_planner/app/core/constants/app_text_styles.dart';

import 'profile_controller.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profile', style: AppTextStyles.white),
        automaticallyImplyLeading: false,
        actions: [
          Obx(() => Switch(
                value: controller.isDarkMode.value,
                onChanged: (_) => controller.toggleTheme(),
                activeThumbColor: AppColors.accentLight,
              )),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final user = controller.user.value;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Avatar
              GestureDetector(
                onTap: controller.pickAvatar,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      backgroundImage: user?.avatar != null
                          ? CachedNetworkImageProvider(user!.avatar!)
                          : null,
                      child: user?.avatar == null
                          ? Text(
                              user?.name.isNotEmpty == true
                                  ? user!.name[0].toUpperCase()
                                  : 'U',
                              style: AppTextStyles.heading.copyWith(
                                  color: AppColors.primary, fontSize: 36),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: AppColors.textWhite, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(user?.name ?? 'User', style: AppTextStyles.heading2),
              const SizedBox(height: 4),
              Text(user?.email ?? '', style: AppTextStyles.bodySecondary),
              const SizedBox(height: 32),
              // Stats
              Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      label: 'Total Trips',
                      value: '${controller.totalTrips.value}',
                      icon: Icons.flight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Settings
              _SettingsTile(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                trailing: const Icon(Icons.chevron_right),
                onTap: controller.showNotifications, // ✅
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.help_outline,
                label: 'Help & Support',
                trailing: const Icon(Icons.chevron_right),
                onTap: controller.showHelp, // ✅
              ),
              const Divider(height: 1),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: controller.logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(value,
                style:
                    AppTextStyles.heading2.copyWith(color: AppColors.primary)),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: AppTextStyles.subtitle),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

