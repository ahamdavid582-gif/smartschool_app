import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/class_model.dart';
import '../models/student_model.dart';
import '../models/teacher_model.dart';
import '../models/user_model.dart';

class FirestoreDataService {
  FirestoreDataService._privateConstructor();
  static final FirestoreDataService _instance = FirestoreDataService._privateConstructor();
  factory FirestoreDataService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Classes
  Stream<List<SchoolClass>> classesStream() => _db.collection('classes')
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map((d) => SchoolClass.fromMap(d.data(), id: d.id)).toList());

  Future<void> addClass(SchoolClass c) async {
    await _db.collection('classes').doc(c.id).set(c.toMap());
  }

  Future<void> deleteClass(String id) async {
    await _db.collection('classes').doc(id).delete();
  }

  // Students
  Stream<List<Student>> studentsStream() => _db.collection('students')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Student.fromMap(d.data(), id: d.id)).toList());

  Future<void> addStudent(Student s) async {
    await _db.collection('students').doc(s.id).set(s.toMap());
  }

  Future<void> updateStudent(String id, Map<String, dynamic> updates) async {
    await _db.collection('students').doc(id).update(updates);
  }

  Future<void> deleteStudent(String id) async {
    await _db.collection('students').doc(id).delete();
  }

  // Teachers
  Stream<List<Teacher>> teachersStream() => _db.collection('teachers')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Teacher.fromMap(d.data(), id: d.id)).toList());

  Future<void> addTeacher(Teacher t) async {
    await _db.collection('teachers').doc(t.id).set(t.toMap());
  }

  Future<void> deleteTeacher(String id) async {
    await _db.collection('teachers').doc(id).delete();
  }

  // Subjects
  Stream<List<String>> subjectsStream() => _db.collection('subjects')
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map((d) => (d.data()['name'] as String? ?? '')).toList());

  Future<void> addSubject(String name) async {
    // Use subject name as the document id to simplify lookups/deletes
    final id = name;
    await _db.collection('subjects').doc(id).set({'name': name});
  }

  Future<void> deleteSubject(String name) async {
    await _db.collection('subjects').doc(name).delete();
  }

  // Users (simple records mirrored from Auth sign-ups)
  Stream<List<UserRecord>> usersStream() => _db.collection('users')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => UserRecord.fromMap(d.data(), id: d.id)).toList());

  // Storage upload for student photo
  Future<String> uploadStudentPhoto(String studentId, Uint8List bytes, {String contentType = 'image/jpeg'}) async {
    final ref = _storage.ref().child('students/$studentId/profile.jpg');
    final meta = SettableMetadata(contentType: contentType);
    await ref.putData(bytes, meta);
    final url = await ref.getDownloadURL();
    return url;
  }
}
