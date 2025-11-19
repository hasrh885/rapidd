class UserModel {
  final String id;
  final String email;
  final String? displayName;

  UserModel({
    required this.id,
    required this.email,
    this.displayName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'],
    );
  }

  // Legacy method for compatibility
  Map<String, dynamic> toMap() => toJson();
  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel.fromJson(map);
}

