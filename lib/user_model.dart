class User {
  final int id;
  final String name;
  final String email;
  final String? foto;

  User({required this.id, required this.name, required this.email, this.foto});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.parse(json['id']),
       name: json['name'], 
       email: json['email'],
       foto: json['foto'],
       );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'foto': foto,
    };
  }
}