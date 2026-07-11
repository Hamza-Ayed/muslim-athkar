import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await GetStorage.init();
      final box = GetStorage();
      
      // Get location
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 15),
        );
      } catch (e) {
        // Fallback to last known if current fails
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) return true;

      // Fetch prayer times
      final url = Uri.parse(
        'https://api.aladhan.com/v1/timings/${DateTime.now().millisecondsSinceEpoch ~/ 1000}?latitude=${position.latitude}&longitude=${position.longitude}&method=4',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final timings = data['data']['timings'];
        
        final ptMap = {
          'fajr': timings['Fajr'],
          'sunrise': timings['Sunrise'],
          'dhuhr': timings['Dhuhr'],
          'asr': timings['Asr'],
          'maghrib': timings['Maghrib'],
          'isha': timings['Isha'],
          'date': data['data']['date']['readable'],
          'saved_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        };

        // Save to storage
        await box.write('prayer_times', ptMap);

        // Update Home Widget
        await _updateHomeWidget(ptMap);
      }
    } catch (e) {
      print('Background Task Error: $e');
    }
    return true;
  });
}

Future<void> _updateHomeWidget(Map<String, dynamic> pt) async {
  final now = DateTime.now();
  final formatter = DateFormat('HH:mm');
  
  final times = {
    'الفجر': pt['fajr'] as String,
    'الظهر': pt['dhuhr'] as String,
    'العصر': pt['asr'] as String,
    'المغرب': pt['maghrib'] as String,
    'العشاء': pt['isha'] as String,
  };

  String nextName = 'الفجر';
  DateTime? nextTime;

  for (var entry in times.entries) {
    final prayerTime = formatter.parse(entry.value);
    final prayerDateTime = DateTime(now.year, now.month, now.day, prayerTime.hour, prayerTime.minute);
    if (prayerDateTime.isAfter(now)) {
      nextName = entry.key;
      nextTime = prayerDateTime;
      break;
    }
  }

  if (nextTime == null) {
    // Next day's Fajr
    final prayerTime = formatter.parse(times['الفجر']!);
    nextTime = DateTime(now.year, now.month, now.day + 1, prayerTime.hour, prayerTime.minute);
    nextName = 'الفجر';
  }

  await HomeWidget.setAppGroupId('group.muslim.athkar');
  await HomeWidget.saveWidgetData<String>('next_prayer_name', nextName);
  await HomeWidget.saveWidgetData<int>('next_prayer_timestamp', nextTime.millisecondsSinceEpoch);
  
  await HomeWidget.updateWidget(
    name: 'PrayerWidgetProvider', // Matches the name in AndroidManifest
    androidName: 'PrayerWidgetProvider',
    iOSName: 'PrayerWidget',
  );
}
