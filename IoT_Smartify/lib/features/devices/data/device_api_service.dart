import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/session_manager.dart';

class DeviceApiService {
  static String get baseUrl => '${ApiConfig.baseUrl}/api/devices';

  static Future<List<DeviceModel>> getMyDevices() async {
    final userId = SessionManager.currentUserId ?? 1;
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/my-devices'),
        headers: {
          'Content-Type': 'application/json',
          'x-user-id': userId.toString(),
        },
      );

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['data'] != null) {
        final List data = decoded['data'];
        return data.map((e) => DeviceModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetch devices: $e');
      return [];
    }
  }

  static Future<DeviceModel?> scanRegister(String qrData) async {
    final userId = SessionManager.currentUserId ?? 1;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/scan-register'),
        headers: {
          'Content-Type': 'application/json',
          'x-user-id': userId.toString(),
        },
        body: jsonEncode({'qrData': qrData}),
      );

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['data'] != null) {
        return DeviceModel.fromJson(decoded['data']);
      }
      return null;
    } catch (e) {
      debugPrint('Error register device: $e');
      return null;
    }
  }

  static Future<bool> toggleDevice(String id, bool isOn) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$id/toggle'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'isOn': isOn}),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error toggle device: $e');
      return false;
    }
  }

  static Future<bool> deleteDevice(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting device: $e');
      return false;
    }
  }

  static Future<DeviceModel?> provisionRegister({
    required String deviceCode,
    required String deviceName,
    required String deviceType,
    String? room,
  }) async {
    final userId = SessionManager.currentUserId ?? 1;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/provision-register'),
        headers: {
          'Content-Type': 'application/json',
          'x-user-id': userId.toString(),
        },
        body: jsonEncode({
          'deviceCode': deviceCode,
          'deviceName': deviceName,
          'deviceType': deviceType,
          'room': room ?? 'Default Room',
          'wifiProvisioned': true,
        }),
      );

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['data'] != null) {
        return DeviceModel.fromJson(decoded['data']);
      }
      return null;
    } catch (e) {
      debugPrint('Error provision registering device: $e');
      return null;
    }
  }
  static Future<Map<String, dynamic>?> getLatestPower(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$id/latest-power'));
      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['data'] != null) {
        return decoded['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching latest power: $e');
      return null;
    }
  }

  static Future<List<dynamic>> getSchedules(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$id/schedules'));
      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['data'] != null) {
        return decoded['data'] as List<dynamic>;
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching schedules: $e');
      return [];
    }
  }

  static Future<bool> addSchedule(String id, String time, String action) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$id/schedules'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'time': time, 'action': action}),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error adding schedule: $e');
      return false;
    }
  }

  static Future<bool> deleteSchedule(int scheduleId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/schedules/$scheduleId'),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting schedule: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getHistory(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$id/history'));
      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['data'] != null) {
        return decoded['data'] as List<dynamic>;
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching history: $e');
      return [];
    }
  }
}
