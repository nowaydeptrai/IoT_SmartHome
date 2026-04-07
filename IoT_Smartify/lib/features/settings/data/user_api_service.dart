import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../../../../core/config/api_config.dart';
import 'models/user_profile_model.dart';

class UserApiService {
  static String get baseUrl => '${ApiConfig.baseUrl}/api/users';

  static Future<UserProfileModel?> getCurrentUser(int id) async {
    try {
      debugPrint('Calling API at: $baseUrl/$id');
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['data'] != null) {
        return UserProfileModel.fromJson(decoded['data']);
      } else {
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching user: $e');
      return null;
    }
  }
}
