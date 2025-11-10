class UserRecord {
  final String id;
  final String? email;
  final DateTime? createdAt;

  UserRecord({required this.id, this.email, this.createdAt});

  factory UserRecord.fromMap(Map<String, dynamic> map, {required String id}) {
    final created = map['createdAt'];
    DateTime? dt;
    if (created is DateTime) dt = created;
    // Firestore serverTimestamp may come as Timestamp - but Firestore package maps it to Timestamp
    try {
      if (created != null && dt == null) {
        // attempt to parse if it's a String
        dt = DateTime.tryParse(created.toString());
      }
    } catch (_) {}
    return UserRecord(
      id: id,
      email: map['email'] as String?,
      createdAt: dt,
    );
  }

  Map<String, dynamic> toMap() => {
        'email': email,
        'createdAt': createdAt?.toIso8601String(),
      };
}
