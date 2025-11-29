// file: lib/features/orangtua/controllers/profile_orangtua_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileOrangTuaController {
  final SupabaseClient _supabase = Supabase.instance.client;

  String getParentName() {
    return _supabase.auth.currentUser?.userMetadata?['username'] ?? 'Orang Tua';
  }

  Future<Map<String, dynamic>?> getChildSummary() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final childResponse = await _supabase
          .from('children')
          .select('id, nama_lengkap, tanggal_lahir')
          .eq('parent_id', user.id)
          .limit(1)
          .maybeSingle();

      if (childResponse == null) return null;

      final childData = childResponse;
      final childId = childData['id'];
      final namaAnak = childData['nama_lengkap'];

      final tglLahir = DateTime.parse(childData['tanggal_lahir']);
      final ageInMonths = DateTime.now().difference(tglLahir).inDays ~/ 30;

      final lastRecordResponse = await _supabase
          .from('growth_records')
          .select('weight_kg, height_cm, status_gizi')
          .eq('child_id', childId)
          .order('measurement_date', ascending: false)
          .limit(1)
          .maybeSingle();

      String statusGizi = 'N/A';
      double lastWeight = 0.0;

      if (lastRecordResponse != null) {
        final record = lastRecordResponse;

        statusGizi = record['status_gizi'] ?? 'N/A';
        lastWeight = (record['weight_kg'] as num?)?.toDouble() ?? 0.0;
      }

      return {
        'childName': namaAnak,
        'childId': childId,
        'ageInMonths': ageInMonths,
        'lastWeight': lastWeight,
        'statusGizi': statusGizi,
      };
    } catch (e) {
      print('Error fetching profile summary: $e');
      return null;
    }
  }
}
