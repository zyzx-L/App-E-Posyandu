// file: lib/features/settings/controllers/settings_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/core/supabase_client.dart';

class SettingsController {
  final SupabaseClient _supabase = supabase;

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Gagal logout: ${e.toString()}');
    }
  }
}
