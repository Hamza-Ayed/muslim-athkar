import 'package:get/get.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math' as math;

class QiblaController extends GetxController {
  var heading = 0.0.obs;
  var qiblaDirection = 0.0.obs;
  var isLoading = true.obs;
  var hasPermission = false.obs;
  var isLocationServiceEnabled = true.obs;
  var error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Don't auto-init if we want more control, but here we do.
    initQibla();
  }

  Future<void> initQibla() async {
    isLoading.value = true;
    error.value = '';
    
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      isLocationServiceEnabled.value = serviceEnabled;
      if (!serviceEnabled) {
        error.value = 'خدمات الموقع غير مفعلة. يرجى تفعيلها لحساب القبلة.';
        isLoading.value = false;
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          error.value = 'تم رفض إذن الموقع.';
          isLoading.value = false;
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        error.value = 'تم رفض إذن الموقع بشكل دائم. يرجى تفعيله من الإعدادات.';
        isLoading.value = false;
        return;
      }

      hasPermission.value = true;
      await _calculateQibla();
      _listenToCompass();
    } catch (e) {
      error.value = 'حدث خطأ غير متوقع: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _calculateQibla() async {
    const double makkahLat = 21.4225;
    const double makkahLng = 39.8262;

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      
      double lat = position.latitude * math.pi / 180.0;
      double lng = position.longitude * math.pi / 180.0;
      double mLat = makkahLat * math.pi / 180.0;
      double mLng = makkahLng * math.pi / 180.0;

      double y = math.sin(mLng - lng);
      double x = math.cos(lat) * math.tan(mLat) - math.sin(lat) * math.cos(mLng - lng);
      
      double qibla = math.atan2(y, x) * 180.0 / math.pi;
      qiblaDirection.value = (qibla + 360) % 360;
    } catch (e) {
      error.value = 'فشل في الحصول على الموقع: $e';
    }
  }

  void _listenToCompass() {
    FlutterCompass.events?.listen((event) {
      heading.value = event.heading ?? 0.0;
    });
  }
}
