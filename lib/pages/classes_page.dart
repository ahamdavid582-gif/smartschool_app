import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../services/local_data_service.dart';
import '../services/firestore_data_service.dart';

class ClassesPage extends StatefulWidget {
  const ClassesPage({super.key});

  @override
  State<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends State<ClassesPage> {
  final LocalDataService _service = LocalDataService();
  final FirestoreDataService _fire = FirestoreDataService();

  Stream<List<SchoolClass>>? _classesStream;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onData);
    _classesStream = _fire.classesStream();
  }

  @override
  void dispose() {
    _service.removeListener(_onData);
    super.dispose();
  }

  void _onData() => setState(() {});

  Future<void> _showAddClassDialog() async {
    final _formKey = GlobalKey<FormState>();
    String type = 'Basic';
    String name = '';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Class'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: type,
                items: const [
                  DropdownMenuItem(value: 'Basic', child: Text('Basic')),
                  DropdownMenuItem(value: 'Senior secondary', child: Text('Senior secondary')),
                ],
                onChanged: (v) => type = v ?? 'Basic',
                decoration: const InputDecoration(labelText: 'Class Type'),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Class Name (eg SS1A)'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter class name' : null,
                onSaved: (v) => name = v!.trim(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState?.validate() ?? false) {
                _formKey.currentState?.save();
                final id = DateTime.now().millisecondsSinceEpoch.toString();
                final sc = SchoolClass(id: id, type: type, name: name);
                await _fire.addClass(sc);
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Class added')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classes')),
      body: StreamBuilder<List<SchoolClass>>(
        stream: _classesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final classes = snapshot.data ?? [];
          if (classes.isEmpty) return const Center(child: Text('No classes yet'));
          return ListView.separated(
            itemCount: classes.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (ctx, i) {
              final c = classes[i];
              return ListTile(
                leading: const Icon(Icons.class_),
                title: Text(c.name),
                subtitle: Text(c.type),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddClassDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Class'),
      ),
    );
  }
}
