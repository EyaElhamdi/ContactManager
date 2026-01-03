class Person {
  final int? id; // Identifiant unique de la personne, optionnel
  final String nom; // Nom de la personne, obligatoire
  final String prenom; // Prénom de la personne, obligatoire
  final String telephone; // Numéro de téléphone, obligatoire

  // Constructeur pour initialiser une personne
  Person({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
  });

  // Crée une instance de Person à partir d'un JSON
  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
    );
  }

  // Convertit l'objet Person en JSON
  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
    };
  }

  // Convertit l'objet en JSON pour mise à jour
  // N'inclut que les champs non vides
  Map<String, dynamic> toJsonUpdate() {
    return {
      if (nom.isNotEmpty) 'nom': nom,
      if (prenom.isNotEmpty) 'prenom': prenom,
      if (telephone.isNotEmpty) 'telephone': telephone,
    };
  }
}
