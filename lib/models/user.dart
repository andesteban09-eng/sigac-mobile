class User {
  final int id;
  final String name;
  final String lastName;
  final String email;
  final String rol;

  const User({
    required this.id,
    required this.name,
    required this.lastName,
    required this.email,
    required this.rol,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.parse(json['id'].toString()),
      name: json['name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      rol: json['rol'] as String,
    );
  }

  String get fullName => '$name $lastName';
}
