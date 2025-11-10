import 'package:flutter/material.dart';

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News & Events'),
      ),
      body: const Center(
        child: Text(
          'Latest news and events will appear here!',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
