class Teacher {
  final String id;
  final String firstName;
  final String lastName;
  final List<String> subjects; // subject names or ids
  final String contact;

  Teacher({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.subjects,
    required this.contact,
  });

  factory Teacher.fromMap(Map<String, dynamic> map, {required String id}) {
    final subjects = <String>[];
    if (map['subjects'] != null && map['subjects'] is List) {
      for (final s in map['subjects']) {
        subjects.add(s.toString());
      }
    }
    return Teacher(
      id: id,
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      subjects: subjects,
      contact: map['contact'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'subjects': subjects,
      'contact': contact,
      'createdAt': DateTime.now(),
    };
  }
}
