import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/repositories/trip_repository.dart';
import '../../../routes/app_routes.dart';

class TripListController extends GetxController {
  final TripRepository _repo = Get.find();

  final trips = <TripModel>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTrips();
  }

  Future<void> fetchTrips() async {
    isLoading.value = true;
    try {
      trips.value = await _repo.getTrips();
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: AppColors.error, colorText: AppColors.textWhite);
    } finally {
      isLoading.value = false;
    }
  }

  List<TripModel> get filteredTrips {
    if (searchQuery.value.isEmpty) return trips;
    return trips.where((t) =>
        t.title.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
        t.destination.toLowerCase().contains(searchQuery.value.toLowerCase())).toList();
  }

  void goToDetail(TripModel trip) =>
      Get.toNamed(AppRoutes.tripDetail, arguments: trip);

  void goToCreate() => Get.toNamed(AppRoutes.createTrip);
}
