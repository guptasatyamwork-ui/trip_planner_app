import 'package:get/get.dart';
import '../../data/models/trip_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/trip_repository.dart';

class HomeController extends GetxController {
  final TripRepository _tripRepo = Get.find();
  final AuthRepository _authRepo = Get.find();

  final currentIndex = 0.obs;
  final trips = <TripModel>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTrips();
  }

  @override
  void onResume() {
    onResume();
    fetchTrips(); 
  }

  void changeTab(int index) => currentIndex.value = index;

  Future<void> fetchTrips() async {
    isLoading.value = true;
    try {
      trips.value = await _tripRepo.getTrips();
    } catch (e) {
      print('HomeController fetchTrips error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<TripModel> get upcomingTrips =>
      trips.where((t) => t.isUpcoming || t.isOngoing).toList();

  int get totalTrips => trips.length;
}