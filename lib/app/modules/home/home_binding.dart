import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/trip_repository.dart';
import 'home_controller.dart';
import '../trips/trip_list/trip_list_controller.dart';
import '../expenses/expenses_controller.dart';
import '../profile/profile_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // ✅ Don't re-register FirebaseService — already registered in main.dart
    Get.lazyPut(() => AuthRepository());
    Get.lazyPut(() => TripRepository());
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => TripListController());  
    Get.lazyPut(() => ExpensesController());   
    Get.lazyPut(() => ProfileController());    
  }
}