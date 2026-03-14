import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import '../../core/theme/colors.dart';
import '../../core/services/storage_service.dart';

class TasbeehController extends GetxController {
  var count = 0.obs;
  final StorageService _storage = Get.find<StorageService>();

  void increment() {
    count.value++;
    if (_storage.isHapticEnabled()) {
      HapticFeedback.mediumImpact();
    }
  }

  void reset() {
    count.value = 0;
  }
}

class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TasbeehController());

    return Scaffold(
      appBar: AppBar(title: const Text('المسبحة الإلكترونية')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'عدد التسبيحات',
              style: TextStyle(fontSize: 20, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Obx(() => Text(
              '${controller.count.value}',
              style: const TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            )),
            const SizedBox(height: 60),
            GestureDetector(
              onTap: controller.increment,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.touch_app,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
            TextButton.icon(
              onPressed: controller.reset,
              icon: const Icon(Icons.refresh, color: AppColors.error),
              label: const Text(
                'إعادة ضبط',
                style: TextStyle(color: AppColors.error, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
