import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smarttrip_planner/app/core/constants/app_colors.dart';
import 'package:smarttrip_planner/app/data/models/expense_model.dart';
import 'package:smarttrip_planner/app/data/models/trip_model.dart';
import 'package:smarttrip_planner/app/data/repositories/trip_repository.dart';
import 'package:smarttrip_planner/app/modules/home/home_controller.dart'; // ✅ add
import 'package:uuid/uuid.dart';

class ExpensesController extends GetxController {
  final TripRepository _repo = Get.find();

  final currentTrip = Rx<TripModel?>(null); // ✅ make it observable
  TripModel? get trip => currentTrip.value; // ✅ getter for compatibility

  final expenses = <ExpenseModel>[].obs;
  final isLoading = false.obs;
  final selectedCategory = ExpenseCategories.food.obs;

  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      // ✅ opened from trip detail
      currentTrip.value = Get.arguments as TripModel;
      fetchExpenses();
    } else {
      // ✅ opened from bottom nav — auto-select first trip
      _autoSelectTrip();
    }
  }

  void _autoSelectTrip() {
    if (Get.isRegistered<HomeController>()) {
      final homeCtrl = Get.find<HomeController>();
      if (homeCtrl.trips.isNotEmpty) {
        currentTrip.value = homeCtrl.trips.first;
        fetchExpenses();
      }
      // ✅ react if trips load later
      ever(homeCtrl.trips, (list) {
        if (list.isNotEmpty && currentTrip.value == null) {
          currentTrip.value = list.first;
          fetchExpenses();
        }
      });
    }
  }

  Future<void> fetchExpenses() async {
    if (trip == null) return;
    isLoading.value = true;
    try {
      expenses.value = await _repo.getExpenses(trip!.id);
    } finally {
      isLoading.value = false;
    }
  }

  double get totalSpent => expenses.fold(0.0, (s, e) => s + e.amount);
  double get budget => trip?.budget ?? 0;
  double get remaining => budget - totalSpent;

  Map<String, double> get categoryTotals {
    final map = <String, double>{};
    for (final e in expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  void showAddExpense() {
    titleCtrl.clear();
    amountCtrl.clear();
    selectedCategory.value = ExpenseCategories.food;
    Get.bottomSheet(
      _AddExpenseSheet(),
      isScrollControlled: true, // ✅ keyboard se move nahi hoga
      backgroundColor: Colors.transparent,
      enableDrag: true,
    );
  }

  Future<void> addExpense() async {
    if (titleCtrl.text.isEmpty || amountCtrl.text.isEmpty || trip == null) {
      Get.snackbar('Required', 'Please fill all fields',
          backgroundColor: AppColors.warning, colorText: AppColors.textWhite);
      return;
    }
    final expense = ExpenseModel(
      id: const Uuid().v4(),
      title: titleCtrl.text.trim(),
      amount: double.tryParse(amountCtrl.text) ?? 0,
      category: selectedCategory.value,
      date: DateTime.now(),
    );
    await _repo.addExpense(trip!.id, expense);
    Get.back();
    fetchExpenses();
    Get.snackbar('Added!', 'Expense recorded',
        backgroundColor: AppColors.success, colorText: AppColors.textWhite);
  }

  Future<void> deleteExpense(String id) async {
    if (trip == null) return;
    await _repo.deleteExpense(trip!.id, id);
    expenses.removeWhere((e) => e.id == id);
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    amountCtrl.dispose();
    super.onClose();
  }
}

class _AddExpenseSheet extends GetView<ExpensesController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(
          24, 8, 24, 40), // ✅ fixed padding, no viewInsets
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
              const Text('Add Expense',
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
              labelText: 'Title *',
              prefixIcon: Icon(Icons.receipt_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller.amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount (₹) *',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 14),
          Obx(() => DropdownButtonFormField<String>(
                value: controller.selectedCategory.value,
                onChanged: (v) => controller.selectedCategory.value = v!,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: ExpenseCategories.all
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
              )),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.addExpense,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Add Expense', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
