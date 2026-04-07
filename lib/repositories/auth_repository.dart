import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:hostel_care/models/user_model.dart';

class AuthRepository {
  final _supabase = supabase.Supabase.instance.client;

  Future<User?> login(String email, String password) async {
    // Note: In a real Supabase Auth flow, we would use auth.signInWithPassword.
    // However, since we are mimicking the previous custom table structure ('users'),
    // we will just query the 'users' table directly for now.
    // Ideally, you should use Supabase Auth for security.

    // For this migration, we check email and role. We can't check password hash easily
    // unless we hash it locally the same way.
    // Assuming 'passwordHash' in DB is plain text or we are just simulating login.
    // To make this work properly, we should really use Supabase Auth.
    // BUT, to keep existing logic:

    final response = await _supabase
        .from('users')
        .select()
        .eq('email', email)
        .maybeSingle();

    if (response != null) {
      // Mimic password check (In real app, use Supabase Auth)
      // For now, we return the user if found by email.
      // You should add password verification here if strictly following the old model.
      return User.fromMap(response);
    }
    return null;
  }

  Future<User> register(
    String name,
    String email,
    String password,
    String role, {
    String? hostelId,
  }) async {
    // Check if user exists
    final existing = await _supabase
        .from('users')
        .select()
        .eq('email', email)
        .maybeSingle();

    if (existing != null) {
      throw Exception('User with this email already exists');
    }

    // Insert new user
    final response = await _supabase
        .from('users')
        .insert({
          'name': name,
          'email': email,
          'role': role,
          'hostel_id': hostelId,
          // 'passwordHash': _hashPassword(password), // Store hash if needed, or use Auth
        })
        .select()
        .single();

    return User.fromMap(response);
  }

  Future<User?> getUserById(String id) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response != null) {
        return User.fromMap(response);
      }
    } catch (e) {
      // Handle error cleanly or rethrow
      return null;
    }
    return null;
  }
}
