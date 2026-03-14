import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';
import '../data/models/azkar_models.dart';
import '../data/providers/db_provider.dart';
import 'package:intl/intl.dart';
import '../core/services/storage_service.dart';

class ZikrSessionController extends GetxController {
  final AzkarCategory category = Get.arguments['category'];
  final List<ZikrItem> azkar = Get.arguments['azkar'];
  final StorageService _storage = Get.find<StorageService>();

  var currentIndex = 0.obs;
  var currentCount = 0.obs;
  var totalSessionsReps = 0;

  ZikrItem get currentZikr => azkar[currentIndex.value];
  double get progress => currentCount.value / currentZikr.targetCount;
  double get sessionProgress => (currentIndex.value + progress) / azkar.length;

  void increment() {
    if (currentCount.value < currentZikr.targetCount) {
      currentCount.value++;
      totalSessionsReps++;
      _triggerHaptic(false);

      if (currentCount.value == currentZikr.targetCount) {
        _handleZikrCompletion();
      }
    }
  }

  void _handleZikrCompletion() async {
    _triggerHaptic(true);
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (currentIndex.value < azkar.length - 1) {
      currentIndex.value++;
      currentCount.value = 0;
    } else {
      _finishSession();
    }
  }

  void _triggerHaptic(bool isStrong) async {
    if (!_storage.isHapticEnabled()) return;

    if (isStrong) {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 100);
      }
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _finishSession() async {
    // Save stats
    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await DbProvider.db.updateDailyStats(today, totalSessionsReps, 1);
    
    Get.offNamed('/session-summary', arguments: {
      'category': category,
      'totalReps': totalSessionsReps,
      'zikrCount': azkar.length,
    });
  }

  void previous() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
      currentCount.value = 0;
    }
  }

  void next() {
    if (currentIndex.value < azkar.length - 1) {
      currentIndex.value++;
      currentCount.value = 0;
    }
  }

  void restart() {
    currentIndex.value = 0;
    currentCount.value = 0;
    totalSessionsReps = 0;
  }
}
