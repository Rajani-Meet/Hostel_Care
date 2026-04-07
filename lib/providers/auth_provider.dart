import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hostel_care/models/user_model.dart';
import 'package:hostel_care/repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  final AuthRepository _authRepository = AuthRepository();
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authRepository.login(email, password);
      if (user != null) {
        _user = user;
        await _saveSession(user.id);
        notifyListeners();
        return null; // Success
      }
      return "Invalid email or password";
    } catch (e) {
      debugPrint("Login error: $e");
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> register(
    String name,
    String email,
    String password,
    String role, {
    String? hostelId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authRepository.register(
        name,
        email,
        password,
        role,
        hostelId: hostelId,
      );
      _user = user;
      await _saveSession(user.id);
      notifyListeners();
      return null; // Success
    } catch (e) {
      debugPrint("Registration error: $e");
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    notifyListeners();
  }

  Future<void> _saveSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', userId);
  }

  Future<void> checkSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId != null) {
        final user = await _authRepository.getUserById(userId);
        if (user != null) {
          _user = user;
        }
      }
    } catch (e) {
      debugPrint("Session restoration error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
