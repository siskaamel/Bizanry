import 'dart:convert';
import 'package:http/http.dart' as http;
import '../providers/api_provider.dart';

class AuthService {

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {

    final response = await http.post(
      Uri.parse("${ApiProvider.baseUrl}/auth/login"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }

  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {

    final response = await http.post(
      Uri.parse("${ApiProvider.baseUrl}/auth/register"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }
}