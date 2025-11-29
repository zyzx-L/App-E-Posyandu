// file: lib/features/anak/controllers/anak_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/anak/models/anak_model.dart';
import 'package:flutter/foundation.dart';

class AnakController {
  final SupabaseClient _supabase = Supabase.instance.client;
  String? get currentUserId => _supabase.auth.currentUser?.id;

  Future<void> simpanDataAnak(AnakModel anak) async {
    final userId = currentUserId;

    if (userId == null) {
      throw const FormatException(
          'Pengguna tidak terautentikasi. Gagal menyimpan data anak.');
    }

    try {
      Map<String, dynamic> dataToInsert = anak.toJson();
      dataToInsert['parent_id'] = userId;

      await _supabase.from('children').insert(dataToInsert);
    } on PostgrestException catch (e) {
      debugPrint('PostgrestError simpanDataAnak: ${e.message}');
      throw Exception('Gagal menyimpan data anak: ${e.message}');
    } catch (e) {
      debugPrint('Error tidak terduga simpanDataAnak: ${e.toString()}');
      throw Exception('Terjadi kesalahan tidak terduga: ${e.toString()}');
    }
  }
}
