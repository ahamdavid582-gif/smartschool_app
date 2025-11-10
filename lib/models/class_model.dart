class SchoolClass {
  final String id;
  final String type; // e.g., Basic or Senior secondary
  final String name; // e.g., SS1A

  SchoolClass({required this.id, required this.type, required this.name});

  factory SchoolClass.fromMap(Map<String, dynamic> map, {required String id}) {
    return SchoolClass(
      id: id,
      type: map['type'] as String? ?? '',
      name: map['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'name': name,
    };
  }
}
