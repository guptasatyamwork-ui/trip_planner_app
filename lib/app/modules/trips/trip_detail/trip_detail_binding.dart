import 'package:get/get.dart';
import '../../../data/repositories/trip_repository.dart';
import 'trip_detail_controller.dart';

class TripDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TripRepository());
    Get.lazyPut(() => TripDetailController());
  }
}
