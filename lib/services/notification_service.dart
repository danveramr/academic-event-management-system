import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_service.dart';

class NotificationService {
  static Future<int> fetchUnreadCount() async {
    final token = await SessionService.token;
    if (token == null) return 0;

    final url = Uri.parse('http://10.0.2.2:5000/notifications/unreadCount');

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['unread'] ?? 0;
    }

    if (response.statusCode == 401) {
      await SessionService.clear();
    }

    return 0;
  }
}
