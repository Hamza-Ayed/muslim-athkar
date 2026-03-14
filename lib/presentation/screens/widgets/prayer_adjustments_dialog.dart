import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/prayer_times_controller.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/storage_service.dart';

class PrayerAdjustmentsDialog extends StatelessWidget {
  const PrayerAdjustmentsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PrayerTimesController>();
    final storage = Get.find<StorageService>();
    final adjustments = storage.loadPrayerAdjustments().obs;

    final prayers = [
      {'name': 'الفجر', 'icon': Icons.wb_twilight_rounded},
      {'name': 'الشروق', 'icon': Icons.wb_sunny_rounded},
      {'name': 'الظهر', 'icon': Icons.wb_sunny},
      {'name': 'العصر', 'icon': Icons.wb_cloudy_rounded},
      {'name': 'المغرب', 'icon': Icons.nightlight_round},
      {'name': 'العشاء', 'icon': Icons.bedtime_rounded},
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تعديل المواعيد',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'يمكنك زيادة أو تقليل الدقائق لكل صلاة',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: prayers.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.primary.withValues(alpha: 0.1)),
                itemBuilder: (context, index) {
                  final prayer = prayers[index];
                  final name = prayer['name'] as String;
                  return _buildAdjustmentRow(name, prayer['icon'] as IconData, adjustments, controller);
                },
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('تم الحفظ', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdjustmentRow(String name, IconData icon, RxMap adjustments, PrayerTimesController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary.withValues(alpha: 0.6), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          _buildCounterButton(
            icon: Icons.remove_rounded,
            onTap: () {
              final current = adjustments[name] ?? 0;
              adjustments[name] = current - 1;
              controller.updateAdjustments(name, current - 1);
            },
          ),
          const SizedBox(width: 12),
          Obx(() => SizedBox(
            width: 40,
            child: Text(
              '${adjustments[name] ?? 0}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.secondary,
                fontSize: 16,
              ),
            ),
          )),
          const SizedBox(width: 12),
          _buildCounterButton(
            icon: Icons.add_rounded,
            onTap: () {
              final current = adjustments[name] ?? 0;
              adjustments[name] = current + 1;
              controller.updateAdjustments(name, current + 1);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCounterButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
      ),
    );
  }
}
