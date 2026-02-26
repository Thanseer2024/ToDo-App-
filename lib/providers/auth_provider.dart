import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  bool _isInitialized = false;

  User? get user => _user;
  bool get isLoading => _isLoading;

  // Dummy user data for testing
  final User _dummyUser = User(
    id: '1',
    fullName: 'Test User',
    email: 'test@example.com',
  );
  final String _dummyPassword = 'password123';

  Future<void> init() async {
    if (_isInitialized) return;
    await _loadUser();
    _isInitialized = true;
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    if (email == _dummyUser.email && password == _dummyPassword) {
      _user = _dummyUser;
      await _saveUser();
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(String fullName, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    _user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: fullName,
      email: email,
    );

    await _saveUser();
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _user = null;
    final box = await Hive.openBox('auth_box');
    await box.delete('user_session');
    notifyListeners();
  }

  Future<void> _saveUser() async {
    final box = await Hive.openBox('auth_box');
    if (_user != null) {
      final userData = json.encode(_user!.toJson());
      await box.put('user_session', userData);
    }
  }

  Future<void> _loadUser() async {
    final box = await Hive.openBox('auth_box');
    final userData = box.get('user_session');
    if (userData != null) {
      _user = User.fromJson(json.decode(userData));
      notifyListeners();
    }
  }
}
