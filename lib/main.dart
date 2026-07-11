import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/services/notification_service.dart';
import 'presentation/screens/add_custom_zikr_screen.dart';
import 'presentation/screens/custom_azkar_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/category_details_screen.dart';
import 'presentation/screens/zikr_session_screen.dart';
import 'presentation/screens/session_summary_screen.dart';
import 'presentation/screens/stats_screen.dart';
import 'presentation/screens/tasbeeh_screen.dart';
import 'presentation/screens/qibla_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'controllers/qibla_controller.dart';

import 'package:workmanager/workmanager.dart';
import 'core/services/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await GetStorage.init();
    await NotificationService().init();

    // Initialize Workmanager
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  } catch (e) {
    debugPrint('Error during initialization: $e');
  }

  runApp(const MuslimAzkarApp());
}

class MuslimAzkarApp extends StatelessWidget {
  const MuslimAzkarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'AE'), // Arabic-first
      fallbackLocale: const Locale('ar', 'AE'),
      textDirection: TextDirection.rtl,
      theme: AppTheme.light,
      initialRoute: '/splash',
      routingCallback: (routing) {
        if (routing?.current == '/qibla') {
          if (Get.isRegistered<QiblaController>()) {
            final qiblaController = Get.find<QiblaController>();
            qiblaController.enableVibration = true;
            qiblaController.startListening();
          }
        } else if (routing?.current == '/home') {
          if (Get.isRegistered<QiblaController>()) {
            final qiblaController = Get.find<QiblaController>();
            qiblaController.enableVibration = false;
            qiblaController.startListening();
          }
        } else {
          if (Get.isRegistered<QiblaController>()) {
            Get.find<QiblaController>().stopListening();
          }
        }
      },
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/home', page: () => const HomeScreen()),
        GetPage(
          name: '/category-details',
          page: () => const CategoryDetailsScreen(),
        ),
        GetPage(name: '/zikr-session', page: () => const ZikrSessionScreen()),
        GetPage(
          name: '/session-summary',
          page: () => const SessionSummaryScreen(),
        ),
        GetPage(name: '/stats', page: () => const StatsScreen()),
        GetPage(name: '/tasbeeh', page: () => const TasbeehScreen()),
        GetPage(name: '/qibla', page: () => const QiblaScreen()),
        GetPage(name: '/settings', page: () => const SettingsScreen()),
        GetPage(name: '/custom-azkar', page: () => const CustomAzkarScreen()),
        GetPage(
          name: '/add-custom-zikr',
          page: () => const AddCustomZikrScreen(),
        ),
      ],
    );
  }
}
