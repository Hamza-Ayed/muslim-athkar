import 'package:get/get.dart';
import '../data/providers/db_provider.dart';
import '../data/models/azkar_models.dart';
import 'package:intl/intl.dart';

class HomeController extends GetxController {
  var categories = <AzkarCategory>[].obs;
  var dailyStats = Rxn<DailyStats>();
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading(true);
      categories.value = await DbProvider.db.getAllCategories();
      
      String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      dailyStats.value = await DbProvider.db.getDailyStats(today);
    } finally {
      isLoading(false);
    }
  }

  void refreshStats() async {
     String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
     dailyStats.value = await DbProvider.db.getDailyStats(today);
  }
}
