import '../constants/app_strings.dart';

class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errorRequired;
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.isEmpty) return AppStrings.errorRequired;
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) return AppStrings.errorEmail;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return AppStrings.errorRequired;
    if (value.length < 6) return AppStrings.errorPassword;
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return AppStrings.errorRequired;
    if (value != original) return AppStrings.errorPasswordMatch;
    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.isEmpty) return AppStrings.errorRequired;
    if (double.tryParse(value) == null) return 'Enter a valid amount';
    return null;
  }
}
