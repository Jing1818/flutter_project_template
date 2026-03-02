import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../api/clients/device_api.dart';

import '../database/database_helper.dart';

class DeviceService {
  static final DeviceService instance = DeviceService._();
  DeviceService._();

  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString('device_id');
    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await prefs.setString('device_id', deviceId);
    }
    return deviceId;
  }

  /// **Dev Only**: Switch User (Device ID) and save to history
  Future<void> switchUser(String newDeviceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('device_id', newDeviceId);

    // Save to history
    List<String> history = prefs.getStringList('device_history') ?? [];
    if (!history.contains(newDeviceId)) {
      history.add(newDeviceId);
      await prefs.setStringList('device_history', history);
    }
  }

  /// **Dev Only**: Get Device History
  Future<List<String>> getDeviceHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('device_history') ?? [];
  }

  /// **Dev Only**: Remove from history
  Future<void> removeFromHistory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('device_history') ?? [];
    history.remove(id);
    await prefs.setStringList('device_history', history);
  }

  /// **Dev Only**: Clear local cache for current user before switching
  Future<void> clearUserData() async {
    // Note: Since we don't have user-specific DB tables yet (all data in one table),
    // and this is a dev tool, we assume 'switching user' means we want to see
    // the new user's data.
    // Ideally, we should delete DB records for the OLD user if we wanted to 'clean up',
    // but usually in dev switching we just want to load new data.
    // However, if there are any SharedPreferences keys that are user-specific
    // but not keyed by deviceId, they should be cleared here.

    final prefs = await SharedPreferences.getInstance();
    // Example: Clear 'received_echo_count' if it's not device-specific
    await prefs.remove('received_echo_count');
    // Clear other potential user-specific flags
    await prefs.remove('is_privacy_lock_enabled');

    // Clear all DB tables (Since we share DB for now)
    await DatabaseHelper.instance.clearAllTables();
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    return DeviceApi.instance.register(data);
  }
}
