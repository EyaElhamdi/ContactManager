import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// Mock d'AuthService pour tests
class MockAuthService {
  static bool loggedIn = false;

  // Simule la vérification de connexion
  static Future<bool> isLoggedIn() async {
    return loggedIn;
  }

  // Simule la déconnexion
  static Future<void> logout() async {
    loggedIn = false;
  }
}

void main() {
  testWidgets('Splash → Home navigation', (WidgetTester tester) async {
    // On simule un utilisateur déjà connecté
    MockAuthService.loggedIn = true;

    // Remplacer temporairement AuthService par MockAuthService
    AuthService.isLoggedIn = MockAuthService.isLoggedIn;

    await tester.pumpWidget(MyApp());

    // Vérifier que SplashScreen s'affiche
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attendre que la navigation automatique se fasse
    await tester.pumpAndSettle(Duration(seconds: 2));

    // Vérifier que HomeScreen s'affiche
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // Vérifier la présence du FloatingActionButton pour ajouter un contact
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Splash → Login navigation', (WidgetTester tester) async {
    // On simule un utilisateur non connecté
    MockAuthService.loggedIn = false;

    // Remplacer temporairement AuthService par MockAuthService
    AuthService.isLoggedIn = MockAuthService.isLoggedIn;

    await tester.pumpWidget(MyApp());

    // Vérifier que SplashScreen s'affiche
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attendre que la navigation automatique se fasse
    await tester.pumpAndSettle(Duration(seconds: 2));

    // Vérifier que LoginScreen s'affiche
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Nom d\'utilisateur'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
  });
}
