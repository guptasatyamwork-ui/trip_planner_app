import 'package:get/get.dart';
import '../../../core/services/firebase_service.dart';
import '../../../data/repositories/trip_repository.dart';
import 'create_trip_controller.dart';

class CreateTripBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FirebaseService());
    Get.lazyPut(() => TripRepository());
    Get.lazyPut(() => CreateTripController());
  }
}
