import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  // SIGNUP
  Future<AuthResponse> signUp(String email, String password) async {
    return await supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  // LOGIN
  Future<AuthResponse> signIn(String email, String password) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // LOGOUT
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  // CURRENT USER
  User? currentUser() {
    return supabase.auth.currentUser;
  }

  // UPDATE ROLE
  Future<void> updateRole(String role) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    // Update metadata (role)
    await supabase.auth.updateUser(
      UserAttributes(
        data: {
          'role': role,
        },
      ),
    );

    // Simpan juga di tabel profiles
    await supabase.from("profiles").upsert({
      'id': user.id,
      'role': role,
    });
  }
}
