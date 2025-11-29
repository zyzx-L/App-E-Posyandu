import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // package:intl diperlukan untuk format tanggal
import 'package:myapp/features/settings/controllers/notification_controller.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final NotificationController _controller = NotificationController();

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Notifikasi', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: FutureBuilder<List<NotificationModel>>(
        future: _controller.getNotifications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Gagal memuat notifikasi: ${snapshot.error}'));
          }

          final notifications = snapshot.data ?? [];

          if (notifications.isEmpty) {
            return const Center(child: Text('Tidak ada notifikasi baru.'));
          }

          // ListView.builder membuat halaman bisa digulir
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final item = notifications[index];
              return _buildNotificationCard(item);
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel item) {
    final String formattedDate =
        DateFormat('dd MMM, HH:mm').format(item.timestamp);
    final isNew = !item.isRead;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Card(
        elevation: isNew ? 4 : 1,
        color: isNew ? Colors.white : Colors.white70,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: isNew
              ? const BorderSide(color: _primaryColor, width: 1.5)
              : BorderSide.none,
        ),
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              item.title.toLowerCase().contains('imunisasi')
                  ? Icons.vaccines
                  : Icons.notifications_active,
              color: _primaryColor,
            ),
          ),
          title: Text(
            item.title,
            style: TextStyle(
              fontWeight: isNew ? FontWeight.bold : FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                item.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                formattedDate,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
          isThreeLine: true,
          onTap: () {
            // Tandai sudah dibaca dan navigasi ke detail notifikasi
            _controller.markAsRead(item.id);
            // Re-render UI untuk menghilangkan highlight
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Notifikasi dibuka: ${item.title}')),
            );
          },
        ),
      ),
    );
  }
}
