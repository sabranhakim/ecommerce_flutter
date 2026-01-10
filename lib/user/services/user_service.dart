import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import 'auth_service.dart';

class UserService {
  final String _baseUrl = 'http://10.101.157.163:4000'; // Placeholder URL
  final AuthService _authService = AuthService();

  Future<List<User>> getUsers() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('$_baseUrl/users'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<void> createUser(User user, String password) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/users'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, String>{
        'name': user.name,
        'email': user.email,
        'password': password,
        'role': user.role,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create user');
    }
  }
}
