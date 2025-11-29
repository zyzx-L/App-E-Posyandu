// file: lib/features/settings/controllers/notification_controller.dart

import 'package:supabase_flutter/supabase_flutter.dart';

// Model Sederhana untuk Notifikasi
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.isRead,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      timestamp: DateTime.parse(json['created_at']),
      isRead: json['is_read'] ?? false,
    );
  }
}

class NotificationController {
  final SupabaseClient _supabase = Supabase.instance.client;
  String get _currentUserId => _supabase.auth.currentUser!.id;

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await _supabase
          .from('notifications')
          .select('*')
          .eq('user_id', _currentUserId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => NotificationModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching notifications: $e');
      throw Exception('Gagal memuat notifikasi: ${e.toString()}');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    await _supabase
        .from('notifications')
        .update({'is_read': true}).eq('id', notificationId);
  }
}
