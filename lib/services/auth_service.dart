import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class AuthService {
  // Simulator latency for realism
  Future<void> _simulateNetworkDelay() async {
    await Future.delayed(const Duration(milliseconds: 800));
  }

  // Keys for SharedPreferences
  static const String _sessionKey = 'current_user_email';

  // Register a new user with Role
  Future<bool> register(String email, String password, String role) async {
    await _simulateNetworkDelay();
    final prefs = await SharedPreferences.getInstance();

    final userKey = 'user_pass_$email';
    if (prefs.containsKey(userKey)) {
      return false; // User already exists
    }

    // Storing as "password|role"
    await prefs.setString(userKey, "$password|$role");
    return true;
  }

  // Login user and return their role if successful
  Future<String?> login(String email, String password) async {
    await _simulateNetworkDelay();
    final prefs = await SharedPreferences.getInstance();

    final userKey = 'user_pass_$email';
    final storedValue = prefs.getString(userKey);

    if (storedValue != null) {
      final parts = storedValue.split('|');
      if (parts.isNotEmpty && parts[0] == password) {
        // Password matches
        final role = parts.length > 1
            ? parts[1]
            : 'student'; // Default to student
        await prefs.setString(_sessionKey, email);
        return role;
      }
    }
    return null;
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  // Check if user is logged in
  Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  // Get User Role (Helper for session restore)
  Future<String> getUserRole(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final userKey = 'user_pass_$email';
    final storedValue = prefs.getString(userKey);
    if (storedValue != null) {
      final parts = storedValue.split('|');
      return parts.length > 1 ? parts[1] : 'student';
    }
    return 'student';
  }
}
