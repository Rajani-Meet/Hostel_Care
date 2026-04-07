class User {
  final String id;
  final String name;
  final String email;
  final String?
  passwordHash; // Made optional as it might not be relevant in Supabase Auth
  final String role;
  final String? hostelId;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.passwordHash,
    required this.role,
    this.hostelId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'hostel_id': hostelId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'].toString(), // UUID matches
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      passwordHash: map['passwordHash'], // Optional
      role: map['role'] ?? 'Student',
      hostelId: map['hostel_id'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
