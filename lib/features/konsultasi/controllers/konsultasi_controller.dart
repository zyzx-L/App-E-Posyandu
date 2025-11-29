// file: lib/features/konsultasi/controllers/konsultasi_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class KonsultasiController {
  final SupabaseClient supabase = Supabase.instance.client;

  String get currentUserId {
    return supabase.auth.currentUser?.id ?? '';
  }

  Stream<List<Map<String, dynamic>>> getChatThreads() {
    final uid = currentUserId;

    if (uid.isEmpty) {
      return Stream.value([]);
    }

    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('receiver_id', uid)
        .order('created_at', ascending: false)
        .map((messages) {
          final casted = messages.cast<Map<String, dynamic>>();

          final uniqueSenders = <String, Map<String, dynamic>>{};

          for (var msg in casted) {
            final senderId = msg['sender_id'] as String;

            if (!uniqueSenders.containsKey(senderId)) {
              uniqueSenders[senderId] = {
                'sender_id': senderId,
                'name': 'Orang Tua ${senderId.substring(0, 4)}',
                'last_message': msg['content'] ?? '',
              };
            }
          }

          return uniqueSenders.values.toList();
        });
  }

  Stream<List<Map<String, dynamic>>> getMessages(String partnerId) {
    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((data) {
          final casted = data.cast<Map<String, dynamic>>();

          return casted.where((msg) {
            final sender = msg['sender_id'] == currentUserId ||
                msg['sender_id'] == partnerId;

            final receiver = msg['receiver_id'] == currentUserId ||
                msg['receiver_id'] == partnerId;

            return sender && receiver;
          }).toList();
        });
  }

  Future<void> sendMessage(String partnerId, String content) async {
    await supabase.from('messages').insert({
      'sender_id': currentUserId,
      'receiver_id': partnerId,
      'content': content,
      'is_read': false,
    });
  }

  Future<void> deleteMessage(int messageId) async {
    await supabase.from('messages').delete().eq('id', messageId);
  }
}
