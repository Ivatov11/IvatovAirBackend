
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Build with:
/// flutter build apk --dart-define=API_BASE_URL=https://YOUR-SERVICE.onrender.com
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://YOUR-SERVICE.onrender.com',
);

class AuthApi {
  static Future<Map<String, dynamic>> register({
    required String phone,
    required String email,
    required String password,
  }) async {
    return _post('/auth/register', {
      'phone': phone,
      'email': email,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    return _post('/auth/login', {
      'identifier': identifier,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$apiBaseUrl$path');
    final response = await http
        .post(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body))
        .timeout(const Duration(seconds: 25));
    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {}
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error'] ?? 'Server bilan bog‘lanishda xatolik');
    }
    return data;
  }
}
