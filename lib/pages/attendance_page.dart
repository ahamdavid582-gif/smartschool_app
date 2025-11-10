import 'package:flutter/material.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.calendar_today),
            title: Text('01 Nov 2025'),
            trailing: Text('Present', style: TextStyle(color: Colors.green)),
          ),
          ListTile(
            leading: Icon(Icons.calendar_today),
            title: Text('02 Nov 2025'),
            trailing: Text('Absent', style: TextStyle(color: Colors.red)),
          ),
          ListTile(
            leading: Icon(Icons.calendar_today),
            title: Text('03 Nov 2025'),
            trailing: Text('Present', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }
}
