import 'package:flutter/material.dart';
import 'colors.dart';
import 'data.dart';

const List<Color> _colors = [
  Colors.teal,
  Colors.indigo,
  Colors.deepOrange,
  Colors.purple,
  Colors.blueGrey,
  Colors.pink,
];

final List<String> _people = chats
    .map((c) => c.name)
    .where((n) => !['Family Group', 'Office Team', 'College Friends'].contains(n))
    .toList();

// type: 0 = incoming, 1 = outgoing, 2 = missed
class _Call {
  final String name;
  final String time;
  final int type;
  final bool video;
  const _Call(this.name, this.time, this.type, this.video);
}

final List<_Call> _calls = [
  _Call(_people[0], 'Today, 10:12 AM', 0, false),
  _Call(_people[1], 'Today, 8:05 AM', 2, true),
  _Call(_people[2], 'Today, 7:30 AM', 1, false),
  _Call(_people[3], 'Yesterday, 9:20 PM', 1, true),
  _Call(_people[4], 'Yesterday, 6:48 PM', 2, false),
  _Call(_people[5], 'Yesterday, 2:15 PM', 0, false),
  _Call(_people[6], 'Monday, 8:40 PM', 0, true),
  _Call(_people[7], 'Monday, 11:05 AM', 2, false),
  _Call(_people[8], 'Sunday, 7:50 PM', 1, false),
  _Call(_people[9], 'Sunday, 1:30 PM', 0, true),
  _Call(_people[10], 'Saturday, 9:10 PM', 2, true),
  _Call(_people[11], 'Saturday, 4:25 PM', 1, false),
];

class CallsTab extends StatelessWidget {
  const CallsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView.builder(
        itemCount: _calls.length,
        itemBuilder: (context, index) {
          final call = _calls[index];
          final missed = call.type == 2;

          return ListTile(
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: _colors[index % _colors.length],
              child: Text(
                call.name[0],
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            title: Text(
              call.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: missed ? Colors.red : Colors.black,
              ),
            ),
            subtitle: Row(
              children: [
                Icon(
                  call.type == 1 ? Icons.call_made : Icons.call_received,
                  size: 16,
                  color: missed ? Colors.red : AppColors.lightGreen,
                ),
                const SizedBox(width: 4),
                Text(
                  call.time,
                  style: const TextStyle(color: AppColors.grey),
                ),
              ],
            ),
            trailing: Icon(
              call.video ? Icons.videocam : Icons.call,
              color: AppColors.tealGreen,
            ),
            onTap: () {},
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add_call),
      ),
    );
  }
}