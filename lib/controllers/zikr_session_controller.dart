import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';
import '../data/models/azkar_models.dart';
import '../data/providers/db_provider.dart';
import 'package:intl/intl.dart';
import '../core/services/storage_service.dart';

class ZikrSessionController extends GetxController {
  late final AzkarCategory category;
  late final List<ZikrItem> azkar;
  final StorageService _storage = Get.find<StorageService>();

  var currentIndex = 0.obs;
  late RxList<int> counts;
  var totalSessionsReps = 0;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      category = args['category'];
      azkar = args['azkar'];
    }
    counts = List.generate(azkar.length, (_) => 0).obs;
    _loadState();
  }

  void _loadState() {
    final key = 'zikr_state_${category.id ?? category.name}';
    final savedState = _storage.getBox().read(key);
    if (savedState != null) {
      currentIndex.value = savedState['currentIndex'] ?? 0;
      totalSessionsReps = savedState['totalSessionsReps'] ?? 0;
      List<dynamic> savedCounts = savedState['counts'] ?? [];
      for (int i = 0; i < savedCounts.length && i < counts.length; i++) {
        counts[i] = savedCounts[i] as int;
      }
    }
  }

  void _saveState() {
    final key = 'zikr_state_${category.id ?? category.name}';
    _storage.getBox().write(key, {
      'currentIndex': currentIndex.value,
      'totalSessionsReps': totalSessionsReps,
      'counts': counts.toList(),
    });
  }

  void _clearState() {
    final key = 'zikr_state_${category.id ?? category.name}';
    _storage.getBox().remove(key);
  }

  // Helper for testing
  void initForTest(AzkarCategory cat, List<ZikrItem> list) {
    category = cat;
    azkar = list;
    counts = List.generate(azkar.length, (_) => 0).obs;
  }

  ZikrItem get currentZikr => azkar[currentIndex.value];
  int get currentCount => counts[currentIndex.value];
  double get progress => currentCount / currentZikr.targetCount;
  double get sessionProgress => (currentIndex.value + progress) / azkar.length;

  void increment() {
    if (counts[currentIndex.value] < currentZikr.targetCount) {
      counts[currentIndex.value]++;
      totalSessionsReps++;
      _saveState();
      _triggerHaptic(false);

      if (counts[currentIndex.value] == currentZikr.targetCount) {
        _handleZikrCompletion();
      }
    }
  }

  void _handleZikrCompletion() async {
    _triggerHaptic(true);
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (currentIndex.value < azkar.length - 1) {
      currentIndex.value++;
      _saveState();
      // Removed: currentCount.value = 0; // Persistence: don't reset count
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
    
    _clearState();
    
    Get.offNamed('/session-summary', arguments: {
      'category': category,
      'totalReps': totalSessionsReps,
      'zikrCount': azkar.length,
    });
  }

  void previous() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
      _saveState();
      // Removed: currentCount.value = 0; // Persistence: don't reset count
    }
  }

  void next() {
    if (currentIndex.value < azkar.length - 1) {
      currentIndex.value++;
      _saveState();
      // Removed: currentCount.value = 0; // Persistence: don't reset count
    }
  }

  void restart() {
    currentIndex.value = 0;
    for (int i = 0; i < counts.length; i++) {
      counts[i] = 0;
    }
    totalSessionsReps = 0;
    _clearState();
  }

  void resetCurrentZikr() {
    int currentC = counts[currentIndex.value];
    counts[currentIndex.value] = 0;
    totalSessionsReps -= currentC;
    if (totalSessionsReps < 0) totalSessionsReps = 0;
    _saveState();
  }
  
  void onPageChanged(int index) {
    currentIndex.value = index;
    _saveState();
  }
}
