import 'package:flutter/material.dart';
import '../models/teacher_model.dart';
import '../services/local_data_service.dart';
import '../services/firestore_data_service.dart';

class TeachersPage extends StatefulWidget {
  const TeachersPage({super.key});

  @override
  State<TeachersPage> createState() => _TeachersPageState();
}

class _TeachersPageState extends State<TeachersPage> {
  final LocalDataService _service = LocalDataService();
  final FirestoreDataService _fire = FirestoreDataService();

  Stream<List<Teacher>>? _teachersStream;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onData);
    _teachersStream = _fire.teachersStream();
  }

  @override
  void dispose() {
    _service.removeListener(_onData);
    super.dispose();
  }

  void _onData() => setState(() {});

  Future<void> _showAddTeacherDialog() async {
    final _formKey = GlobalKey<FormState>();
    String id = '';
    String first = '';
    String last = '';
  String subjects = '';
  String selectedSubject = '';
    String contact = '';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Teacher'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Teacher ID'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter ID' : null,
                  onSaved: (v) => id = v!.trim(),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'First name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter first name' : null,
                  onSaved: (v) => first = v!.trim(),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Last name'),
                  onSaved: (v) => last = v?.trim() ?? '',
                ),
                // If there are predefined subjects, show a dropdown to pick one.
                Builder(builder: (ctx) {
                  final available = _service.subjects;
                  if (available.isEmpty) {
                    return TextFormField(
                      decoration: const InputDecoration(labelText: 'Subjects (comma separated)'),
                      onSaved: (v) => subjects = v?.trim() ?? '',
                    );
                  }

                  return DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: available
                        .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                        .toList(),
                    value: selectedSubject.isNotEmpty ? selectedSubject : null,
                    onChanged: (v) {
                      selectedSubject = v ?? '';
                    },
                    validator: (v) => (v == null || v.isEmpty) ? 'Select a subject' : null,
                    onSaved: (v) => selectedSubject = v ?? '',
                  );
                }),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Contact'),
                  onSaved: (v) => contact = v?.trim() ?? '',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState?.validate() ?? false) {
                _formKey.currentState?.save();
                final teacher = Teacher(
                  id: id.isNotEmpty ? id : DateTime.now().millisecondsSinceEpoch.toString(),
                  firstName: first,
                  lastName: last,
                  subjects: (selectedSubject.isNotEmpty)
                      ? [selectedSubject]
                      : subjects.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
                  contact: contact,
                );
                await _fire.addTeacher(teacher);
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result == true) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Teacher added')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teachers')),
      body: StreamBuilder<List<Teacher>>(
        stream: _teachersStream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final teachers = snap.data ?? [];
          if (teachers.isEmpty) return const Center(child: Text('No teachers yet'));
          return ListView.separated(
            itemCount: teachers.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (ctx, i) {
              final t = teachers[i];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text('${t.firstName} ${t.lastName}'),
                subtitle: Text('ID: ${t.id} • Subjects: ${t.subjects.join(', ')}'),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTeacherDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Teacher'),
      ),
    );
  }
}
