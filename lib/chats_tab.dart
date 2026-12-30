import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http ;
import 'chat.dart';
import 'chat_screen.dart';
import 'colors.dart';
import 'login_page.dart';
import 'dart:async';

final List<Color> avatarColors = [
  Colors.teal,
  Colors.indigo,
  Colors.deepOrange,
  Colors.purple,
  Colors.blueGrey,
  Colors.pink,
];

class ChatsTab extends StatefulWidget {
  const ChatsTab({super.key});
  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  List<Chat> chats = [];
  bool loading = true;
  String error = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    loadChats();
    _timer = Timer.periodic(const Duration(seconds: 3),(_)=> loadChats());
  }
  void dispose(){
    _timer?.cancel();
    super.dispose();
  }

  int? getUserId() {
    final u = currentUser;
    if (u == null) return null;
    final raw = (u['user'] is Map ? u['user']['id'] : null) ?? u['user_id'] ?? u['id'];
    return int.tryParse('$raw');
  }

  String formatTime(String? t) {
    if (t == null || t.length < 16) return '';
    return t.substring(11, 16);
  }

  Future<void> loadChats() async {
    final userId = getUserId();
    if (userId == null) {
      setState(() {
        loading = false;
        error = 'Could not find your user id. Login response: $currentUser';
      });
      return;
    }
    try {
      final res = await http.get(Uri.parse('$baseUrl/get_chats.php?user_id=$userId'));
      if (!mounted) return;
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        final list = (data['chats'] as List)
            .map((c) => Chat(
                  name: c['name']?.toString() ?? '',
                  lastMessage: c['last_message']?.toString() ?? 'No messages yet',
                  time: formatTime(c['last_message_time']?.toString()),
                  avatarUrl: c['profile_photo']?.toString() ?? '',
                  chatId: int.tryParse('${c['chat_id']}') ?? 0,
                  otherUserId: int.tryParse('${c['other_user_id']}') ?? 0,
                  lastSenderId: int.tryParse('${c['last_sender_id']}') ?? 0,
                  lastStatus: c['last_message_status']?.toString() ?? 'sent',
                  
                  unreadCount: int.tryParse('${c['unread_count']}')?? 0,
                ))
            .toList();
        setState(() {
          chats = list;
          loading = false;
          error = '';
        });
      } else {
        setState(() {
          loading = false;
          error = data['message']?.toString() ?? 'Failed to load chats';
        });
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error.isNotEmpty) {
      body = Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(error)));
    } else if (chats.isEmpty) {
      body = const Center(child: Text('No chats yet'));
    } else {
      body = ListView.builder(
        itemCount: chats.length,
        itemBuilder: (context, index) {
          final chat = chats[index];
          final hasUnread = chat.unreadCount > 0;
          final color = avatarColors[index % avatarColors.length];

          return ListTile(
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: color,
              child: Text(
                chat.name.isNotEmpty ? chat.name[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            title: Text(
              chat.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            
            subtitle: Row(
  children: [
    if (chat.lastSenderId == getUserId()) ...[
      Icon(
        chat.lastStatus == 'sent' ? Icons.done : Icons.done_all,
        size: 16,
        color: chat.lastStatus == 'read'
            ? const Color(0xFF34B7F1)
            : AppColors.grey,
      ),
      const SizedBox(width: 4),
    ],
    Expanded(
      child: Text(
        chat.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.grey),
      ),
    ),
  ],
),
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  chat.time,
                  style: TextStyle(
                    fontSize: 12,
                    color: hasUnread ? AppColors.lightGreen : AppColors.grey,
                  ),
                ),
                if (hasUnread) ...[
                  const SizedBox(height: 4),
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: AppColors.lightGreen,
                    child: Text(
                      '${chat.unreadCount}',
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ),
                ],
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(chat: chat, color: color),
                ),
              );
            },
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: body,
      floatingActionButton: FloatingActionButton(
        heroTag: 'chats_fab',
        onPressed: () {},
        child: const Icon(Icons.message),
      ),
    );
  }
}