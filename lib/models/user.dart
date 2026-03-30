class User {
  final String? id;
  final String name;
  final String surname;
  final String email;
  final String password;
  final String? avatar;
  final bool isSeller;

  User({
    this.id,
    required this.name,
    required this.surname,
    required this.email,
    required this.password,
    this.avatar,
    this.isSeller = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      // On protège chaque champ obligatoire avec ?? ''
      name: json['name']?.toString() ?? 'Utilisateur',
      surname: json['surname']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      avatar: json['avatar']?.toString(),
      // Vérification du booléen
      isSeller: json['isSeller'] ?? json['seller'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'surname': surname,
      'email': email,
      'password': password,
      'avatar': avatar,
      'isSeller': isSeller,
    };
  }
}