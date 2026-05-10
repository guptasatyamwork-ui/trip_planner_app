import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smarttrip_planner/app/core/constants/app_colors.dart';
import 'package:smarttrip_planner/app/core/constants/app_text_styles.dart';
import 'package:smarttrip_planner/app/core/utils/helpers.dart';
import 'package:smarttrip_planner/app/widgets/common_widgets.dart';
import 'expenses_controller.dart';

class ExpensesScreen extends GetView<ExpensesController> {
  const ExpensesScreen({super.key});

  static const List<Color> _chartColors = [
    AppColors.primary,
    AppColors.accent,
    AppColors.success,
    AppColors.warning,
    AppColors.info,
    AppColors.error,
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Obx(() => Text(
              // ✅ Obx me wrap karo
              controller.currentTrip.value != null
                  ? 'Expenses'
                  : 'All Expenses',
              style: AppTextStyles.white,
            )),
        automaticallyImplyLeading: false,
      ),
      body: Obx(() {
        // ✅ currentTrip observe karo, trip nahi
        if (controller.currentTrip.value == null) {
          return _NoTripSelected();
        }
        if (controller.isLoading.value) return const ShimmerList();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Budget',
                      value: Helpers.formatCurrency(controller.budget),
                      icon: Icons.account_balance_wallet,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Spent',
                      value: Helpers.formatCurrency(controller.totalSpent),
                      icon: Icons.shopping_cart,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StatCard(
                label: 'Remaining',
                value: Helpers.formatCurrency(controller.remaining),
                icon: Icons.savings,
                color: controller.remaining >= 0
                    ? AppColors.success
                    : AppColors.error,
              ),
              const SizedBox(height: 16),
              if (controller.expenses.isNotEmpty) ...[
                Text('Breakdown', style: AppTextStyles.heading3),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sections: _buildSections(),
                              centerSpaceRadius: 40,
                              sectionsSpace: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: controller.categoryTotals.entries
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                            final idx = entry.key;
                            final cat = entry.value.key;
                            final amt = entry.value.value;
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color:
                                        _chartColors[idx % _chartColors.length],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$cat: ${Helpers.formatCurrency(amt)}',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text('Expenses', style: AppTextStyles.heading3),
              const SizedBox(height: 8),
              if (controller.expenses.isEmpty)
                const EmptyState(
                  message: 'No expenses yet',
                  subtitle: 'Tap + to add your first expense',
                  icon: Icons.receipt_long,
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.expenses.length,
                  itemBuilder: (_, i) {
                    final e = controller.expenses[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: Icon(_categoryIcon(e.category),
                              color: AppColors.primary),
                        ),
                        title: Text(e.title, style: AppTextStyles.subtitle),
                        subtitle: Text(
                            '${e.category} • ${Helpers.formatDate(e.date)}',
                            style: AppTextStyles.caption),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(Helpers.formatCurrency(e.amount),
                                style: AppTextStyles.subtitle
                                    .copyWith(color: AppColors.primary)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.error, size: 20),
                              onPressed: () => controller.deleteExpense(e.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      }),
      floatingActionButton: Obx(
        () => controller.currentTrip.value != null
            ? FloatingActionButton(
                heroTag: 'fab_expenses', // ✅
                onPressed: controller.showAddExpense,
                child: const Icon(Icons.add),
              )
            : const SizedBox(),
      ),
    );
  }

  List<PieChartSectionData> _buildSections() {
    final totals = controller.categoryTotals;
    final total = totals.values.fold(0.0, (s, v) => s + v);
    return totals.entries.toList().asMap().entries.map((entry) {
      final idx = entry.key;
      final val = entry.value.value;
      return PieChartSectionData(
        value: val,
        title: '${(val / total * 100).toStringAsFixed(0)}%',
        color: _chartColors[idx % _chartColors.length],
        radius: 60,
        titleStyle: const TextStyle(
            fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
      );
    }).toList();
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_car;
      case 'Hotel':
        return Icons.hotel;
      case 'Activities':
        return Icons.local_activity;
      case 'Shopping':
        return Icons.shopping_bag;
      default:
        return Icons.receipt;
    }
  }
}

class _NoTripSelected extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      message: 'Select a trip to view expenses',
      subtitle: 'Go to a trip and tap Expenses',
      icon: Icons.account_balance_wallet_outlined,
    );
  }
}
