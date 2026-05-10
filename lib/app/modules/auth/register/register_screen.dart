import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/common_widgets.dart';
import 'register_controller.dart';

class RegisterScreen extends GetView<RegisterController> {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Account', style: AppTextStyles.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
          onPressed: Get.back,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join SmartTrip', style: AppTextStyles.heading),
                const SizedBox(height: 8),
                Text('Create an account to start planning',
                    style: AppTextStyles.bodySecondary),
                const SizedBox(height: 32),
                AppTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: controller.nameCtrl,
                  validator: Validators.required,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Email',
                  hint: 'Enter your email',
                  controller: controller.emailCtrl,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                const SizedBox(height: 16),
                Obx(() => AppTextField(
                  label: 'Password',
                  hint: 'Create a password',
                  controller: controller.passwordCtrl,
                  validator: Validators.password,
                  obscureText: !controller.showPassword.value,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(controller.showPassword.value
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: controller.togglePassword,
                  ),
                )),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  controller: controller.confirmPasswordCtrl,
                  validator: (v) => Validators.confirmPassword(
                      v, controller.passwordCtrl.text),
                  obscureText: true,
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
                const SizedBox(height: 32),
                Obx(() => AppButton(
                  label: 'Create Account',
                  onPressed: controller.register,
                  isLoading: controller.isLoading.value,
                )),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account? ',
                        style: AppTextStyles.bodySecondary),
                    GestureDetector(
                      onTap: controller.goToLogin,
                      child: Text('Sign In',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          )),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
