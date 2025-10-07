class User {
  final String id;       // user_id (String for Firebase UID)
  final bool isAdmin;    // is_admin field
  final String name;     // name field
  final String email;    // email field
  final String password; // password field

  User({
    required this.id,
    required this.isAdmin,
    required this.name,
    required this.email,
    required this.password,
  });

  // Convert User to Map for Firebase storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'isAdmin': isAdmin,
      'name': name,
      'email': email,
      'password': password, // Note: In production, hash passwords and use Firebase Auth
    };
  }

  // Create User from Map (Firebase retrieval)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toString() ?? '',
      isAdmin: map['isAdmin'] ?? false,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
    );
  }

  // Create a copy with updated fields
  User copyWith({
    String? id,
    bool? isAdmin,
    String? name,
    String? email,
    String? password,
  }) {
    return User(
      id: id ?? this.id,
      isAdmin: isAdmin ?? this.isAdmin,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  @override
  String toString() {
    return 'User{id: $id, name: $name, email: $email}';
  }
}