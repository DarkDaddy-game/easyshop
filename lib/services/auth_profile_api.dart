import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthProfileApi {
  static const String _baseUrl = 'https://dummyjson.com/auth';
  static String? accessToken;
  static String? currentUsername;

  static final Map<String, String> _demoPasswords = {
    'trandinhlam': '123456',
    'admin': 'admin123',
  };

  static bool isDemoAccount(String username) =>
      _demoPasswords.containsKey(username);

  static bool changeDemoPassword({
    required String username,
    required String currentPassword,
    required String newPassword,
  }) {
    final stored = _demoPasswords[username];
    if (stored == null || stored != currentPassword) {
      return false;
    }
    _demoPasswords[username] = newPassword;
    return true;
  }

  // 1. Login API (POST)
  static Future<bool> login(String username, String password) async {
    if (_demoPasswords[username] == password) {
      await Future.delayed(const Duration(milliseconds: 350));
      accessToken = username == 'admin'
          ? 'token_admin_shopeasy_2026'
          : 'token_trandinhlam_husc_2026';
      currentUsername = username;
      return true;
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
              'expiresInMins': 60,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        accessToken = data['accessToken'] as String?;
        currentUsername = username;
        return accessToken != null;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // 2. Profile API (GET kèm Bearer Token)
  static Future<Map<String, dynamic>> getProfile() async {
    if (accessToken == 'token_admin_shopeasy_2026' ||
        currentUsername == 'admin') {
      await Future.delayed(const Duration(milliseconds: 250));
      const adminMockJson = '''
      {
        "username": "admin",
        "fullName": "Admin ShopEasy",
        "role": "Quản trị viên hệ thống",
        "email": "admin@shopeasy.vn",
        "posts": "48",
        "followers": 3200,
        "following": "25",
        "accountType": "admin"
      }
      ''';
      return jsonDecode(adminMockJson) as Map<String, dynamic>;
    }

    if (accessToken == 'token_trandinhlam_husc_2026' || accessToken == null) {
      await Future.delayed(const Duration(milliseconds: 250));
      const customerMockJson = '''
      {
        "username": "trandinhlam",
        "fullName": "Trần Đình Lãm",
        "role": "Sinh viên Công nghệ thông tin",
        "email": "23t1020295@gmail.com",
        "posts": "120",
        "followers": 1500,
        "following": "180",
        "accountType": "customer"
      }
      ''';
      return jsonDecode(customerMockJson) as Map<String, dynamic>;
    }

    final response = await http
        .get(
          Uri.parse('$_baseUrl/me'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final apiRole = (data['role'] as String?)?.toLowerCase();
      return {
        'username': data['username'] ?? currentUsername ?? 'user',
        'fullName': '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim(),
        'role': data['company']?['title'] ?? 'Khách hàng ShopEasy',
        'email': data['email'] ?? '',
        'posts': '120',
        'followers': 1500,
        'following': '180',
        'accountType': apiRole == 'admin' ? 'admin' : 'customer',
      };
    } else {
      throw Exception('Không thể tải thông tin hồ sơ (${response.statusCode})');
    }
  }

  static void logout() {
    accessToken = null;
    currentUsername = null;
  }
}
