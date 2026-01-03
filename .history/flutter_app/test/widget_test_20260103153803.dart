import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';
import '../lib/screens/login_screen.dart';
import '../lib/screens/home_screen.dart';
import '../lib/services/auth_service.dart';

// Mock d'AuthService pour les tests
class MockAuthService extends AuthService {
  bool loggedIn;

  MockAuthService({this.loggedIn = false});

  @override
  Future<bool> isLoggedIn() async {
    return loggedIn;
  }

  @override
  Future<void> logout() async {
    loggedIn = false;
  }
}

void main() {
  testWidgets('Splash → Home navigation', (WidgetTester tester) async {
    // Créer un mock qui simule utilisateur connecté
    final mockAuth = MockAuthService(loggedIn: true);

    // Lancer l'application avec le mock
    await tester.pumpWidget(MyApp(authService: mockAuth));

    // Vérifier que SplashScreen est visible
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attendre que SplashScreen termine sa navigation
    await tester.pumpAndSettle(Duration(seconds: 2));

    // HomeScreen doit être affiché
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // FloatingActionButton doit être présent
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Splash → Login navigation', (WidgetTester tester) async {
    // Créer un mock qui simule utilisateur non connecté
    final mockAuth = MockAuthService(loggedIn: false);

    // Lancer l'application avec le mock
    await tester.pumpWidget(MyApp(authService: mockAuth));

    // Vérifier que SplashScreen est visible
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attendre que SplashScreen termine sa navigation
    await tester.pumpAndSettle(Duration(seconds: 2));

    // LoginScreen doit être affiché
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Nom d\'utilisateur'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
  });
}
