import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/class_model.dart';
import '../models/student_model.dart';
import '../models/teacher_model.dart';
import '../models/user_model.dart';
import '../services/firestore_data_service.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final FirestoreDataService _fire = FirestoreDataService();

  int _currentIndex = 0; // 0: classes, 1: students, 2: teachers, 3: subjects, 4: users

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin — Data Explorer'),
          actions: [
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Export visible table as CSV (copies to clipboard)',
              onPressed: () async {
                String csv;
                if (_currentIndex == 0) {
                  final classes = await _fire.classesStream().first;
                  csv = _classesToCsv(classes);
                } else if (_currentIndex == 1) {
                  final students = await _fire.studentsStream().first;
                  csv = _studentsToCsv(students);
                } else if (_currentIndex == 2) {
                  final teachers = await _fire.teachersStream().first;
                  csv = _teachersToCsv(teachers);
                } else if (_currentIndex == 3) {
                  final subjects = await _fire.subjectsStream().first;
                  csv = _subjectsToCsv(subjects);
                } else {
                  // users tab
                  final rawDynamic = await _fire.usersStream().first as dynamic;
                  final rows = <List<String>>[];
                  if (rawDynamic is List) {
                    for (var item in rawDynamic) {
                      if (item is UserRecord) {
                        rows.add([item.id, item.email ?? '', item.createdAt?.toIso8601String() ?? '']);
                      } else if (item is Map<String, dynamic>) {
                        rows.add([(item['id'] ?? item['uid'] ?? '').toString(), (item['email'] ?? '').toString(), (item['createdAt'] ?? '').toString()]);
                      } else {
                        rows.add([item.toString(), '', '']);
                      }
                    }
                  }
                  csv = _usersToCsv(rows);
                }
                await Clipboard.setData(ClipboardData(text: csv));
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('CSV copied to clipboard'),
                ));
                // show the CSV in a dialog for convenience
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Exported CSV'),
                    content: SizedBox(
                      width: double.maxFinite,
                      child: SingleChildScrollView(
                        child: SelectableText(csv),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          bottom: TabBar(
            onTap: (i) => setState(() => _currentIndex = i),
            tabs: const [
              Tab(text: 'Classes'),
              Tab(text: 'Students'),
              Tab(text: 'Teachers'),
              Tab(text: 'Subjects'),
              Tab(text: 'Users'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildClassesTab(),
            _buildStudentsTab(),
            _buildTeachersTab(),
            _buildSubjectsTab(),
            _buildUsersTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildClassesTab() {
    return StreamBuilder<List<SchoolClass>>(
      stream: _fire.classesStream(),
      builder: (context, snap) {
        final items = snap.data ?? [];
        return _simpleTable(
          columns: const ['ID', 'Type', 'Name'],
          rows: items.map((c) => [c.id, c.type, c.name]).toList(),
        );
      },
    );
  }

  Widget _buildStudentsTab() {
    return StreamBuilder<List<Student>>(
      stream: _fire.studentsStream(),
      builder: (context, snap) {
        final items = snap.data ?? [];
        return _simpleTable(
          columns: const ['ID', 'First', 'Last', 'ClassId', 'ParentsContact', 'ParentsAddress', 'PhotoUrl'],
          rows: items
              .map((s) => [s.id, s.firstName, s.lastName, s.classId, s.parentsContact, s.parentsAddress, s.photoUrl ?? ''])
              .toList(),
        );
      },
    );
  }

  Widget _buildTeachersTab() {
    return StreamBuilder<List<Teacher>>(
      stream: _fire.teachersStream(),
      builder: (context, snap) {
        final items = snap.data ?? [];
        return _simpleTable(
          columns: const ['ID', 'First', 'Last', 'Subjects', 'Contact'],
          rows: items.map((t) => [t.id, t.firstName, t.lastName, t.subjects.join('; '), t.contact]).toList(),
        );
      },
    );
  }

  Widget _buildSubjectsTab() {
    return StreamBuilder<List<String>>(
      stream: _fire.subjectsStream(),
      builder: (context, snap) {
        final items = snap.data ?? [];
        return _simpleTable(
          columns: const ['Name'],
          rows: items.map((s) => [s]).toList(),
        );
      },
    );
  }

  Widget _buildUsersTab() {
    return StreamBuilder<List<dynamic>>(
      // usersStream may expose different runtime item shapes depending on platform (UserRecord or Map)
      stream: _fire.usersStream() as Stream<List<dynamic>>?,
      builder: (context, snap) {
        final items = snap.data ?? [];
        final rows = <List<String>>[];
        for (var item in items) {
          if (item is UserRecord) {
            rows.add([item.id, item.email ?? '', item.createdAt?.toIso8601String() ?? '']);
          } else if (item is Map<String, dynamic>) {
            rows.add([(item['id'] ?? item['uid'] ?? '').toString(), (item['email'] ?? '').toString(), (item['createdAt'] ?? item['created_at'] ?? '').toString()]);
          } else {
            rows.add([item.toString(), '', '']);
          }
        }

        return _simpleTable(
          columns: const ['ID', 'Email', 'CreatedAt'],
          rows: rows,
        );
      },
    );
  }

  Widget _simpleTable({required List<String> columns, required List<List<String>> rows}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 600),
          child: DataTable(
            columns: columns.map((c) => DataColumn(label: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
            rows: rows.map((r) => DataRow(cells: r.map((cell) => DataCell(Text(cell))).toList())).toList(),
          ),
        ),
      ),
    );
  }

  String _classesToCsv(List<SchoolClass> items) {
    final sb = StringBuffer();
    sb.writeln('id,type,name');
    for (final c in items) {
      sb.writeln('${_escape(c.id)},${_escape(c.type)},${_escape(c.name)}');
    }
    return sb.toString();
  }

  String _studentsToCsv(List<Student> items) {
    final sb = StringBuffer();
    sb.writeln('id,firstName,lastName,classId,parentsContact,parentsAddress,photoUrl');
    for (final s in items) {
      sb.writeln('${_escape(s.id)},${_escape(s.firstName)},${_escape(s.lastName)},${_escape(s.classId)},${_escape(s.parentsContact)},${_escape(s.parentsAddress)},${_escape(s.photoUrl ?? '')}');
    }
    return sb.toString();
  }

  String _teachersToCsv(List<Teacher> items) {
    final sb = StringBuffer();
    sb.writeln('id,firstName,lastName,subjects,contact');
    for (final t in items) {
      sb.writeln('${_escape(t.id)},${_escape(t.firstName)},${_escape(t.lastName)},${_escape(t.subjects.join('; '))},${_escape(t.contact)}');
    }
    return sb.toString();
  }

  String _subjectsToCsv(List<String> items) {
    final sb = StringBuffer();
    sb.writeln('name');
    for (final s in items) {
      sb.writeln(_escape(s));
    }
    return sb.toString();
  }

  String _usersToCsv(List<List<String>> rows) {
    final sb = StringBuffer();
    sb.writeln('id,email,createdAt');
    for (final r in rows) {
      final id = r.length > 0 ? _escape(r[0]) : '';
      final email = r.length > 1 ? _escape(r[1]) : '';
      final created = r.length > 2 ? _escape(r[2]) : '';
      sb.writeln('$id,$email,$created');
    }
    return sb.toString();
  }

  String _escape(String input) {
    if (input.contains(',') || input.contains('"') || input.contains('\n')) {
      return '"' + input.replaceAll('"', '""') + '"';
    }
    return input;
  }
}
