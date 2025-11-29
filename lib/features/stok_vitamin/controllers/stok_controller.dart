import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/stok_vitamin/models/stok_model.dart';

class StokController {
  final SupabaseClient _client = Supabase.instance.client;
  final String _table = 'stock';
  final String _posyanduId = 'e2b3c4d5-e6f7-8a9b-c0d1-e2f3a4b5c6d7';

  Future<List<StokModel>> getAllStock({
    String? categoryFilter,
    String? searchTerm,
    bool lowStockOnly = false,
  }) async {
    try {
      var request =
          _client.from(_table).select().eq('posyandu_id', _posyanduId);

      if (categoryFilter != null && categoryFilter != 'Semua') {
        request = request.eq('category', categoryFilter) as dynamic;
      }

      if (searchTerm != null && searchTerm.trim().isNotEmpty) {
        request = request.ilike('name', '%${searchTerm.trim()}%') as dynamic;
      }

      if (lowStockOnly) {
        request = request.lte('quantity', 10) as dynamic;
      }

      // Order harus di akhir sebelum execute
      request = request.order('name', ascending: true) as dynamic;

      // Execute
      final response = await request;

      // Konversi hasil
      final List data = response as List;
      return data
          .map((json) => StokModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, s) {
      print('ERROR getAllStock: $e');
      print(s);
      rethrow;
    }
  }
}
