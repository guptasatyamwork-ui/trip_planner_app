import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smarttrip_planner/app/core/constants/app_colors.dart';
import 'package:smarttrip_planner/app/data/models/activity_model.dart';
import 'package:smarttrip_planner/app/data/models/trip_model.dart';
import 'package:smarttrip_planner/app/data/repositories/trip_repository.dart';
import 'package:uuid/uuid.dart';

class ItineraryController extends GetxController {
  final TripRepository _repo = Get.find();

  late TripModel trip;
  final activities = <ActivityModel>[].obs;
  final isLoading = false.obs;

  final titleCtrl = TextEditingController();
  final timeCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    trip = Get.arguments as TripModel;
    fetchActivities();
  }

  Future<void> fetchActivities() async {
    isLoading.value = true;
    try {
      activities.value = await _repo.getActivities(trip.id);
    } finally {
      isLoading.value = false;
    }
  }

  void showAddActivity() {
    titleCtrl.clear();
    timeCtrl.clear();
    notesCtrl.clear();
    Get.bottomSheet(
      _AddActivitySheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      ignoreSafeArea: false, // ✅ false
      enableDrag: true,
    );
  }

  Future<void> pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );
    if (picked != null) {
      timeCtrl.text = picked.format(context); // ✅ "9:00 AM" format
    }
  }

  Future<void> addActivity() async {
    if (titleCtrl.text.isEmpty) {
      Get.snackbar('Required', 'Please enter activity title',
          backgroundColor: AppColors.warning, colorText: AppColors.textWhite);
      return;
    }
    final activity = ActivityModel(
      id: const Uuid().v4(),
      title: titleCtrl.text.trim(),
      time: timeCtrl.text.isEmpty ? null : timeCtrl.text.trim(),
      notes: notesCtrl.text.isEmpty ? null : notesCtrl.text.trim(),
      date: DateTime.now(),
    );
    await _repo.addActivity(trip.id, activity);
    Get.back();
    fetchActivities();
    Get.snackbar('Added!', 'Activity added successfully',
        backgroundColor: AppColors.success, colorText: AppColors.textWhite);
  }

  Future<void> deleteActivity(String id) async {
    await _repo.deleteActivity(trip.id, id);
    activities.removeWhere((a) => a.id == id);
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    timeCtrl.dispose();
    notesCtrl.dispose();
    super.onClose();
  }
}

class _AddActivitySheet extends GetView<ItineraryController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding:
          const EdgeInsets.fromLTRB(24, 8, 24, 40), // ✅ fixed, no viewInsets
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Add Activity',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: controller.titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Activity Title *',
              prefixIcon: Icon(Icons.event_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller.timeCtrl,
            readOnly: true, // ✅ keyboard nahi aayega
            onTap: () =>
                controller.pickTime(Get.context!), // ✅ time picker opens
            decoration: const InputDecoration(
              labelText: 'Time',
              prefixIcon: Icon(Icons.access_time_outlined),
              suffixIcon:
                  Icon(Icons.schedule, color: AppColors.primary), // ✅ icon
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller.notesCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.addActivity,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Add Activity', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
