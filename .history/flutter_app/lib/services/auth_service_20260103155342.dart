import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  // URL de base pour l'API
  static const String baseUrl = 'http://localhost:8000';

  // ============================
  // INSCRIPTION
  // ============================
  static Future<Map<String, dynamic>> register(
      String username, String email, String password) async {
    try {
      print('📤 Tentative d\'inscription: $username');

      // Envoi d'une requête POST vers l'endpoint /auth/register
      // avec le corps JSON contenant username, email et password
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
        // Si succès (201), décoder le JSON de réponse
        final data = json.decode(response.body);

        // Récupérer le token JWT et le sauvegarder localement
        final token = data['access_token'];
        print('🔑 Token reçu: ${token.substring(0, 30)}...');
        await _saveToken(token);

        // Retourner success et les informations utilisateur
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'message': 'Inscription réussie'
        };
      } else {
        // Si code différent de 201, récupérer le message d'erreur
        final errorData = json.decode(response.body);
        print('❌ Erreur: ${errorData['detail']}');
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Erreur lors de l\'inscription'
        };
      }
    } catch (e) {
      // Gestion des exceptions réseau ou JSON
      print('❌ Exception register: $e');
      return {'success': false, 'message': 'Erreur de connexion au serveur'};
    }
  }

  // ============================
  // CONNEXION
  // ============================
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    try {
      print('📤 Tentative de connexion: $username');

      // Requête POST vers /auth/login avec username et password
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
        // Si succès, décoder la réponse JSON
        final data = json.decode(response.body);

        // Sauvegarder le token JWT dans SharedPreferences
        final token = data['access_token'];
        print('🔑 Token reçu: ${token.substring(0, 30)}...');
        await _saveToken(token);

        // Vérifier que le token est bien sauvegardé
        final savedToken = await getToken();
        print('✅ Token sauvegardé: ${savedToken != null}');

        // Retourner succès et infos utilisateur
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'message': 'Connexion réussie'
        };
      } else {
        // Si échec, extraire le message d'erreur depuis le JSON
        final errorData = json.decode(response.body);
        print('❌ Erreur: ${errorData['detail']}');
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Identifiants incorrects'
        };
      }
    } catch (e) {
      // Gestion des exceptions (réseau, JSON, etc.)
      print('❌ Exception login: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur: $e'
      };
    }
  }

  // ============================
  // DECONNEXION
  // ============================
  static Future<void> logout() async {
    // Supprime le token JWT de SharedPreferences
    print('👋 Déconnexion...');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    print('✅ Token supprimé');
  }

  // ============================
  // SAUVEGARDE DU TOKEN
  // ============================
  static Future<void> _saveToken(String token) async {
    // Sauvegarde le token dans SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString('auth_token', token);
    print('💾 Token sauvegardé: $saved');
  }

  // ============================
  // RÉCUPÉRATION DU TOKEN
  // ============================
  static Future<String?> getToken() async {
    // Récupère le token JWT depuis SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null) {
      final displayToken = token.length > 30 ? token.substring(0, 30) : token;
      print('🔍 Token récupéré: $displayToken...');
    } else {
      print('⚠️ Aucun token trouvé');
    }

    return token;
  }

  // ============================
  // VERIFICATION SI CONNECTÉ
  // ============================
  static Future<bool> isLoggedIn() async {
    // Vérifie si un token est présent et non vide
    final token = await getToken();
    final loggedIn = token != null && token.isNotEmpty;
    print('🔐 Est connecté: $loggedIn');
    return loggedIn;
  }

  // ============================
  // RECUPERATION UTILISATEUR
  // ============================
  static Future<User?> getCurrentUser() async {
    try {
      // Récupère le token pour authentifier la requête
      final token = await getToken();
      if (token == null) {
        print('❌ Pas de token pour getCurrentUser');
        return null;
      }

      print('📤 Récupération utilisateur courant');

      // GET vers /auth/me pour obtenir les infos de l'utilisateur connecté
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Si succès, transformer le JSON en objet User
        final user = User.fromJson(json.decode(response.body));
        print('✅ Utilisateur: ${user.username}');
        return user;
      } else {
        print('❌ Erreur récupération utilisateur');
        return null;
      }
    } catch (e) {
      // Gestion des exceptions réseau ou JSON
      print('❌ Exception getCurrentUser: $e');
      return null;
    }
  }
}
