import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/common_widgets.dart';
import 'create_trip_controller.dart';

class CreateTripScreen extends GetView<CreateTripController> {
  const CreateTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Trip', style: AppTextStyles.white),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textWhite),
          onPressed: Get.back,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Trip Name',
                hint: 'e.g., Goa Summer Escape',
                controller: controller.titleCtrl,
                validator: Validators.required,
                prefixIcon: const Icon(Icons.title),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Destination',
                hint: 'e.g., Goa, India',
                controller: controller.destinationCtrl,
                validator: Validators.required,
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Budget (₹)',
                hint: 'Enter total budget',
                controller: controller.budgetCtrl,
                validator: Validators.amount,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.currency_rupee),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Obx(() => _DateField(
                      label: 'Start Date',
                      date: controller.startDate.value,
                      onTap: () => controller.pickStartDate(context),
                    )),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(() => _DateField(
                      label: 'End Date',
                      date: controller.endDate.value,
                      onTap: () => controller.pickEndDate(context),
                    )),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Obx(() => AppButton(
                label: 'Create Trip',
                onPressed: controller.createTrip,
                isLoading: controller.isLoading.value,
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    date == null
                        ? 'Pick date'
                        : DateFormat('dd MMM yyyy').format(date!),
                    style: date == null
                        ? AppTextStyles.bodySecondary
                        : AppTextStyles.body,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
