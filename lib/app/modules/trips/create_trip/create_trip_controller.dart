import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smarttrip_planner/app/modules/home/home_controller.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/firebase_service.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/repositories/trip_repository.dart';

class CreateTripController extends GetxController {
  final TripRepository _repo = Get.find();
  final FirebaseService _firebase = Get.find();

  final titleCtrl = TextEditingController();
  final destinationCtrl = TextEditingController();
  final budgetCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final startDate = Rx<DateTime?>(null);
  final endDate = Rx<DateTime?>(null);

  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) startDate.value = picked;
  }

  Future<void> pickEndDate(BuildContext context) async {
    final first = startDate.value ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: first.add(const Duration(days: 1)),
      firstDate: first.add(const Duration(days: 1)),
      lastDate: first.add(const Duration(days: 365)),
    );
    if (picked != null) endDate.value = picked;
  }

  // ✅ Only one createTrip method — removed duplicate saveTrip
  Future<void> createTrip() async {
    if (!formKey.currentState!.validate()) return;
    if (startDate.value == null || endDate.value == null) {
      Get.snackbar('Missing Dates', 'Please select start and end dates',
          backgroundColor: AppColors.warning, colorText: AppColors.textWhite);
      return;
    }
    isLoading.value = true;
    try {
      final trip = TripModel(
        id: const Uuid().v4(),
        userId: _firebase.uid!,
        title: titleCtrl.text.trim(),
        destination: destinationCtrl.text.trim(),
        startDate: startDate.value!,
        endDate: endDate.value!,
        budget: double.parse(budgetCtrl.text.trim()),
        createdAt: DateTime.now(),
      );
      await _repo.createTrip(trip);

      // ✅ Refresh home list immediately without hot restart
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().fetchTrips();
      }

      Get.back(result: true);
      Get.snackbar('Success!', 'Trip created successfully',
          backgroundColor: AppColors.success, colorText: AppColors.textWhite);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: AppColors.error, colorText: AppColors.textWhite);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    destinationCtrl.dispose();
    budgetCtrl.dispose();
    super.onClose();
  }
}