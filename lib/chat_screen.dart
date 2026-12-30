import 'package:flutter/material.dart';
import 'chat.dart';
import 'colors.dart';
import 'data.dart';
import 'message.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_page.dart';

class ChatScreen extends StatefulWidget {
  final Chat chat;
  final Color color;

  const ChatScreen({super.key, required this.chat, required this.color});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  late List<Message> _messages;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _messages = [];
    _loadMessages();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

 
 int? _myId() {
  final u = currentUser;
  if (u == null) return null;
  final raw = (u['user'] is Map ? u['user']['id'] : null) ?? u['user_id'] ?? u['id'];
  return int.tryParse('$raw');
}

String _formatTime(String? t) {
  if (t == null || t.length < 16) return '';
  return t.substring(11, 16);
}
Future<void> _markRead(int myId) async {
  try {
    await http.post(
      Uri.parse('$baseUrl/mark_read.php'),
      body: {
        'chat_id': '${widget.chat.chatId}',
        'user_id': '$myId',
      },
    );
  } catch (_) {}
}


  Future<void> _loadMessages() async {
  final myId = _myId();
  if (myId == null) return;
  _markRead(myId);
  try {
    final res = await http.get(Uri.parse(
        '$baseUrl/get_messages.php?chat_id=${widget.chat.chatId}&user_id=$myId'));
    final data = jsonDecode(res.body);
    if (data['success'] == true) {
      final list = (data['messages'] as List)
          .map((m) => Message(
                text: m['body']?.toString() ?? '',
                time: _formatTime(m['created_at']?.toString()),
                isSentByMe: int.tryParse('${m['sender_id']}') == myId,
                status: m['status']?.toString() ?? 'sent',
              ))
          .toList();
      if (!mounted) return;
      setState(() {
        _messages = list;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    }
  } catch (_) {}
}

Future<void> _send() async {
  final text = _controller.text.trim();
  if (text.isEmpty) return;
  final myId = _myId();
  if (myId == null) return;
  _controller.clear();
  try {
    final res = await http.post(
      Uri.parse('$baseUrl/send_message.php'),
      body: {
        'chat_id': '${widget.chat.chatId}',
        'sender_id': '$myId',
        'message_type': 'text',
        'body': text,
      },
    );
    final data = jsonDecode(res.body);
    if (data['success'] == true) {
      await _loadMessages();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message']?.toString() ?? 'Send failed')),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}

  Widget _bubble(Message m) {
    final maxWidth = MediaQuery.of(context).size.width * 0.75;
    return Align(
      alignment: m.isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
          decoration: BoxDecoration(
            color: m.isSentByMe ? AppColors.sentBubble : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(10),
              topRight: const Radius.circular(10),
              bottomLeft: Radius.circular(m.isSentByMe ? 10 : 0),
              bottomRight: Radius.circular(m.isSentByMe ? 0 : 10),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(m.text, style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    m.time,
                    style: const TextStyle(fontSize: 11, color: AppColors.grey),
                  ),
                  if (m.isSentByMe) ...[
                    const SizedBox(width: 4),
                   Icon(
                    m.status == 'sent' ? Icons.done : Icons.done_all,
                    size :16,
                   color: m.status == 'read' ? const Color(0xFF34B7F1) : AppColors.grey,
                   
                   ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_emotions_outlined, color: AppColors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const Icon(Icons.attach_file, color: AppColors.grey),
                    if (!_hasText) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.camera_alt, color: AppColors.grey),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF128C7E),
              child: IconButton(
                icon: Icon(_hasText ? Icons.send : Icons.mic, color: Colors.white),
                onPressed: _hasText ? _send : () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBackground,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.color,
              child: Text(
                widget.chat.name[0],
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.chat.name, style: const TextStyle(fontSize: 17)),
                const Text('online', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.videocam), onPressed: () {}),
          IconButton(icon: const Icon(Icons.call), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, i) => _bubble(_messages[i]),
            ),
          ),
          _inputBar(),
        ],
      ),
    );
  }
}