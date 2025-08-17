import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  List<UserModel> _users = [];
  bool _isLoading = false;

  UserModel? get user => _user;
  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;

  /// LOGIN
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final loggedInUser = await _authService.login(email, password);
    _isLoading = false;

    if (loggedInUser != null) {
      _user = loggedInUser;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('id', _user!.id.toString());
      await prefs.setString('username', _user!.username);
      await prefs.setString('email', _user!.email);
      await prefs.setString('role', _user!.role);
      notifyListeners();
      return true;
    }

    notifyListeners();
    return false;
  }

  /// REGISTER
  Future<bool> register(
      String username, String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.register(username, email, password, role);
    _isLoading = false;
    notifyListeners();
    return success;
  }

  /// FETCH ALL USERS
  Future<void> fetchUsers() async {
    _isLoading = true;
    notifyListeners();
    try {
      _users = await _authService.getAllUsers();
    } catch (e) {
      print('Error fetching users: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  /// LOGOUT
  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
