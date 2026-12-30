import 'package:flutter/material.dart';
import 'colors.dart';

const List<Color> _colors = [
  Colors.teal,
  Colors.indigo,
  Colors.deepOrange,
  Colors.purple,
  Colors.blueGrey,
  Colors.pink,
];

final List<List<String>> _recent = [
  ['Priya', 'Today, 9:10 AM'],
  ['Arjun', 'Today, 8:42 AM'],
  ['Neha', 'Today, 7:30 AM'],
  ['Rahul', 'Yesterday, 9:15 PM'],
  ['Sneha', 'Yesterday, 6:40 PM'],
];

final List<List<String>> _viewed = [
  ['Amit', 'Yesterday, 2:05 PM'],
  ['Vikram', 'Yesterday, 11:20 AM'],
  ['Pooja', 'Monday, 8:00 PM'],
];

class StatusTab extends StatelessWidget {
  const StatusTab({super.key});

  Widget _sectionTitle(String text) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF2F2F2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.tealGreen,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _statusTile(String name, String time, int index, bool viewed) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: viewed ? Colors.grey.shade400 : AppColors.lightGreen,
            width: 2.5,
          ),
        ),
        child: CircleAvatar(
          radius: 24,
          backgroundColor: _colors[index % _colors.length],
          child: Text(
            name[0],
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      ),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        time,
        style: const TextStyle(color: AppColors.grey),
      ),
      onTap: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        children: [
          ListTile(
            leading: Stack(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.blueGrey,
                  child: Icon(Icons.person, color: Colors.white, size: 30),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
            title: const Text(
              'My status',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Tap to add status update',
              style: TextStyle(color: AppColors.grey),
            ),
            onTap: () {},
          ),
          _sectionTitle('Recent updates'),
          for (int i = 0; i < _recent.length; i++)
            _statusTile(_recent[i][0], _recent[i][1], i, false),
          _sectionTitle('Viewed updates'),
          for (int i = 0; i < _viewed.length; i++)
            _statusTile(_viewed[i][0], _viewed[i][1], i + 2, true),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'status_pen',
            backgroundColor: Colors.grey.shade200,
            foregroundColor: Colors.grey.shade700,
            onPressed: () {},
            child: const Icon(Icons.edit),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'status_camera',
            onPressed: () {},
            child: const Icon(Icons.camera_alt),
          ),
        ],
      ),
    );
  }
}