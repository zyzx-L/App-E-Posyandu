// file: lib/features/anak/controllers/jadwal_controller.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/features/anak/models/anak_model.dart';
import 'package:myapp/features/anak/models/imunisasi_model_page.dart';

class JadwalController {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Ambil detail anak berdasarkan parent_id
  Future<AnakModel?> getChildDetail(String userId) async {
    try {
      final response = await _supabase
          .from('children')
          .select('*')
          .eq('parent_id', userId)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;

      final data = Map<String, dynamic>.from(response);
      return AnakModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching child detail: $e');
      return null;
    }
  }

  /// Ambil semua jadwal imunisasi
  Future<List<ImunisasiModel>> getAllImunisasiRecords(String childId) async {
    try {
      final response = await _supabase
          .from('imunisasi')
          .select('*')
          .eq('child_id', childId)
          .order('schedule_date', ascending: true);

      final List<Map<String, dynamic>> dataList =
          List<Map<String, dynamic>>.from(response);

      return dataList.map((json) => ImunisasiModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching all immunization records: $e');
      throw Exception('Gagal memuat jadwal imunisasi: $e');
    }
  }
}
