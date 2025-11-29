// file: lib/features/profile/controllers/edit_profile_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfileController {
  final SupabaseClient _supabase = Supabase.instance.client;

  String get _userId => _supabase.auth.currentUser!.id;

  Future<bool> saveProfile({
    required String username,
    required String bio,
    required String email,
    required String phone,
    required String? gender,
    required String? avatarUrl,
  }) async {
    try {
      await _supabase.from('profiles').update({
        'username': username,
        'bio': bio,
        'phone_number': phone,
        'gender': gender,
        'avatar_url': avatarUrl,
      }).eq('id', _userId);

      return true;
    } on PostgrestException catch (e) {
      print("Supabase Error: ${e.message}");
      return false;
    } catch (e) {
      print("General Error: $e");
      return false;
    }
  }

  Future<void> updateAvatar(String source) async {
    print("Simulasi update avatar dari: $source");
  }

  Future<Map<String, dynamic>?> getCurrentProfile() async {
    try {
      final res =
          await _supabase.from('profiles').select().eq('id', _userId).single();

      final email = _supabase.auth.currentUser!.email;

      final data = Map<String, dynamic>.from(res);
      data['email'] = email;

      return data;
    } catch (e) {
      print("Error fetch: $e");
      return null;
    }
  }
}
