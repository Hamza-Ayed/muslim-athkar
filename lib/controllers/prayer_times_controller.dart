import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../data/models/prayer_times.dart';
import '../core/services/storage_service.dart';
import '../core/services/notification_service.dart';
import 'package:intl/intl.dart';
import 'package:home_widget/home_widget.dart';
import 'package:workmanager/workmanager.dart';

class PrayerTimesController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final NotificationService _notifications = NotificationService();

  var isLoading = false.obs;
  var prayerTimes = Rxn<PrayerTimes>();
  var error = ''.obs;
  var timeRemaining = ''.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _loadSavedPrayerTimes();
    fetchPrayerTimes();
    _startCountdown();
    _registerBackgroundTask();
  }

  void _registerBackgroundTask() {
    Workmanager().registerPeriodicTask(
      "prayer_times_sync",
      "sync_prayer_times",
      frequency: const Duration(hours: 1),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,

      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _loadSavedPrayerTimes() {
    final savedData = _storage.getBox().read('prayer_times');
    if (savedData != null) {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      if (savedData['saved_date'] == today) {
        final pt = PrayerTimes(
          fajr: savedData['fajr'],
          sunrise: savedData['sunrise'],
          dhuhr: savedData['dhuhr'],
          asr: savedData['asr'],
          maghrib: savedData['maghrib'],
          isha: savedData['isha'],
          date: savedData['date'],
        );
        prayerTimes.value = _applyAdjustments(pt);
      }
    }
  }

  PrayerTimes _applyAdjustments(PrayerTimes pt) {
    final adjustments = _storage.loadPrayerAdjustments();
    if (adjustments.isEmpty) return pt;

    return PrayerTimes(
      fajr: _adjustTime(pt.fajr, adjustments['الفجر'] ?? 0),
      sunrise: _adjustTime(pt.sunrise, adjustments['الشروق'] ?? 0),
      dhuhr: _adjustTime(pt.dhuhr, adjustments['الظهر'] ?? 0),
      asr: _adjustTime(pt.asr, adjustments['العصر'] ?? 0),
      maghrib: _adjustTime(pt.maghrib, adjustments['المغرب'] ?? 0),
      isha: _adjustTime(pt.isha, adjustments['العشاء'] ?? 0),
      date: pt.date,
    );
  }

  String _adjustTime(String time, int minutes) {
    if (minutes == 0) return time;
    final format = DateFormat('HH:mm');
    final dateTime = format.parse(time);
    final adjusted = dateTime.add(Duration(minutes: minutes));
    return format.format(adjusted);
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    if (prayerTimes.value == null) return;

    final now = DateTime.now();
    final nextTime = _getNextPrayerDateTime();

    final difference = nextTime.difference(now);
    if (difference.isNegative) {
      timeRemaining.value = '00:00:00';
    } else {
      String twoDigits(int n) => n.toString().padLeft(2, "0");
      String hours = twoDigits(difference.inHours);
      String minutes = twoDigits(difference.inMinutes.remainder(60));
      String seconds = twoDigits(difference.inSeconds.remainder(60));
      timeRemaining.value = "$hours:$minutes:$seconds";
    }
  }

  DateTime _getNextPrayerDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('HH:mm');

    final times = {
      'الفجر': prayerTimes.value!.fajr,
      'الظهر': prayerTimes.value!.dhuhr,
      'العصر': prayerTimes.value!.asr,
      'المغرب': prayerTimes.value!.maghrib,
      'العشاء': prayerTimes.value!.isha,
    };

    for (var entry in times.entries) {
      final prayerTime = formatter.parse(entry.value);
      final prayerDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        prayerTime.hour,
        prayerTime.minute,
      );
      if (prayerDateTime.isAfter(now)) {
        return prayerDateTime;
      }
    }

    final fajrTime = formatter.parse(prayerTimes.value!.fajr);
    return DateTime(
      now.year,
      now.month,
      now.day + 1,
      fajrTime.hour,
      fajrTime.minute,
    );
  }

  Future<void> fetchPrayerTimes() async {
    try {
      isLoading.value = true;
      error.value = '';

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        error.value = 'خدمة الموقع غير مفعلة';
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          error.value = 'تم رفض إذن الوصول للموقع';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        error.value = 'أذونات الموقع مرفوضة بشكل دائم';
        return;
      }

      Position position = await Geolocator.getCurrentPosition();

      final url = Uri.parse(
        'https://api.aladhan.com/v1/timings/${DateTime.now().millisecondsSinceEpoch ~/ 1000}?latitude=${position.latitude}&longitude=${position.longitude}&method=4',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final pt = PrayerTimes.fromJson(data);

        // Save to storage (original times)
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        var map = pt.toMap();
        map['saved_date'] = today;
        _storage.getBox().write('prayer_times', map);

        prayerTimes.value = _applyAdjustments(pt);

        _updateCountdown();
        _scheduleAllNotifications();
        _updateHomeWidget();
      } else {
        error.value = 'فشل في جلب مواقيت الصلاة';
      }
    } catch (e) {
      error.value = 'حدث خطأ: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void updateAdjustments(String name, int minutes) {
    var adjustments = _storage.loadPrayerAdjustments();
    adjustments[name] = minutes;
    _storage.savePrayerAdjustments(adjustments);

    // Re-apply to current times
    final savedData = _storage.getBox().read('prayer_times');
    if (savedData != null) {
      final pt = PrayerTimes(
        fajr: savedData['fajr'],
        sunrise: savedData['sunrise'],
        dhuhr: savedData['dhuhr'],
        asr: savedData['asr'],
        maghrib: savedData['maghrib'],
        isha: savedData['isha'],
        date: savedData['date'],
      );
      prayerTimes.value = _applyAdjustments(pt);
      _updateCountdown();
      _scheduleAllNotifications();
      _updateHomeWidget();
    }
  }

  void _scheduleAllNotifications() async {
    if (prayerTimes.value == null) return;

    await _notifications.cancelAllNotifications();

    final isEnabled = _storage.getBox().read('notifications_enabled') ?? true;
    if (!isEnabled) return;

    final times = {
      'الفجر': prayerTimes.value!.fajr,
      'الظهر': prayerTimes.value!.dhuhr,
      'العصر': prayerTimes.value!.asr,
      'المغرب': prayerTimes.value!.maghrib,
      'العشاء': prayerTimes.value!.isha,
    };

    int id = 0;
    final now = DateTime.now();
    final formatter = DateFormat('HH:mm');

    for (var entry in times.entries) {
      final prayerTime = formatter.parse(entry.value);
      DateTime prayerDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        prayerTime.hour,
        prayerTime.minute,
      );

      // If the prayer time has already passed today, schedule for tomorrow
      if (prayerDateTime.isBefore(now)) {
        prayerDateTime = prayerDateTime.add(const Duration(days: 1));
      }

      await _notifications.schedulePrayerNotification(
        id: id++,
        title: 'حان وقت صلاة ${entry.key}',
        body: 'أرحنا بها يا بلال',
        scheduledDate: prayerDateTime,
      );
    }
  }

  String getNextPrayerName() {
    if (prayerTimes.value == null) return '';
    final now = DateTime.now();
    final formatter = DateFormat('HH:mm');

    final times = {
      'الفجر': prayerTimes.value!.fajr,
      'الظهر': prayerTimes.value!.dhuhr,
      'العصر': prayerTimes.value!.asr,
      'المغرب': prayerTimes.value!.maghrib,
      'العشاء': prayerTimes.value!.isha,
    };

    for (var entry in times.entries) {
      final prayerTime = formatter.parse(entry.value);
      final prayerDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        prayerTime.hour,
        prayerTime.minute,
      );
      if (prayerDateTime.isAfter(now)) {
        return entry.key;
      }
    }

    return 'الفجر';
  }

  String formatToAMPM(String time) {
    if (time.isEmpty) return '';
    try {
      final inputFormat = DateFormat('HH:mm');
      final outputFormat = DateFormat('hh:mm a'); // Standard AM/PM
      final dateTime = inputFormat.parse(time);
      String formatted = outputFormat.format(dateTime);

      // Localize AM/PM to Arabic if possible, or just keep it simple.
      // Usually users prefer 'ص' for AM and 'م' for PM in Arabic apps.
      return formatted.replaceAll('AM', 'ص').replaceAll('PM', 'م');
    } catch (e) {
      return time;
    }
  }

  String getNextPrayerTimeFormatted() {
    if (prayerTimes.value == null) return '';
    final name = getNextPrayerName();
    String time = '';
    switch (name) {
      case 'الفجر':
        time = prayerTimes.value!.fajr;
        break;
      case 'الظهر':
        time = prayerTimes.value!.dhuhr;
        break;
      case 'العصر':
        time = prayerTimes.value!.asr;
        break;
      case 'المغرب':
        time = prayerTimes.value!.maghrib;
        break;
      case 'العشاء':
        time = prayerTimes.value!.isha;
        break;
    }
    return formatToAMPM(time);
  }

  void _updateHomeWidget() async {
    if (prayerTimes.value == null) return;

    final nextName = getNextPrayerName();
    final nextTime = _getNextPrayerDateTime();
    final timestamp = nextTime.millisecondsSinceEpoch;

    await HomeWidget.setAppGroupId('group.muslim.athkar');

    await HomeWidget.saveWidgetData<String>('next_prayer_name', nextName);
    await HomeWidget.saveWidgetData<int>('next_prayer_timestamp', timestamp);

    await HomeWidget.updateWidget(
      name: 'PrayerWidgetProvider',
      androidName: 'PrayerWidgetProvider',
      iOSName: 'PrayerWidget',
    );
  }
}
