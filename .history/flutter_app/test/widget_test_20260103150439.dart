import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// Création d'une interface pour AuthService
abstract class IAuthService {
  Future<bool> isLoggedIn();
  Future<void> logout();
}

// Mock d'AuthService
class MockAuthService implements IAuthService {
  bool _loggedIn;

  MockAuthService(this._loggedIn);

  @override
  Future<bool> isLoggedIn() async => _loggedIn;

  @override
  Future<void> logout() async => _loggedIn = false;
}

void main() {
  testWidgets('Splash → Login → Home navigation', (WidgetTester tester) async {
    // On utilise un mock avec utilisateur non connecté
    final authService = MockAuthService(false);

    // On injecte le mock via MyApp
    await tester.pumpWidget(MyApp(authService: authService));

    // SplashScreen apparaît
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attendre que le SplashScreen termine sa navigation
    await tester.pumpAndSettle();

    // LoginScreen apparaît
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Nom d\'utilisateur'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);

    // On simule maintenant un utilisateur connecté
    authService._loggedIn = true;

    // Recrée l'app avec utilisateur connecté
    await tester.pumpWidget(MyApp(authService: authService));
    await tester.pumpAndSettle();

    // HomeScreen apparaît
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // Vérifier le FloatingActionButton pour ajouter contact
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
