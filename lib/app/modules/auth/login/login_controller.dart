import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthRepository _repo = Get.find();

  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final showPassword = false.obs;

  void togglePassword() => showPassword.value = !showPassword.value;

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      await _repo.login(emailCtrl.text.trim(), passwordCtrl.text.trim());
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar('Login Failed', e.toString(),
          backgroundColor: AppColors.error, colorText: AppColors.textWhite);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> forgotPassword() async {
    if (emailCtrl.text.isEmpty) {
      Get.snackbar('Enter Email', 'Please enter your email first',
          backgroundColor: AppColors.warning, colorText: AppColors.textWhite);
      return;
    }
    try {
      await _repo.forgotPassword(emailCtrl.text.trim());
      Get.snackbar('Email Sent', 'Password reset email sent!',
          backgroundColor: AppColors.success, colorText: AppColors.textWhite);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: AppColors.error, colorText: AppColors.textWhite);
    }
  }

  void goToRegister() => Get.toNamed(AppRoutes.register);

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
