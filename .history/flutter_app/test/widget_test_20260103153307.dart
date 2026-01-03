import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// Mock de AuthService
class MockAuthService extends AuthService {
  bool _loggedIn;

  MockAuthService({bool loggedIn = false}) : _loggedIn = loggedIn;

  @override
  Future<bool> isLoggedIn() async => _loggedIn;

  @override
  Future<void> logout() async {
    _loggedIn = false;
  }

  void setLoggedIn(bool value) {
    _loggedIn = value;
  }
}

void main() {
  group('SplashScreen navigation', () {
    testWidgets('Splash → LoginScreen', (WidgetTester tester) async {
      final mockAuth = MockAuthService(loggedIn: false);

      await tester.pumpWidget(MyApp(authService: mockAuth));

      // SplashScreen doit apparaître
      expect(find.text('Contact Manager'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // On attend que la navigation se fasse
      await tester.pumpAndSettle(Duration(seconds: 2));

      // LoginScreen doit apparaître
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Connexion'), findsOneWidget);
      expect(find.text('Nom d\'utilisateur'), findsOneWidget);
      expect(find.text('Mot de passe'), findsOneWidget);
    });

    testWidgets('Splash → HomeScreen', (WidgetTester tester) async {
      final mockAuth = MockAuthService(loggedIn: true);

      await tester.pumpWidget(MyApp(authService: mockAuth));

      // SplashScreen doit apparaître
      expect(find.text('Contact Manager'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // On attend que la navigation se fasse
      await tester.pumpAndSettle(Duration(seconds: 2));

      // HomeScreen doit apparaître
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Mes Contacts'), findsOneWidget);

      // Vérifier le FloatingActionButton
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });
}
