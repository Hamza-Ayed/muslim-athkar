import 'package:get/get.dart';
import '../data/providers/db_provider.dart';
import '../data/models/azkar_models.dart';

class CustomAzkarController extends GetxController {
  var customAzkar = <CustomZikr>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCustomAzkar();
  }

  Future<void> fetchCustomAzkar() async {
    try {
      isLoading(true);
      customAzkar.value = await DbProvider.db.getAllCustomAzkar();
    } finally {
      isLoading(false);
    }
  }

  Future<void> addCustomZikr(
    String title,
    String text,
    int target,
    String? notes,
  ) async {
    final zikr = CustomZikr(
      title: title,
      text: text,
      targetCount: target,
      notes: notes,
    );
    await DbProvider.db.insertCustomZikr(zikr);
    await fetchCustomAzkar();
    Get.back();
    Get.snackbar('نجاح', 'تم إضافة الذكر بنجاح');
  }

  Future<void> deleteZikr(int id) async {
    Get.back();
    final db = await DbProvider.db.database;
    await db.delete('CustomAzkar', where: 'id = ?', whereArgs: [id]);
    await fetchCustomAzkar();
  }

  void startCustomSession(CustomZikr zikr) {
    final item = ZikrItem(
      categoryId: -1, // Special ID for custom
      title: zikr.title,
      text: zikr.text,
      targetCount: zikr.targetCount,
      orderIndex: 0,
      notes: zikr.notes,
    );

    Get.toNamed(
      '/zikr-session',
      arguments: {
        'category': AzkarCategory(name: 'ذكر مخصص', icon: 'person'),
        'azkar': [item],
      },
    );
  }
}
