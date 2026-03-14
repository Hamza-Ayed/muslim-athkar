import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../core/constants/app_constants.dart';

class StorageService extends GetxService {
  final _storage = GetStorage();

  GetStorage getBox() => _storage;

  Future<StorageService> init() async {
    return this;
  }

  void saveThemeMode(bool isDarkMode) {
    _storage.write(AppConstants.keyThemeMode, isDarkMode);
  }

  bool loadThemeMode() {
    return _storage.read(AppConstants.keyThemeMode) ?? false;
  }

  void saveFontSize(double size) {
    _storage.write(AppConstants.keyFontSize, size);
  }

  double loadFontSize() {
    return _storage.read(AppConstants.keyFontSize) ?? 18.0;
  }

  void setHapticEnabled(bool enabled) {
    _storage.write(AppConstants.keyHapticEnabled, enabled);
  }

  bool isHapticEnabled() {
    return _storage.read(AppConstants.keyHapticEnabled) ?? true;
  }

  void saveDataVersion(int version) {
    _storage.write(AppConstants.keyDataVersion, version);
  }

  int getDataVersion() {
    return _storage.read(AppConstants.keyDataVersion) ?? 0;
  }

  void savePrayerAdjustments(Map<String, int> adjustments) {
    _storage.write(AppConstants.keyPrayerAdjustments, adjustments);
  }

  Map<String, int> loadPrayerAdjustments() {
    final data = _storage.read(AppConstants.keyPrayerAdjustments);
    if (data == null) return {};
    return Map<String, int>.from(data);
  }
}
