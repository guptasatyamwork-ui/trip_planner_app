import 'package:get/get.dart';
import 'package:smarttrip_planner/app/data/repositories/trip_repository.dart';
import 'itinerary_controller.dart';

class ItineraryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TripRepository());
    Get.lazyPut(() => ItineraryController());
  }
}
