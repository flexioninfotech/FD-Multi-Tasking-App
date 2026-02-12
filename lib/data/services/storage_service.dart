import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather__charge/data/models/battery_settings.dart';
import 'package:weather__charge/data/models/weather_data.dart';
import 'package:weather__charge/data/models/parking_timer.dart';

class StorageService {
  static const String _batterySettingsKey = 'battery_settings';
  static const String _weatherDataKey = 'weather_data';
  static const String _parkingTimerKey = 'parking_timer';
  static const String _themeKey = 'theme_mode';

  static SharedPreferences? _prefs;

  static Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get _preferences {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call StorageService.initialize() first.');
    }
    return _prefs!;
  }

  // Battery Settings
  static Future<void> saveBatterySettings(BatterySettings settings) async {
    final json = jsonEncode(settings.toJson());
    await _preferences.setString(_batterySettingsKey, json);
  }

  static BatterySettings loadBatterySettings() {
    final json = _preferences.getString(_batterySettingsKey);
    if (json == null) return const BatterySettings();
    return BatterySettings.fromJson(jsonDecode(json));
  }

  // Weather Data
  static Future<void> saveWeatherData(WeatherData weatherData) async {
    final json = jsonEncode(weatherData.toJson());
    await _preferences.setString(_weatherDataKey, json);
  }

  static WeatherData? loadWeatherData() {
    final json = _preferences.getString(_weatherDataKey);
    if (json == null) return null;
    try {
      return WeatherData.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  // Parking Timer
  static Future<void> saveParkingTimer(ParkingTimer timer) async {
    final json = jsonEncode(timer.toJson());
    await _preferences.setString(_parkingTimerKey, json);
  }

  static ParkingTimer? loadParkingTimer() {
    final json = _preferences.getString(_parkingTimerKey);
    if (json == null) return null;
    try {
      return ParkingTimer.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  // Theme Mode
  static Future<void> saveThemeMode(bool isDarkMode) async {
    await _preferences.setBool(_themeKey, isDarkMode);
  }

  static bool loadThemeMode() {
    return _preferences.getBool(_themeKey) ?? false;
  }

  // Clear all data
  static Future<void> clearAll() async {
    await _preferences.clear();
  }
}