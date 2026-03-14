import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/custom_azkar_controller.dart';
import '../../core/theme/colors.dart';

class AddCustomZikrScreen extends StatelessWidget {
  const AddCustomZikrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CustomAzkarController>();
    final titleController = TextEditingController();
    final textController = TextEditingController();
    final countController = TextEditingController(text: '1');
    final notesController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('إضافة ذكر جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'عنوان الذكر', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: textController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'نص الذكر', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: countController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'عدد المرات', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty && textController.text.isNotEmpty) {
                  controller.addCustomZikr(
                    titleController.text,
                    textController.text,
                    int.tryParse(countController.text) ?? 1,
                    notesController.text,
                  );
                } else {
                  Get.snackbar('خطأ', 'يرجى ملء الحقول المطلوبة');
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('حفظ الذكر'),
            ),
          ],
        ),
      ),
    );
  }
}
