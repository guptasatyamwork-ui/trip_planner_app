import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/helpers.dart';
import '../../routes/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../trips/trip_list/trip_list_screen.dart';
import '../expenses/expenses_screen.dart';
import '../profile/profile_screen.dart';
import 'home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => IndexedStack(
        index: controller.currentIndex.value,
        children: const [
          _DashboardTab(),
          TripListScreen(),
          ExpensesScreen(),
          ProfileScreen(),
        ],
      )),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        currentIndex: controller.currentIndex.value,
        onTap: controller.changeTab,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.flight_outlined),
              activeIcon: Icon(Icons.flight),
              label: 'My Trips'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet),
              label: 'Expenses'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      )),
    );
  }
}

class _DashboardTab extends GetView<HomeController> {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.fetchTrips,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Welcome back! ✈️',
                                style: AppTextStyles.white.copyWith(
                                    color: AppColors.textWhite.withOpacity(0.8))),
                            const SizedBox(height: 4),
                            Text('Where to next?',
                                style: AppTextStyles.whiteHeading.copyWith(fontSize: 22)),
                          ],
                        ),
                      ),
                      const Icon(Icons.flight_takeoff,
                          color: AppColors.textWhite, size: 40),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Stats
                Obx(() => Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total Trips',
                        value: '${controller.totalTrips}',
                        icon: Icons.flight,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Upcoming',
                        value: '${controller.upcomingTrips.length}',
                        icon: Icons.upcoming,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Upcoming Trips', style: AppTextStyles.heading3),
                    TextButton(
                      onPressed: () => controller.changeTab(1),
                      child: Text('See All',
                          style: AppTextStyles.body.copyWith(
                              color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Obx(() {
                  if (controller.isLoading.value) return const ShimmerList();
                  final upcoming = controller.upcomingTrips;
                  if (upcoming.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(Icons.explore,
                                size: 48, color: AppColors.primary),
                            const SizedBox(height: 12),
                            Text('No upcoming trips',
                                style: AppTextStyles.subtitle),
                            const SizedBox(height: 8),
                            Text('Start planning your next adventure!',
                                style: AppTextStyles.bodySecondary,
                                textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            AppButton(
                              label: 'Create Trip',
                              onPressed: () =>
                                  Get.toNamed(AppRoutes.createTrip),
                              width: 160,
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: upcoming.take(3).length,
                    itemBuilder: (_, i) {
                      final trip = upcoming[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.flight_takeoff,
                                color: AppColors.primary),
                          ),
                          title: Text(trip.title, style: AppTextStyles.subtitle),
                          subtitle: Text(trip.destination,
                              style: AppTextStyles.bodySecondary),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(Helpers.formatDateShort(trip.startDate),
                                  style: AppTextStyles.caption.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600)),
                              Text('${trip.durationDays}d',
                                  style: AppTextStyles.caption),
                            ],
                          ),
                          onTap: () =>
                              Get.toNamed(AppRoutes.tripDetail, arguments: trip),
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
floatingActionButton: FloatingActionButton.extended(
  heroTag: 'fab_home',
  onPressed: () async {
    await Get.toNamed(AppRoutes.createTrip); // ✅ await the navigation
    controller.fetchTrips(); // ✅ refresh when returning
  },
  icon: const Icon(Icons.add),
  label: const Text('New Trip'),
),
    );
  }
}
