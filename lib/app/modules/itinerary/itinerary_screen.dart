import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smarttrip_planner/app/core/constants/app_colors.dart';
import 'package:smarttrip_planner/app/core/constants/app_text_styles.dart';
import 'package:smarttrip_planner/app/core/utils/helpers.dart';
import 'package:smarttrip_planner/app/widgets/common_widgets.dart';
import 'itinerary_controller.dart';

class ItineraryScreen extends GetView<ItineraryController> {
  const ItineraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Itinerary', style: AppTextStyles.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value) return const ShimmerList();
        if (controller.activities.isEmpty) {
          return EmptyState(
            message: 'No activities yet',
            subtitle: 'Add activities to plan your trip!',
            icon: Icons.event_note,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.activities.length,
          itemBuilder: (_, i) {
            final a = controller.activities[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text('${i + 1}',
                        style: AppTextStyles.subtitle.copyWith(
                            color: AppColors.primary)),
                  ),
                ),
                title: Text(a.title, style: AppTextStyles.subtitle),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (a.time != null)
                      Text(a.time!, style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary)),
                    if (a.notes != null)
                      Text(a.notes!, style: AppTextStyles.caption),
                    Text(Helpers.formatDate(a.date),
                        style: AppTextStyles.caption),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: () => controller.deleteActivity(a.id),
                ),
              ),
            );
          },
        );
      }),
     floatingActionButton: FloatingActionButton(
  heroTag: 'fab_itinerary', // ✅ add karo
  onPressed: controller.showAddActivity,
  child: const Icon(Icons.add),
),
    );
  }
}
