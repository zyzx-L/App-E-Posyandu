import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/bidan/models/schedule_model_page.dart';

class HomeBidanController {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, int>> getSummaryToday() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return {'totalKunjungan': 0, 'imunisasiTerjadwal': 0};

    try {
      final today = DateTime.now().toIso8601String().split('T').first;

      final schedules = await _supabase
          .from('schedules')
          .select('id, notes')
          .eq('bidan_id', user.id)
          .gte('appointment_time', today)
          .lt(
              'appointment_time',
              DateTime.now()
                  .add(const Duration(days: 1))
                  .toIso8601String()
                  .split('T')
                  .first);

      final totalKunjungan = schedules.length;

      final imunisasiTerjadwal = schedules.where((s) {
        final notes = s['notes']?.toString().toLowerCase() ?? '';
        return notes.contains('imunisasi');
      }).length;

      return {
        'totalKunjungan': totalKunjungan,
        'imunisasiTerjadwal': imunisasiTerjadwal,
      };
    } catch (e) {
      print('Error fetching summary: $e');
      return {'totalKunjungan': 0, 'imunisasiTerjadwal': 0};
    }
  }

  Future<List<ScheduleModel>> getUpcomingSchedules() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    try {
      final now = DateTime.now().toIso8601String();
      final threeDaysLater =
          DateTime.now().add(const Duration(days: 3)).toIso8601String();

      final response = await _supabase
          .from('schedules')
          .select('*')
          .eq('bidan_id', user.id)
          .gte('appointment_time', now)
          .lt('appointment_time', threeDaysLater)
          .order('appointment_time', ascending: true);

      return (response as List)
          .map((json) => ScheduleModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching schedules: $e');
      return [];
    }
  }
}
