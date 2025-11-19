class TaskModel {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String ownerId;
  final List<String> sharedWith; // List of user IDs
  final String? ownerEmail;
  final Map<String, String>? sharedWithEmails; // userId -> email mapping

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
    required this.ownerId,
    required this.sharedWith,
    this.ownerEmail,
    this.sharedWithEmails,
  });

  // Convert to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'ownerId': ownerId,
      'sharedWith': sharedWith,
      'ownerEmail': ownerEmail,
      'sharedWithEmails': sharedWithEmails,
    };
  }

  // Create from JSON
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      ownerId: json['ownerId'] ?? '',
      sharedWith: List<String>.from(json['sharedWith'] ?? []),
      ownerEmail: json['ownerEmail'],
      sharedWithEmails: json['sharedWithEmails'] != null
          ? Map<String, String>.from(json['sharedWithEmails'])
          : null,
    );
  }

  // Legacy method for compatibility
  Map<String, dynamic> toMap() => toJson();
  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel.fromJson(map);

  // Create a copy with updated fields
  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? ownerId,
    List<String>? sharedWith,
    String? ownerEmail,
    Map<String, String>? sharedWithEmails,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ownerId: ownerId ?? this.ownerId,
      sharedWith: sharedWith ?? this.sharedWith,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      sharedWithEmails: sharedWithEmails ?? this.sharedWithEmails,
    );
  }
}

