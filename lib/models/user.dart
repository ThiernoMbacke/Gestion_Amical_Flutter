class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? travailleurId; // Ajout pour lier au travailleur

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.travailleurId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'] ?? 'travailleur',
      travailleurId: json['travailleur_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'travailleur_id': travailleurId,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isTravailleur => role == 'travailleur';
}