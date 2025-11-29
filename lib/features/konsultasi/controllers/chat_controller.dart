// file: lib/features/konsultasi/controllers/chat_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/konsultasi/models/message_model.dart';

class ChatController {
  final supabase = Supabase.instance.client;
  final String _tableName = 'messages';

  String get currentUserId => supabase.auth.currentUser?.id ?? '';

  // 1. Ambil riwayat chat
  Future<List<MessageModel>> getMessageHistory(String partnerId) async {
    try {
      final response = await supabase
          .from(_tableName)
          .select('*')
          .or(
            'sender_id.eq.$currentUserId,receiver_id.eq.$currentUserId',
          )
          .order('created_at', ascending: false);

      final filtered = (response as List)
          .map((json) => MessageModel.fromJson(json))
          .where((msg) =>
              (msg.senderId == currentUserId && msg.receiverId == partnerId) ||
              (msg.senderId == partnerId && msg.receiverId == currentUserId))
          .toList();

      return filtered;
    } catch (e) {
      print('Error fetching messages: $e');
      return [];
    }
  }

  // 2. Kirim pesan

  Future<void> sendMessage(String partnerId, String content) async {
    if (content.trim().isEmpty) return;

    try {
      await supabase.from(_tableName).insert({
        'sender_id': currentUserId,
        'receiver_id': partnerId,
        'content': content.trim(),
      });
    } catch (e) {
      print('Error sending message: $e');
      throw Exception('Gagal mengirim pesan');
    }
  }
}
