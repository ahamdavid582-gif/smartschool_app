import 'package:flutter/material.dart';

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Updates')),
      body: const Center(
        child: Text('Recent updates and changelog will appear here.', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
