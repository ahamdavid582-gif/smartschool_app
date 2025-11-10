import 'package:flutter/material.dart';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';

import '../models/student_model.dart';
import '../models/class_model.dart';
import '../services/local_data_service.dart';
import '../services/firestore_data_service.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  final LocalDataService _service = LocalDataService();
  final FirestoreDataService _fire = FirestoreDataService();

  Stream<List<Student>>? _studentsStream;
  Stream<List<SchoolClass>>? _classesStream;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onData);
    _studentsStream = _fire.studentsStream();
    _classesStream = _fire.classesStream();
  }

  @override
  void dispose() {
    _service.removeListener(_onData);
    super.dispose();
  }

  void _onData() => setState(() {});

  Future<void> _showAddStudentDialog() async {
    final _formKey = GlobalKey<FormState>();
    String id = '';
    String first = '';
    String last = '';
    String classId = '';
    String parentsContact = '';
    String parentsAddress = '';
    Uint8List? pickedImageBytes;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Student'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Student ID'),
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
                // Class selection populated from Firestore
                StreamBuilder<List<SchoolClass>>(
                  stream: _classesStream,
                  builder: (context, snap) {
                    final classes = snap.data ?? _service.classes;
                    if (classes.isEmpty) return const SizedBox();
                    if (classId.isEmpty) classId = classes.first.id;
                    return DropdownButtonFormField<String>(
                      value: classId.isNotEmpty ? classId : null,
                      items: classes.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (v) => classId = v ?? '',
                      decoration: const InputDecoration(labelText: 'Class'),
                    );
                  },
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                    if (file != null) {
                      pickedImageBytes = await file.readAsBytes();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Image picked')));
                    }
                  },
                  icon: const Icon(Icons.photo),
                  label: const Text('Pick photo (optional)'),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Parents contact'),
                  onSaved: (v) => parentsContact = v?.trim() ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Parents address'),
                  onSaved: (v) => parentsAddress = v?.trim() ?? '',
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
                final studentId = id.isNotEmpty ? id : DateTime.now().millisecondsSinceEpoch.toString();
                String? photoUrl;
                if (pickedImageBytes != null) {
                  photoUrl = await _fire.uploadStudentPhoto(studentId, pickedImageBytes!);
                }
                final student = Student(
                  id: studentId,
                  firstName: first,
                  lastName: last,
                  classId: classId,
                  parentsContact: parentsContact,
                  parentsAddress: parentsAddress,
                  photoUrl: photoUrl,
                );
                await _fire.addStudent(student);
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result == true) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Student added')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students')),
      body: StreamBuilder<List<Student>>(
        stream: _studentsStream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final students = snap.data ?? [];
          if (students.isEmpty) return const Center(child: Text('No students yet'));
          return ListView.separated(
            itemCount: students.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (ctx, i) {
              final s = students[i];
              return ListTile(
                leading: s.photoUrl != null && s.photoUrl!.isNotEmpty
                    ? CircleAvatar(backgroundImage: CachedNetworkImageProvider(s.photoUrl!))
                    : const CircleAvatar(child: Icon(Icons.person)),
                title: Text('${s.firstName} ${s.lastName}'),
                subtitle: Text('ID: ${s.id} • Class: ${s.classId}'),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddStudentDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Student'),
      ),
    );
  }
}
