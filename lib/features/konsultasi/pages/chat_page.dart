import 'package:flutter/material.dart';
import 'package:myapp/features/konsultasi/controllers/chat_controller.dart';
import 'package:myapp/features/konsultasi/models/message_model.dart'; // PERBAIKI: massage → message
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:myapp/core/supabase_client.dart';

class ChatPage extends StatefulWidget {
  final String partnerId;
  final String partnerName;

  const ChatPage({
    super.key,
    required this.partnerId,
    required this.partnerName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ChatController _controller = ChatController();
  final ScrollController _scrollController = ScrollController();
  late RealtimeChannel _channel;

  @override
  void initState() {
    super.initState();
    _setupRealtimeListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom(animated: false);
    });
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0.0,
      duration: Duration(milliseconds: animated ? 300 : 0),
      curve: Curves.easeOut,
    );
  }

  Future<List<MessageModel>> _fetchMessages() async {
    return await _controller.getMessageHistory(widget.partnerId);
  }

  void _setupRealtimeListener() {
    final controller = _controller;
    final widget = this.widget;

    final currentUserId = controller.currentUserId;

    _channel = supabase
        .channel('public:messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final newMsg = MessageModel.fromJson(payload.newRecord);
            final bool isFromMe = newMsg.senderId == currentUserId &&
                newMsg.receiverId == widget.partnerId;
            final bool isToMe = newMsg.senderId == widget.partnerId &&
                newMsg.receiverId == currentUserId;

            if (isFromMe || isToMe) {
              if (mounted) {
                setState(() {});
                _scrollToBottom(animated: true);
              }
            }
          },
        )
        .subscribe();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    try {
      await _controller.sendMessage(widget.partnerId, text);
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal kirim: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    supabase.removeChannel(_channel);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF027AB4),
        title: Row(
          children: [
            const Icon(Icons.person, color: Colors.white),
            const SizedBox(width: 10),
            Text(widget.partnerName,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.call, color: Colors.white),
              onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<MessageModel>>(
              key: ValueKey(DateTime.now()
                  .millisecondsSinceEpoch), // Biar rebuild tiap ada pesan baru
              future: _fetchMessages(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return const Center(child: Text('Mulai percakapan...'));
                }

                return ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  padding: const EdgeInsets.all(10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[messages.length - 1 - index];
                    final isMe = msg.senderId == _controller.currentUserId;

                    return _buildBubble(msg, isMe);
                  },
                );
              },
            ),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildBubble(MessageModel msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue.shade600 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(18).copyWith(
            bottomLeft:
                isMe ? const Radius.circular(18) : const Radius.circular(5),
            bottomRight:
                isMe ? const Radius.circular(5) : const Radius.circular(18),
          ),
        ),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                msg.content,
                style: TextStyle(color: isMe ? Colors.white : Colors.black87),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('HH:mm').format(msg.createdAt),
                style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white70 : Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.attach_file), onPressed: () {}),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Ketik pesan...',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send, color: Color(0xFF027AB4)),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
