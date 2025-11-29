import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/kms/models/growth_record_model.dart';
import 'package:myapp/features/anak/models/anak_model.dart';

class KMSController {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<GrowthRecordModel>> getGrowthRecords(String childId) async {
    try {
      final response = await _supabase
          .from('growth_records')
          .select('*')
          .eq('child_id', childId)
          .order('measurement_date', ascending: true);

      return (response as List)
          .map((json) => GrowthRecordModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching growth records: $e');
      throw Exception('Gagal memuat data KMS: ${e.toString()}');
    }
  }

  Future<AnakModel?> getChildDetail(String userId) async {
    try {
      final response = await _supabase
          .from('children')
          .select('*')
          .eq('parent_id', userId)
          .limit(1)
          .maybeSingle();

      if (response != null) {
        final data = response;
        final tglLahir = DateTime.parse(data['tanggal_lahir'] as String);

        return AnakModel(
          id: data['id'],
          namaAnak: data['nama_lengkap'],
          tanggalLahir: tglLahir,
          jenisKelamin: data['jenis_kelamin'],
          posyanduTerdaftar: data['posyandu_terdaftar'],
          beratLahirKg: (data['berat_lahir_kg'] as num).toDouble(),
          tinggiLahirCm: (data['tinggi_lahir_cm'] as num).toDouble(),
          beratBadan: (data['berat_badan'] as num?)?.toDouble() ?? 0,
          tinggiBadan: (data['tinggi_badan'] as num?)?.toDouble() ?? 0,
        );
      }
      return null;
    } catch (e) {
      print('Error fetching child detail: $e');
      return null;
    }
  }
}
