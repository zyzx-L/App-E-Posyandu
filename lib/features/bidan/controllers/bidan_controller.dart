import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/bidan/models/bidan_model_page.dart';

class ProfileBidanController {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<BidanModel> getProfileBidan() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException('Pengguna tidak terautentikasi.');
    }

    try {
      final response = await _supabase
          .from('profiles')
          .select('*')
          .eq('user_id', user.id)
          .single();

      return BidanModel.fromJson(response, user.email ?? '');
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        return BidanModel(
          userId: user.id,
          email: user.email ?? '',
          namaLengkap: user.userMetadata?['username'] ?? 'Bidan Baru',
        );
      }
      throw Exception('Gagal mengambil data profil: ${e.message}');
    } catch (e) {
      throw Exception('Terjadi kesalahan tidak terduga: ${e.toString()}');
    }
  }

  Future<void> updateProfileBidan(BidanModel bidan) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final dataToUpdate = bidan.toJson();

      final existingProfile = await _supabase
          .from('profiles')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (existingProfile != null) {
        await _supabase
            .from('profiles')
            .update(dataToUpdate)
            .eq('user_id', user.id);
      } else {
        dataToUpdate['user_id'] = user.id;
        await _supabase.from('profiles').insert(dataToUpdate);
      }
    } on PostgrestException catch (e) {
      throw Exception('Gagal memperbarui data profil: ${e.message}');
    } catch (e) {
      throw Exception('Terjadi kesalahan tidak terduga: ${e.toString()}');
    }
  }
}
