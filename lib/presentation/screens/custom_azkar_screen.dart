import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/custom_azkar_controller.dart';
import '../../core/theme/colors.dart';

class CustomAzkarScreen extends StatelessWidget {
  const CustomAzkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CustomAzkarController());

    return Scaffold(
      appBar: AppBar(title: const Text('أذكاري المخصصة')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.customAzkar.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.customAzkar.length,
          itemBuilder: (context, index) {
            final zikr = controller.customAzkar[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(zikr.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(zikr.text, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: RawMaterialButton(
                  onPressed: () => controller.startCustomSession(zikr),
                  fillColor: AppColors.primary,
                  shape: const CircleBorder(),
                  child: const Icon(Icons.play_arrow, color: Colors.white),
                ),
                onLongPress: () => _showDeleteDialog(context, controller, zikr),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed('/add-custom-zikr'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.edit_note, size: 80, color: AppColors.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text('لم تقم بإضافة أذكار مخصصة بعد'),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, CustomAzkarController controller, dynamic zikr) {
    Get.dialog(
      AlertDialog(
        title: const Text('حذف الذكر'),
        content: const Text('هل أنت متأكد من حذف هذا الذكر؟'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          TextButton(
            onPressed: () => controller.deleteZikr(zikr.id!),
            child: const Text('حذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
