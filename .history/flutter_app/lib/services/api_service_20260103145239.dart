import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/person.dart';
import 'auth_service.dart';

// Service pour communiquer avec l'API backend
class ApiService {
  // URL de base de l'API
  // Remarque selon l'environnement :
  // - Émulateur Android : 10.0.2.2
  // - Appareil physique : IP du PC (ex: 192.168.1.10)
  // - Web/Chrome : localhost
  static const String baseUrl = 'http://localhost:8000';

  // Fonction privée pour récupérer les headers avec le token d'authentification
  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken(); // Récupère le token stocké
    if (token == null || token.isEmpty) {
      throw Exception('Non authentifié. Veuillez vous reconnecter.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token', // Header d'authentification
    };
  }

  // ------------------------------
  // Récupérer tous les contacts
  // ------------------------------
  static Future<List<Person>> getPersons() async {
    try {
      final headers = await _getHeaders(); // Récupère les headers avec token
      final response = await http.get(
        Uri.parse('$baseUrl/personnes'), // Endpoint pour récupérer tous les contacts
        headers: headers,
      );

      if (response.statusCode == 200) {
        // Conversion du JSON en liste de Person
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Person.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Non autorisé. Veuillez vous reconnecter.');
      } else {
        throw Exception('Erreur lors du chargement des contacts');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // ------------------------------
  // Ajouter un contact
  // ------------------------------
  static Future<String> addPerson(Person person) async {
    try {
      final headers = await _getHeaders();

      // DEBUG : affichage des headers et du corps envoyé
      print('Headers: $headers');
      print('Adding person: ${person.toJson()}');

      final response = await http.post(
        Uri.parse('$baseUrl/personnes'), // Endpoint pour créer un contact
        headers: headers,
        body: json.encode(person.toJson()), // Conversion en JSON
      );

      // DEBUG : affichage de la réponse
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        return 'Contact ajouté avec succès';
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Erreur lors de l\'ajout');
      }
    } catch (e) {
      print('Erreur addPerson: $e'); // Affiche l'erreur dans la console
      throw Exception('$e');
    }
  }

  // ------------------------------
  // Modifier un contact
  // ------------------------------
  static Future<String> updatePerson(int id, Person person) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/personnes/$id'), // Endpoint pour modifier un contact
        headers: headers,
        body: json.encode(person.toJsonUpdate()), // JSON des champs modifiés
      );

      if (response.statusCode == 200) {
        return 'Contact modifié avec succès';
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Erreur lors de la modification');
      }
    } catch (e) {
      throw Exception('$e');
    }
  }

  // ------------------------------
  // Supprimer un contact
  // ------------------------------
  static Future<String> deletePerson(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/personnes/$id'), // Endpoint pour supprimer
        headers: headers,
      );

      if (response.statusCode == 200) {
        return 'Contact supprimé avec succès';
      } else {
        throw Exception('Erreur lors de la suppression');
      }
    } catch (e) {
      throw Exception('$e');
    }
  }
}
