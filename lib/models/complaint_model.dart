class Complaint {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final String location;
  final String priority;
  final String status;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime updatedAt;

  Complaint({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.priority,
    required this.status,
    this.assignedTo,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      // 'id': id, // Supabase generates ID if not provided, or we can send it.
      // Usually better to let DB generate, but here we might be creating it locally?
      // Actually Supabase defaults id: gen_random_uuid().
      // If we send it, fine.
      'user_id': userId,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'priority': priority,
      'status': status,
      'assigned_to': assignedTo,
      // 'created_at': createdAt.toIso8601String(), // Let DB handle timestamps
      // 'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Complaint.fromMap(Map<String, dynamic> map) {
    return Complaint(
      id: map['id'].toString(), // UUID
      userId: map['user_id'].toString(),
      title: map['title'],
      description: map['description'] ?? '',
      category: map['category'],
      location: map['location'] ?? '',
      priority: map['priority'] ?? 'Medium',
      status: map['status'] ?? 'Open',
      assignedTo: map['assigned_to']?.toString(),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at'] ?? map['created_at']),
    );
  }

  Complaint copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? category,
    String? location,
    String? priority,
    String? status,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Complaint(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
