class Student {
  final String id;
  final String firstName;
  final String lastName;
  final String classId; // reference to SchoolClass.id
  final String parentsContact;
  final String parentsAddress;
  final String? photoUrl;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.classId,
    required this.parentsContact,
    required this.parentsAddress,
    this.photoUrl,
  });

  factory Student.fromMap(Map<String, dynamic> map, {required String id}) {
    return Student(
      id: id,
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      classId: map['classId'] as String? ?? '',
      parentsContact: map['parentsContact'] as String? ?? '',
      parentsAddress: map['parentsAddress'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'classId': classId,
      'parentsContact': parentsContact,
      'parentsAddress': parentsAddress,
      'photoUrl': photoUrl ?? '',
      'createdAt': DateTime.now(),
    };
  }
}
