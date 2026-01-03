import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  // URL de base pour l'API (à modifier selon l'environnement)
  static const String baseUrl = 'http://localhost:8000';

  // ===============================
  // INSCRIPTION
  // ===============================
  static Future<Map<String, dynamic>> register(
      String username, String email, String password) async {
    try {
      print('📤 Tentative d\'inscription: $username');

      // Requête POST vers /auth/register avec le corps JSON
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      print('📥 Réponse inscription: ${response.statusCode}');

      if (response.statusCode == 201) {
        // Décodage du JSON de réponse
        final data = json.decode(response.body);

        // Sauvegarde du token pour les futures requêtes authentifiées
        final token = data['access_token'];
        print('🔑 Token reçu: ${token.substring(0, 30)}...');
        await _saveToken(token);

        // Retourne succès avec les informations utilisateur
        print('✅ Inscription réussie');
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'message': 'Inscription réussie'
        };
      } else {
        final errorData = json.decode(response.body);
        print('❌ Erreur: ${errorData['detail']}');
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Erreur lors de l\'inscription'
        };
      }
    } catch (e) {
      print('❌ Exception register: $e');
      return {'success': false, 'message': 'Erreur de connexion au serveur'};
    }
  }

  // ===============================
  // CONNEXION
  // ===============================
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    try {
      print('📤 Tentative de connexion: $username');

      // Requête POST vers /auth/login
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      print('📥 Réponse connexion: ${response.statusCode}');
      print('📦 Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Sauvegarde du token
        final token = data['access_token'];
        print('🔑 Token reçu: ${token.substring(0, 30)}...');
        await _saveToken(token);

        // Vérifie que le token a bien été sauvegardé
        final savedToken = await getToken();
        print('✅ Token sauvegardé: ${savedToken != null}');

        print('✅ Connexion réussie');
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'message': 'Connexion réussie'
        };
      } else {
        final errorData = json.decode(response.body);
        print('❌ Erreur: ${errorData['detail']}');
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Identifiants incorrects'
        };
      }
    } catch (e) {
      print('❌ Exception login: $e');
      return {'success': false, 'message': 'Erreur de connexion au serveur: $e'};
    }
  }

  // ===============================
  // DECONNEXION
  // ===============================
  static Future<void> logout() async {
    print('👋 Déconnexion...');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token'); // Supprime le token stocké
    print('✅ Token supprimé');
  }

  // ===============================
  // SAUVEGARDE DU TOKEN
  // ===============================
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString('auth_token', token);
    print('💾 Token sauvegardé: $saved');
  }

  // ===============================
  // RÉCUPÉRATION DU TOKEN
  // ===============================
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null) {
      print('🔍 Token récupéré: ${token.substring(0, 30)}...');
    } else {
      print('⚠️ Aucun token trouvé');
    }
    return token;
  }

  // ===============================
  // VERIFIER SI UTILISATEUR CONNECTÉ
  // ===============================
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final loggedIn = token != null && token.isNotEmpty;
    print('🔐 Est connecté: $loggedIn');
    return loggedIn;
  }

  // ===============================
  // RECUPERER LES INFOS DE L'UTILISATEUR
  // ===============================
  static Future<User?> getCurrentUser() async {
    try {
      final token = await getToken();
      if (token == null) {
        print('❌ Pas de token pour getCurrentUser');
        return null;
      }

      print('📤 Récupération utilisateur courant');

      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'), // Endpoint pour récupérer l'utilisateur courant
        headers: {
          'Authorization': 'Bearer $token', // Authentification via token
        },
      );

      print('📥 Réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final user = User.fromJson(json.decode(response.body));
        print('✅ Utilisateur: ${user.username}');
        return user;
      } else {
        print('❌ Erreur récupération utilisateur');
        return null;
      }
    } catch (e) {
      print('❌ Exception getCurrentUser: $e');
      return null;
    }
  }
}
