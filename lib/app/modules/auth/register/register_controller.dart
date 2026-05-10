import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';

class RegisterController extends GetxController {
  final AuthRepository _repo = Get.find();

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final showPassword = false.obs;

  void togglePassword() => showPassword.value = !showPassword.value;

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      await _repo.register(
        nameCtrl.text.trim(),
        emailCtrl.text.trim(),
        passwordCtrl.text.trim(),
      );
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar('Registration Failed', e.toString(),
          backgroundColor: AppColors.error, colorText: AppColors.textWhite);
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() => Get.back();

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.onClose();
  }
}
