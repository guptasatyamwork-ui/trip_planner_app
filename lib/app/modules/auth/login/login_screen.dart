import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/common_widgets.dart';
import 'login_controller.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.flight_takeoff,
                      color: AppColors.textWhite, size: 32),
                ),
                const SizedBox(height: 24),
                Text('Welcome Back!', style: AppTextStyles.heading),
                const SizedBox(height: 8),
                Text('Sign in to continue planning your adventures',
                    style: AppTextStyles.bodySecondary),
                const SizedBox(height: 40),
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
                  hint: 'Enter your password',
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
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: controller.forgotPassword,
                    child: Text('Forgot Password?',
                        style: AppTextStyles.body.copyWith(
                            color: AppColors.primary)),
                  ),
                ),
                const SizedBox(height: 24),
                Obx(() => AppButton(
                  label: 'Sign In',
                  onPressed: controller.login,
                  isLoading: controller.isLoading.value,
                )),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account? ",
                        style: AppTextStyles.bodySecondary),
                    GestureDetector(
                      onTap: controller.goToRegister,
                      child: Text('Sign Up',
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
