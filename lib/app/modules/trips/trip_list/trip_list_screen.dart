import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../widgets/common_widgets.dart';
import 'trip_list_controller.dart';

class TripListScreen extends GetView<TripListController> {
  const TripListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('My Trips', style: AppTextStyles.white),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => controller.searchQuery.value = v,
              decoration: InputDecoration(
                hintText: 'Search trips...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) return const ShimmerList();
              final trips = controller.filteredTrips;
              if (trips.isEmpty) {
                return const EmptyState(
                  message: 'No trips found',
                  subtitle: 'Tap + to create your first trip!',
                  icon: Icons.flight_takeoff,
                );
              }
              return RefreshIndicator(
                onRefresh: controller.fetchTrips,
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: trips.length,
                  itemBuilder: (_, i) => TripCard(
                    trip: trips[i],
                    onTap: () => controller.goToDetail(trips[i]),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    floatingActionButton: FloatingActionButton(
  heroTag: 'fab_trips', // ✅
  onPressed: controller.goToCreate,
  child: const Icon(Icons.add),
),
    );
  }
}
