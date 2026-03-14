import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'widgets/prayer_adjustments_dialog.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/colors.dart';

class SettingsController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  var isHapticEnabled = true.obs;
  var isNotificationsEnabled = true.obs;
  var fontSize = 18.0.obs;

  @override
  void onInit() {
    super.onInit();
    isHapticEnabled.value = _storage.isHapticEnabled();
    fontSize.value = _storage.loadFontSize();
    isNotificationsEnabled.value = _storage.getBox().read('notifications_enabled') ?? true;
  }

  void toggleHaptic(bool value) {
    isHapticEnabled.value = value;
    _storage.setHapticEnabled(value);
  }

  void updateFontSize(double value) {
    fontSize.value = value;
    _storage.saveFontSize(value);
  }

  void toggleNotifications(bool value) {
    isNotificationsEnabled.value = value;
    _storage.getBox().write('notifications_enabled', value);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SettingsController());

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('التفضيلات'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('الاهتزاز (Haptic)'),
                  subtitle: const Text('تفعيل الاهتزاز عند التسبيح'),
                  value: controller.isHapticEnabled.value,
                  onChanged: controller.toggleHaptic,
                  activeColor: AppColors.primary,
                ),
                SwitchListTile(
                  title: const Text('إشعارات الصلاة'),
                  subtitle: const Text('تنبيه عند حان وقت الصلاة'),
                  value: controller.isNotificationsEnabled.value,
                  onChanged: controller.toggleNotifications,
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('مواقيت الصلاة'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_calendar_outlined, color: AppColors.primary),
                  title: const Text('تعديل يدوي للمواقيت'),
                  subtitle: const Text('ضبط الدقائق (زيادة أو نقصان)'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Get.dialog(const PrayerAdjustmentsDialog()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('المظهر'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('حجم الخط'),
                  Obx(() => Slider(
                    min: 14,
                    max: 30,
                    divisions: 8,
                    label: controller.fontSize.value.round().toString(),
                    value: controller.fontSize.value,
                    onChanged: controller.updateFontSize,
                    activeColor: AppColors.primary,
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 48),
          const Center(
            child: Text(
              'إصدار التطبيق 1.0.0 (MVP)',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
}
