import 'package:get/get.dart';
import '../data/providers/db_provider.dart';
import '../data/models/azkar_models.dart';

class CategoryDetailsController extends GetxController {
  final AzkarCategory category = Get.arguments;
  var azkar = <ZikrItem>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAzkar();
  }

  Future<void> fetchAzkar() async {
    try {
      isLoading(true);
      azkar.value = await DbProvider.db.getAzkarByCategoryId(category.id!);
    } finally {
      isLoading(false);
    }
  }

  void startSession() {
    if (azkar.isNotEmpty) {
      Get.toNamed('/zikr-session', arguments: {
        'category': category,
        'azkar': azkar,
      });
    } else {
      Get.snackbar('تنبيه', 'لا توجد أذكار في هذا القسم حالياً');
    }
  }
}
