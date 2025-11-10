import 'package:flutter/foundation.dart';
import '../models/class_model.dart';
import '../models/student_model.dart';
import '../models/teacher_model.dart';

class LocalDataService extends ChangeNotifier {
  LocalDataService._privateConstructor();
  static final LocalDataService _instance = LocalDataService._privateConstructor();
  factory LocalDataService() => _instance;

  final List<SchoolClass> _classes = [
    SchoolClass(id: 'c1', type: 'Senior secondary', name: 'SS1A'),
    SchoolClass(id: 'c2', type: 'Senior secondary', name: 'SS1B'),
    SchoolClass(id: 'c3', type: 'Basic', name: 'JSS1A'),
  ];

  // Subjects are added via the Subjects page. Start empty so dropdowns reflect user-added subjects.
  final List<String> _subjects = [];

  void addSubject(String subject) {
    final s = subject.trim();
    if (s.isEmpty) return;
    if (!_subjects.contains(s)) {
      _subjects.add(s);
      notifyListeners();
    }
  }

  void removeSubject(String subject) {
    _subjects.remove(subject);
    notifyListeners();
  }

  final List<Student> _students = [];
  final List<Teacher> _teachers = [];

  List<SchoolClass> get classes => List.unmodifiable(_classes);
  List<String> get subjects => List.unmodifiable(_subjects);
  List<Student> get students => List.unmodifiable(_students);
  List<Teacher> get teachers => List.unmodifiable(_teachers);

  void addClass(SchoolClass schoolClass) {
    _classes.add(schoolClass);
    notifyListeners();
  }

  void addStudent(Student student) {
    _students.add(student);
    notifyListeners();
  }

  void addTeacher(Teacher teacher) {
    _teachers.add(teacher);
    notifyListeners();
  }
}
