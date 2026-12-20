/// Model data User (setara dengan tabel `users` pada proposal).
class User {
  final int? id;
  final String name;
  final String email;
  final String password; // disimpan dalam bentuk hash SHA-256
  final String birthdate; // format yyyy-MM-dd
  final bool isAdmin;
  final String avatar; // path foto profil di perangkat / data URI di Web
  final String bio; // bio singkat pengguna (sesuai proposal 3.3.5)
  final String createdAt;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.birthdate,
    this.isAdmin = false,
    this.avatar = '',
    this.bio = '',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      birthdate: map['birthdate'] as String? ?? '',
      isAdmin: (map['is_admin'] as int? ?? 0) == 1,
      avatar: map['avatar'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'birthdate': birthdate,
      'is_admin': isAdmin ? 1 : 0,
      'avatar': avatar,
      'bio': bio,
      'created_at': createdAt,
    };
  }

  User copyWith({
    String? name,
    String? email,
    String? password,
    String? birthdate,
    bool? isAdmin,
    String? avatar,
    String? bio,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      birthdate: birthdate ?? this.birthdate,
      isAdmin: isAdmin ?? this.isAdmin,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      createdAt: createdAt,
    );
  }

  String get roleLabel => isAdmin ? 'Administrator' : 'Member';
}
