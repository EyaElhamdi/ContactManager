import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// Classe mock pour AuthService
class MockAuthService {
  static bool loggedIn = false;

  static Future<bool> isLoggedIn() async {
    return loggedIn;
  }
}

void main() {
  testWidgets('SplashScreen navigue vers Login ou Home selon login', (WidgetTester tester) async {
    // On commence avec utilisateur non connecté
    MockAuthService.loggedIn = false;

    // Pump de l'app avec override du AuthService
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return SplashScreen();
          },
        ),
      ),
    );

    // SplashScreen doit apparaître
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attendre la navigation du SplashScreen
    await tester.pumpAndSettle();

    // Comme loggedIn = false, LoginScreen doit apparaître
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);

    // Maintenant on simule utilisateur connecté
    MockAuthService.loggedIn = true;

    // Relancer le widget SplashScreen
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return SplashScreen();
          },
        ),
      ),
    );

    // Attendre la navigation du SplashScreen
    await tester.pumpAndSettle();

    // HomeScreen doit apparaître
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // Vérifier que FloatingActionButton existe
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
