import 'package:flutter/material.dart';
import 'package:myapp/features/konsultasi/controllers/konsultasi_controller.dart';
import 'package:myapp/features/konsultasi/pages/chat_page.dart';

class ChatInboxPage extends StatefulWidget {
  const ChatInboxPage({super.key});

  @override
  State<ChatInboxPage> createState() => _ChatInboxPageState();
}

class _ChatInboxPageState extends State<ChatInboxPage> {
  final KonsultasiController _controller = KonsultasiController();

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
        title: const Text('Pesan dan Diskusi',
            style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _controller.getChatThreads(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Gagal memuat obrolan: ${snapshot.error}'));
          }

          final threads = snapshot.data ?? [];

          if (threads.isEmpty) {
            return const Center(child: Text('Belum ada pesan masuk.'));
          }

          return ListView.builder(
            itemCount: threads.length,
            itemBuilder: (context, index) {
              final thread = threads[index];
              return _buildThreadTile(
                thread['sender_id'] as String,
                thread['name'] as String,
                thread['last_message'] as String,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildThreadTile(String partnerId, String name, String lastMessage) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2.0),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: Colors.white,
        child: ListTile(
          tileColor: Colors.white,
          leading: const CircleAvatar(
            radius: 25,
            backgroundColor: Color(0xFFC7E6FF),
            child: Icon(Icons.person, color: Color(0xFF027AB4)),
          ),
          title:
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle:
              Text(lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ChatPage(partnerId: partnerId, partnerName: name),
              ),
            );
          },
        ),
      ),
    );
  }
}
