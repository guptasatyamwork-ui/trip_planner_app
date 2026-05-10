import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/repositories/trip_repository.dart';
import '../../../routes/app_routes.dart';

class TripDetailController extends GetxController {
  final TripRepository _repo = Get.find();

  late TripModel trip;
  final activities = <ActivityModel>[].obs;
  final expenses = <ExpenseModel>[].obs;
  final isLoading = false.obs;
  final selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    trip = Get.arguments as TripModel;
    fetchData();
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    try {
      activities.value = await _repo.getActivities(trip.id);
      expenses.value = await _repo.getExpenses(trip.id);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: AppColors.error, colorText: AppColors.textWhite);
    } finally {
      isLoading.value = false;
    }
  }

  double get totalSpent => expenses.fold(0.0, (sum, e) => sum + e.amount);

  Future<void> deleteTrip() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Trip?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Get.back(result: true),
            child:
                const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.deleteTrip(trip.id);
      Get.offAllNamed(AppRoutes.home);
    }
  }

  void goToItinerary() async {
    await Get.toNamed(AppRoutes.itinerary, arguments: trip); // ✅ await
    fetchData(); // ✅ wapas aane par refresh
  }

  void goToExpenses() async {
    await Get.toNamed(AppRoutes.expenses, arguments: trip); // ✅ await
    fetchData(); // ✅ wapas aane par refresh
  }
}
