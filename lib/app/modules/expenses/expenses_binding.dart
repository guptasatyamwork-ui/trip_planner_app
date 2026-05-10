import 'package:get/get.dart';
import 'package:smarttrip_planner/app/data/repositories/trip_repository.dart';
import 'expenses_controller.dart';

class ExpensesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TripRepository());
    Get.lazyPut(() => ExpensesController());
  }
}
