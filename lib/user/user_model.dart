// lib/user/user_model.dart
class User {
  final int id;
  final String username;
  final String email;
  final String status;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.status,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      status: json['status'] ?? 'Active',
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'status': status,
      };
}