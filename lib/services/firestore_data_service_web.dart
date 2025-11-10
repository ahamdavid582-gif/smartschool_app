import 'dart:async';
import 'dart:typed_data';

import '../models/class_model.dart';
import '../models/student_model.dart';
import '../models/teacher_model.dart';

/// Web/desktop stub that maintains in-memory collections mirroring the
/// Firestore API surface so the app UI can run when Firebase plugins fail.
class FirestoreDataService {
  FirestoreDataService._privateConstructor() {
    _classes = <SchoolClass>[];
    _students = <Student>[];
    _teachers = <Teacher>[];
    _subjects = <String>[];
    _users = <Map<String, dynamic>>[];
  }
  static final FirestoreDataService _instance = FirestoreDataService._privateConstructor();
  factory FirestoreDataService() => _instance;

  late List<SchoolClass> _classes;
  late List<Student> _students;
  late List<Teacher> _teachers;
  late List<String> _subjects;
  late List<Map<String, dynamic>> _users;

  final StreamController<List<SchoolClass>> _classesCtrl = StreamController.broadcast();
  final StreamController<List<Student>> _studentsCtrl = StreamController.broadcast();
  final StreamController<List<Teacher>> _teachersCtrl = StreamController.broadcast();

  Stream<List<SchoolClass>> classesStream() async* {
    yield List.unmodifiable(_classes);
    yield* _classesCtrl.stream;
  }

  Stream<List<String>> subjectsStream() async* {
    yield List.unmodifiable(_subjects);
    yield* _classesCtrl.stream.map((_) => List.unmodifiable(_subjects));
  }

  Future<void> addClass(SchoolClass c) async {
    _classes.add(c);
    _classesCtrl.add(List.unmodifiable(_classes));
  }

  Future<void> deleteClass(String id) async {
    _classes.removeWhere((c) => c.id == id);
    _classesCtrl.add(List.unmodifiable(_classes));
  }

  Stream<List<Student>> studentsStream() async* {
    yield List.unmodifiable(_students);
    yield* _studentsCtrl.stream;
  }

  Future<void> addStudent(Student s) async {
    _students.add(s);
    _studentsCtrl.add(List.unmodifiable(_students));
  }

  Future<void> updateStudent(String id, Map<String, dynamic> updates) async {
    final idx = _students.indexWhere((s) => s.id == id);
    if (idx != -1) {
      final s = _students[idx];
      final updated = Student(
        id: s.id,
        firstName: updates['firstName'] ?? s.firstName,
        lastName: updates['lastName'] ?? s.lastName,
        classId: updates['classId'] ?? s.classId,
        parentsContact: updates['parentsContact'] ?? s.parentsContact,
        parentsAddress: updates['parentsAddress'] ?? s.parentsAddress,
        photoUrl: updates['photoUrl'] ?? s.photoUrl,
      );
      _students[idx] = updated;
      _studentsCtrl.add(List.unmodifiable(_students));
    }
  }

  Future<void> deleteStudent(String id) async {
    _students.removeWhere((s) => s.id == id);
    _studentsCtrl.add(List.unmodifiable(_students));
  }

  Stream<List<Teacher>> teachersStream() async* {
    yield List.unmodifiable(_teachers);
    yield* _teachersCtrl.stream;
  }

  Future<void> addTeacher(Teacher t) async {
    _teachers.add(t);
    _teachersCtrl.add(List.unmodifiable(_teachers));
  }

  Future<void> deleteTeacher(String id) async {
    _teachers.removeWhere((t) => t.id == id);
    _teachersCtrl.add(List.unmodifiable(_teachers));
  }

  Future<void> addSubject(String name) async {
    _subjects.add(name);
    // reuse classes controller to trigger UI (simple approach)
    _classesCtrl.add(List.unmodifiable(_classes));
  }

  Future<void> deleteSubject(String name) async {
    _subjects.remove(name);
    _classesCtrl.add(List.unmodifiable(_classes));
  }

  Stream<List<Map<String, dynamic>>> usersStream() async* {
    yield List.unmodifiable(_users);
    // users not frequently updated in stub; expose controller via studentsCtrl
    yield* _studentsCtrl.stream.map((_) => List.unmodifiable(_users));
  }

  Future<void> addUser(Map<String, dynamic> u) async {
    _users.add(u);
    _studentsCtrl.add(List.unmodifiable(_students));
  }

  Future<String> uploadStudentPhoto(String studentId, Uint8List bytes, {String contentType = 'image/jpeg'}) async {
    // No storage on web stub; return empty string so UI continues.
    return '';
  }
}
