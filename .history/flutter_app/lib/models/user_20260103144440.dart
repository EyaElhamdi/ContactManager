class User {
  final int id; // Identifiant unique de l'utilisateur, obligatoire
  final String username; // Nom d'utilisateur, obligatoire
  final String email; // Adresse email de l'utilisateur, obligatoire

  // Constructeur pour initialiser un objet User
  User({
    required this.id,
    required this.username,
    required this.email,
  });

  // Factory pour créer une instance de User à partir d'un JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'], // Récupère l'id depuis le JSON
      username: json['username'], // Récupère le nom d'utilisateur depuis le JSON
      email: json['email'], // Récupère l'email depuis le JSON
    );
  }

  // Convertit l'objet User en JSON (utile pour envoyer des données au serveur)
  Map<String, dynamic> toJson() {
    return {
      'id': id, // Ajoute l'id dans le JSON
      'username': username, // Ajoute le nom d'utilisateur dans le JSON
      'email': email, // Ajoute l'email dans le JSON
    };
  }
}
