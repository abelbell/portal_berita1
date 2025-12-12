import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  Future loadUser() async {
    _user = await _authService.getUser();
    notifyListeners();
  }

  Future<Map> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.login(email, password);

    if (result['success']) {
      _user = result['user'];
    }

    _isLoading = false;
    notifyListeners();

    return result;
  }

  Future<Map> register(String name, String email, String password, String passwordConfirmation) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.register(name, email, password, passwordConfirmation);

    if (result['success']) {
      _user = result['user'];
    }

    _isLoading = false;
    notifyListeners();

    return result;
  }

  Future logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
}