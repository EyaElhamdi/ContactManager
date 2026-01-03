import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// Mock de AuthService pour les tests
class MockAuthService extends AuthService {
  bool _loggedIn = false;

  MockAuthService({bool loggedIn = false}) {
    _loggedIn = loggedIn;
  }

  @override
  Future<bool> isLoggedIn() async {
    return _loggedIn;
  }

  @override
  Future<void> logout() async {
    _loggedIn = false;
  }

  // Permet de changer le statut pendant le test
  void setLoggedIn(bool value) {
    _loggedIn = value;
  }
}

void main() {
  group('SplashScreen navigation tests', () {
    testWidgets('Splash → Login navigation', (WidgetTester tester) async {
      // On simule un utilisateur non connecté
      final mockAuth = MockAuthService(loggedIn: false);

      await tester.pumpWidget(MyApp(authService: mockAuth));

      // SplashScreen doit apparaître
      expect(find.text('Contact Manager'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // On attend que la navigation se fasse
      await tester.pumpAndSettle(Duration(seconds: 2));

      // LoginScreen doit être affiché
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Connexion'), findsOneWidget);
      expect(find.text('Nom d\'utilisateur'), findsOneWidget);
      expect(find.text('Mot de passe'), findsOneWidget);
    });

    testWidgets('Splash → Home navigation', (WidgetTester tester) async {
      // On simule un utilisateur connecté
      final mockAuth = MockAuthService(loggedIn: true);

      await tester.pumpWidget(MyApp(authService: mockAuth));

      // SplashScreen doit apparaître
      expect(find.text('Contact Manager'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // On attend que la navigation se fasse
      await tester.pumpAndSettle(Duration(seconds: 2));

      // HomeScreen doit être affiché
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Mes Contacts'), findsOneWidget);

      // FloatingActionButton pour ajouter un contact
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Ajouter'), findsNothing); // si le texte n'est pas sur le FAB
    });
  });
}
