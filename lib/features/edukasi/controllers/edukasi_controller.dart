import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/edukasi/models/edukasi_model.dart';

class EdukasiController {
  final supabase = Supabase.instance.client;
  static const String _tableName = 'education_content';

  Future<List<EdukasiModel>> getAllContent() async {
    try {
      final response = await supabase
          .from(_tableName)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EdukasiModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching edukasi: $e');
      throw Exception('Gagal memuat konten edukasi');
    }
  }
}
