import 'package:get/get.dart';
import '../data/seed/data_seeder.dart';
import '../core/services/storage_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // 1. Init Storage Service
      await Get.putAsync(() => StorageService().init());
      
      // 2. Seed Data if necessary
      await DataSeeder.seedInitialData();
    } catch (e) {
      print('Splash initialization error: $e');
    } finally {
      // 3. Small delay for splash aesthetic
      await Future.delayed(const Duration(seconds: 2));
      
      // 4. Navigate to Home
      Get.offAllNamed('/home');
    }
  }
}
