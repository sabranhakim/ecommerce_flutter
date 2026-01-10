import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart'; // Import flutter material for ChangeNotifier
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  final String _baseUrl = 'http://10.101.157.163:4000'; // Placeholder URL
  User? _user;

  User? get user => _user;

  Future<void> _saveUserAndToken(User user, String token) async {
    final prefs = await SharedPreferences.getInstance();
    final userData = jsonEncode({
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'role': user.role,
    });
    await prefs.setString('userData', userData);
    await prefs.setString('token', token);
    print('AuthService: User ID ${user.id} saved to SharedPreferences.');
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userData')) {
      print('AuthService: No user data found in SharedPreferences.');
      return false;
    }
    final extractedUserData = jsonDecode(prefs.getString('userData')!);
    _user = User.fromJson(extractedUserData);
    print('AuthService: Auto-login successful for userId: ${_user!.id}');
    notifyListeners(); // Notify listeners after user is set
    return true;
  }

  Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _user = User.fromJson(data['user']);
      await _saveUserAndToken(_user!, data['token']);
      print('AuthService: Login successful for userId: ${_user!.id}');
      notifyListeners(); // Notify listeners after user is set
      return _user!;
    } else {
      print('AuthService: Login failed with status ${response.statusCode}');
      throw Exception('Failed to login');
    }
  }

  Future<void> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 201) {
      print('AuthService: Registration failed with status ${response.statusCode}');
      throw Exception('Failed to register');
    } else {
      print('AuthService: Registration successful.');
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> logout() async {
    print('AuthService: Logging out user ID: ${_user?.id}');
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userData');
    print('AuthService: User data and token removed from SharedPreferences.');
    notifyListeners(); // Notify listeners after user is cleared
  }
}
