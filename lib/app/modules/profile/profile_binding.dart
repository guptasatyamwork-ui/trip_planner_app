import 'package:get/get.dart';
import 'package:smarttrip_planner/app/core/services/firebase_service.dart';
import 'package:smarttrip_planner/app/data/repositories/auth_repository.dart';
import 'package:smarttrip_planner/app/data/repositories/trip_repository.dart';
import 'profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FirebaseService());
    Get.lazyPut(() => AuthRepository());
    Get.lazyPut(() => TripRepository());
    Get.lazyPut(() => ProfileController());
  }
}
