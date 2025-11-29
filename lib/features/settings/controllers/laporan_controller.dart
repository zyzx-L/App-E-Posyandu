// file: lib/features/settings/controllers/laporan_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/core/supabase_client.dart';

class LaporanController {
  final SupabaseClient _supabase = supabase;
  final String _currentUserId = supabase.auth.currentUser!.id;

  Future<void> submitReport({
    required String subject,
    required String posyandu,
    required String email,
    required String description,
  }) async {
    String? fileUrl;
    await _supabase.from('reports').insert({
      'user_id': _currentUserId,
      'subject': subject,
      'posyandu_desa': posyandu,
      'contact_email': email,
      'description': description,
      'attachment_url': fileUrl,
      'status': 'New',
    });
  }

  Future<List<String>> getPosyanduList() async {
    return [
      'Posyandu Pelita',
      'Posyandu Mawar',
      'Posyandu Bintang',
      'Desa Sukamaju',
      'Desa Sukamulya',
    ];
  }
}
