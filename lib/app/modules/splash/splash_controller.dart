import 'package:get/get.dart';
import '../../core/services/firebase_service.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    print('✅ SplashController started');
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    try {
      final firebase = Get.find<FirebaseService>();
      if (firebase.currentUser != null) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (e) {
      print('❌ Navigation error: $e');
      Get.offAllNamed(AppRoutes.login);
    }
  }
} 