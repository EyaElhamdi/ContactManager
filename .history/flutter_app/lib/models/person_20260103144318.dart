//flutter_app/lib/models/person.dart
class Person {
  final int? id;
  final String nom;
  final String prenom;
  final String telephone;

  Person({
    this.id,
    required this.nom,
    required this.prenom,
    required this.te// Définition du modèle Person pour représenter une personne dans l'application
class Person {
  // Identifiant unique de la personne, optionnel (peut être null)
  final int? id;
  
  // Nom de la personne, obligatoire
  final String nom;
  
  // Prénom de la personne, obligatoire
  final String prenom;
  
  // Numéro de téléphone de la personne, obligatoire
  final String telephone;

  // Constructeur de la classe Person
  // 'id' est optionnel, les autres champs sont requis
  Person({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
  });

  // Factory pour créer une instance de Person à partir d'un JSON
  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'],             // Récupération de l'id depuis le JSON
      nom: json['nom'],           // Récupération du nom depuis le JSON
      prenom: json['prenom'],     // Récupération du prénom depuis le JSON
      telephone: json['telephone'], // Récupération du téléphone depuis le JSON
    );
  }

  // Méthode pour convertir un objet Person en JSON (utile pour l'envoi au serveur)
  Map<String, dynamic> toJson() {
    return {
      'nom': nom,                 // Ajout du nom au JSON
      'prenom': prenom,           // Ajout du prénom au JSON
      'telephone': telephone,     // Ajout du téléphone au JSON
    };
  }

  // Méthode pour générer un JSON pour la mise à jour des données
  // Ne retourne que les champs qui ne sont pas vides
  Map<String, dynamic> toJsonUpdate() {
    return {
      if (nom.isNotEmpty) 'nom': nom,           // Inclut le nom si non vide
      if (prenom.isNotEmpty) 'prenom': prenom,  // Inclut le prénom si non vide
      if (telephone.isNotEmpty) 'telephone': telephone, // Inclut le téléphone si non vide
    };
  }
}
lephone,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
    };
  }

  // Pour la modification
  Map<String, dynamic> toJsonUpdate() {
    return {
      if (nom.isNotEmpty) 'nom': nom,
      if (prenom.isNotEmpty) 'prenom': prenom,
      if (telephone.isNotEmpty) 'telephone': telephone,
    };
  }
}