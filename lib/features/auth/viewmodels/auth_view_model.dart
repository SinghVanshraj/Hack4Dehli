import 'package:flutter/material.dart';
import 'package:hack4delhi/core/services/auth_service.dart';
import 'package:hack4delhi/features/auth/models/app_user.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  UserModel? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  AuthViewModel() {
    _authService.user.listen((userModel) {
      _user = userModel;
      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.signIn(email, password);
    if (result == null) _error = "Login failed";
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signUp(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.signUp(email, password);
    if (result == null) _error = "Sign up failed";
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}