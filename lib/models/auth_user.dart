class AuthUser {
  final String id;
  final String email;
  final String username;
  final String passwordHash;
  final DateTime createdAt;

  AuthUser({
    required this.id,
    required this.email,
    required this.username,
    required this.passwordHash,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'password_hash': passwordHash,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      passwordHash: json['password_hash'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  @override
  String toString() {
    return 'AuthUser(id: $id, email: $email, username: $username)';
  }
}
