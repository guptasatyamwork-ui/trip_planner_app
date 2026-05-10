import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import 'trip_detail_controller.dart';

class TripDetailScreen extends GetView<TripDetailController> {
  const TripDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(controller.trip.title,
                  style: AppTextStyles.white.copyWith(fontSize: 16)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.flight_takeoff,
                      size: 80, color: Colors.white24),
                ),
              ),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.textWhite),
                onSelected: (v) {
                  if (v == 'delete') controller.deleteTrip();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete, color: AppColors.error),
                      SizedBox(width: 8),
                      Text('Delete Trip'),
                    ]),
                  ),
                ],
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trip Info Cards
                  Row(
                    children: [
                      _InfoChip(
                          icon: Icons.location_on,
                          label: controller.trip.destination),
                      const SizedBox(width: 8),
                      _InfoChip(
                          icon: Icons.calendar_today,
                          label: '${controller.trip.durationDays} days'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _InfoChip(
                    icon: Icons.date_range,
                    label:
                        '${Helpers.formatDate(controller.trip.startDate)} → ${Helpers.formatDate(controller.trip.endDate)}',
                  ),
                  const SizedBox(height: 16),
                  // Budget Progress
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Budget', style: AppTextStyles.subtitle),
                              Obx(() => Text(
                                  '${Helpers.formatCurrency(controller.totalSpent)} / ${Helpers.formatCurrency(controller.trip.budget)}',
                                  style: AppTextStyles.body
                                      .copyWith(color: AppColors.primary))),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Obx(() => LinearProgressIndicator(
                            value: Helpers.budgetPercentage(
                                controller.totalSpent, controller.trip.budget),
                            backgroundColor: AppColors.divider,
                            color: controller.totalSpent > controller.trip.budget
                                ? AppColors.error
                                : AppColors.success,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Quick Actions
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.map,
                          label: 'Itinerary',
                          onTap: controller.goToItinerary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.account_balance_wallet,
                          label: 'Expenses',
                          onTap: controller.goToExpenses,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Recent Activities', style: AppTextStyles.heading3),
                  const SizedBox(height: 8),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.activities.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text('No activities yet. Go to Itinerary to add some!'),
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.activities.length,
                      itemBuilder: (_, i) {
                        final a = controller.activities[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: AppColors.primary,
                              child: Icon(Icons.event, color: AppColors.textWhite),
                            ),
                            title: Text(a.title, style: AppTextStyles.subtitle),
                            subtitle: Text(
                              a.time ?? Helpers.formatDate(a.date),
                              style: AppTextStyles.caption,
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label,
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(label, style: AppTextStyles.subtitle),
            ],
          ),
        ),
      ),
    );
  }
}
