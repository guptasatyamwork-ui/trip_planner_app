import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import 'splash_controller.dart';

class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.textWhite.withOpacity(0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.flight_takeoff,
                  size: 56, color: AppColors.textWhite),
            ),
            const SizedBox(height: 24),
            Text('SmartTrip', style: AppTextStyles.whiteHeading.copyWith(fontSize: 32)),
            const SizedBox(height: 8),
            Text('Plan Smarter, Travel Better',
                style: AppTextStyles.white.copyWith(
                    color: AppColors.textWhite.withOpacity(0.8), fontSize: 14)),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              color: AppColors.textWhite,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}
