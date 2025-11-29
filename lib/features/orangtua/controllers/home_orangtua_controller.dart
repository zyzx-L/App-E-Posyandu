// file: lib/features/orangtua/controllers/home_orangtua_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/anak/models/anak_model.dart';
import 'package:myapp/features/anak/models/imunisasi_model_page.dart';
import 'package:flutter/foundation.dart';

class HomeOrangTuaController {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<AnakModel?> getPrimaryChild() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final data = await _supabase
          .from('children')
          .select()
          .eq('parent_id', user.id)
          .limit(1)
          .maybeSingle();

      if (data == null) return null;

      return AnakModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching primary child: $e');
      return null;
    }
  }

  Future<ImunisasiModel?> getNextImmunizationReminder(String childId) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();

      final data = await _supabase
          .from('imunisasi')
          .select()
          .eq('child_id', childId)
          .eq('is_completed', false)
          .gte('schedule_date', now)
          .order('schedule_date', ascending: true)
          .limit(1)
          .maybeSingle();

      if (data == null) return null;

      return ImunisasiModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching next immunization: $e');
      return null;
    }
  }
}
