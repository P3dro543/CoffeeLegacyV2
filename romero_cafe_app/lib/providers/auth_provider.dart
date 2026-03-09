import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isAuthenticated = false;
  String? _token;
  int? _userId;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;
  int? get userId => _userId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;


  AuthProvider() {
    _checkAuthStatus();
  }


  Future<void> _checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    final token = await _authService.getToken();
    final userId = await _authService.getUserId();

    if (token != null && userId != null) {
      _isAuthenticated = true;
      _token = token;
      _userId = userId;
    }

    _isLoading = false;
    notifyListeners();
  }


  Future<bool> register({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.register(
      nombre: nombre,
      correo: correo,
      password: password,
    );

    _isLoading = false;

    if (result['success']) {
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }


  Future<bool> login({
    required String correo,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(
      correo: correo,
      password: password,
    );

    _isLoading = false;

    if (result['success']) {
      _token = result['token'];
      _isAuthenticated = true;
      
     
      final decodedUserId = _authService.decodeToken(_token!);
      if (decodedUserId != null) {
        _userId = decodedUserId;
        await _authService.saveUserId(decodedUserId);
      }
      
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

 
  Future<void> logout() async {
    await _authService.logout();
    _isAuthenticated = false;
    _token = null;
    _userId = null;
    _errorMessage = null;
    notifyListeners();
  }


  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}