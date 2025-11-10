import 'package:flutter/material.dart';
import '../services/firestore_data_service.dart';

class SubjectsPage extends StatefulWidget {
  const SubjectsPage({super.key});

  @override
  State<SubjectsPage> createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  final FirestoreDataService _service = FirestoreDataService();

  Future<void> _showAddSubjectDialog() async {
    final _formKey = GlobalKey<FormState>();
    String value = '';

    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Subject'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            decoration: const InputDecoration(labelText: 'Subject name'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter subject name' : null,
            onSaved: (v) => value = v!.trim(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState?.validate() ?? false) {
                _formKey.currentState?.save();
                await _service.addSubject(value);
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (res == true) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Subject added')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subjects')),
      body: StreamBuilder<List<String>>(
        stream: _service.subjectsStream(),
        builder: (context, snap) {
          final subjects = snap.data ?? [];
          if (subjects.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No subjects yet', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _showAddSubjectDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Add first subject'),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: subjects.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (ctx, i) {
              final s = subjects[i];
              return Dismissible(
                key: ValueKey(s),
                direction: DismissDirection.endToStart,
                onDismissed: (_) async => await _service.deleteSubject(s),
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: ListTile(
                  title: Text(s),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async => await _service.deleteSubject(s),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSubjectDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
      ),
    );
  }
}
