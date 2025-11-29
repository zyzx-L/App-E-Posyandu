// file: lib/features/auth/controllers/auth_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController {
  final SupabaseClient supabase = Supabase.instance.client;

  // ============================
  // SIGN UP (Sudah diperbaiki)
  // ============================
  Future<User?> signUp({
    required String email,
    required String password,
    required String username,
    required String phoneNumber,
  }) async {
    try {
      final AuthResponse response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await supabase.auth.updateUser(
          UserAttributes(
            data: {
              'username': username,
              'phone_number': phoneNumber,
            },
          ),
        );
      }

      return response.user;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw Exception('Terjadi kesalahan saat pendaftaran: $e');
    }
  }
}
