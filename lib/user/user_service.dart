// lib/user/user_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'user_model.dart';

class UserService {
  static const String baseUrl = 'http://125.209.66.147:5001/api/users';
  static String? _token;

  static Future<bool> login() async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/signin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'usernameOrEmail': 'superadmin',
        'password': 'admin123',
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['token'] ?? data['accessToken'];
      return _token != null;
    }
    return false;
  }

  static Future<String> _getToken() async {
    if (_token == null) await login();
    return _token!;
  }

  static Future<List<User>> fetchUsers({int page = 0, int size = 100}) async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/users?page=$page&size=$size'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> usersJson = data['content'] ?? data;
      return usersJson.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load users: ${response.statusCode}');
    }
  }

  static Future<User> createUser(Map<String, dynamic> userData) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(userData),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create user');
    }
  }

  static Future<User> updateUser(int userId, Map<String, dynamic> userData) async {
    final token = await _getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/users/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(userData),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update user');
    }
  }

  static Future<void> deleteUser(int userId) async {
    final token = await _getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/users/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete user');
    }
  }
}