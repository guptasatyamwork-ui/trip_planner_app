import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smarttrip_planner/app/core/constants/app_colors.dart';
import 'package:smarttrip_planner/app/core/services/firebase_service.dart';
import 'package:smarttrip_planner/app/data/models/user_model.dart';
import 'package:smarttrip_planner/app/data/repositories/auth_repository.dart';
import 'package:smarttrip_planner/app/data/repositories/trip_repository.dart';
import 'package:smarttrip_planner/app/modules/home/home_controller.dart';
import 'package:smarttrip_planner/app/routes/app_routes.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepo = Get.find();
  final TripRepository _tripRepo = Get.find();
  final FirebaseService _firebase = Get.find();

  final user = Rx<UserModel?>(null);
  final isLoading = false.obs;
  final isDarkMode = false.obs;
  final totalTrips = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();

    // ✅ Sync totalTrips from HomeController in real-time
    if (Get.isRegistered<HomeController>()) {
      ever(Get.find<HomeController>().trips, (trips) {
        totalTrips.value = trips.length;
      });
    }
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    try {
      user.value = await _authRepo.getCurrentUser();

      // ✅ Get trips from HomeController if available, else fetch
      if (Get.isRegistered<HomeController>()) {
        totalTrips.value = Get.find<HomeController>().trips.length;
      } else {
        final trips = await _tripRepo.getTrips();
        totalTrips.value = trips.length;
      }
    } finally {
      isLoading.value = false;
    }
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> pickAvatar() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img == null || user.value == null) return;
    try {
      isLoading.value = true;
      final ref = _firebase.storage.ref('avatars/${user.value!.uid}.jpg');
      await ref.putData(await img.readAsBytes());
      final url = await ref.getDownloadURL();
      await _firebase.usersRef.doc(user.value!.uid).update({'avatar': url});
      user.value = user.value!.copyWith(avatar: url);
      Get.snackbar('Updated!', 'Profile photo updated',
          backgroundColor: AppColors.success, colorText: AppColors.textWhite);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: AppColors.error, colorText: AppColors.textWhite);
    } finally {
      isLoading.value = false;
    }
  }

  void showNotifications() {
    Get.bottomSheet(
      _NotificationsSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      ignoreSafeArea: false,
      enableDrag: true,
    );
  }

  void showHelp() {
    Get.bottomSheet(
      _HelpSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      ignoreSafeArea: false,
      enableDrag: true,
    );
  }

  Future<void> logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Get.back(result: true),
            child:
                const Text('Logout', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _authRepo.logout();
      Get.offAllNamed(AppRoutes.login);
    }
  }
}

class _NotificationsSheet extends StatelessWidget {
  final List<Map<String, dynamic>> _notifications = const [
    {
      'icon': Icons.flight_takeoff,
      'title': 'Trip Reminder',
      'subtitle': 'Your trip to Goa starts in 2 days!',
      'time': '2h ago',
      'read': false,
    },
    {
      'icon': Icons.account_balance_wallet,
      'title': 'Budget Alert',
      'subtitle': 'You have used 80% of your budget.',
      'time': '1d ago',
      'read': false,
    },
    {
      'icon': Icons.check_circle_outline,
      'title': 'Trip Completed',
      'subtitle': 'Hope you enjoyed your trip to Delhi!',
      'time': '3d ago',
      'read': true,
    },
    {
      'icon': Icons.tips_and_updates_outlined,
      'title': 'Travel Tip',
      'subtitle': 'Always carry a power bank while travelling.',
      'time': '5d ago',
      'read': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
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
              const Text('Notifications',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _notifications.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final n = _notifications[i];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: n['read']
                      ? AppColors.divider
                      : AppColors.primary.withOpacity(0.1),
                  child: Icon(
                    n['icon'] as IconData,
                    color:
                        n['read'] ? AppColors.textSecondary : AppColors.primary,
                    size: 20,
                  ),
                ),
                title: Text(
                  n['title'] as String,
                  style: TextStyle(
                    fontWeight: n['read'] ? FontWeight.normal : FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  n['subtitle'] as String,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Text(
                  n['time'] as String,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HelpSheet extends StatelessWidget {
  final List<Map<String, dynamic>> _faqs = const [
    {
      'question': 'How do I create a new trip?',
      'answer':
          'Tap the "New Trip" button on the home screen or the + button on the Trips tab. Fill in the trip details and tap Save.',
    },
    {
      'question': 'How do I track my expenses?',
      'answer':
          'Open any trip, tap "Expenses", then tap the + button to add an expense. You can categorize it and track your budget.',
    },
    {
      'question': 'How do I add activities to my itinerary?',
      'answer':
          'Open a trip, tap "Itinerary", then tap the + button to add an activity with title, time, and notes.',
    },
    {
      'question': 'Can I delete a trip?',
      'answer':
          'Yes! Open the trip detail screen, tap the ⋮ menu in the top right corner, and select "Delete Trip".',
    },
    {
      'question': 'How do I change my profile photo?',
      'answer':
          'Go to the Profile tab and tap on your avatar photo. Select an image from your gallery.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      // ✅ Constrain max height so it doesn't exceed the screen
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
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
              const Text('Help & Support',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Frequently Asked Questions',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 16),

          // ✅ Wrap the scrollable content in Expanded + SingleChildScrollView
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _faqs.length,
                    itemBuilder: (_, i) {
                      return _FaqTile(
                        question: _faqs[i]['question'] as String,
                        answer: _faqs[i]['answer'] as String,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.support_agent,
                            color: AppColors.primary, size: 32),
                        const SizedBox(height: 8),
                        const Text('Still need help?',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        const Text('Contact us at support@smarttrip.com',
                            style: TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => Get.back(),
                            icon: const Icon(Icons.mail_outline, size: 18),
                            label: const Text('Send Email'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 14),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              widget.answer,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }
}
