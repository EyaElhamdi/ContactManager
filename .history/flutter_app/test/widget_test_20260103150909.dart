import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';

// Version mockée de AuthService pour le test
class TestAuthService {
  static bool loggedIn = false;

  static Future<bool> isLoggedIn() async => loggedIn;
}

void main() {
  testWidgets('SplashScreen navigue vers Login ou Home selon login', (WidgetTester tester) async {
    // --------------------------
    // Cas 1 : utilisateur non connecté
    // --------------------------
    TestAuthService.loggedIn = false;

    await tester.pumpWidget(MaterialApp(home: SplashScreen()));

    // SplashScreen s'affiche
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // On attend la navigation automatique
    await tester.pumpAndSettle();

    // LoginScreen doit apparaître
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);

    // --------------------------
    // Cas 2 : utilisateur connecté
    // --------------------------
    TestAuthService.loggedIn = true;

    // On relance SplashScreen
    await tester.pumpWidget(MaterialApp(home: SplashScreen()));
    await tester.pumpAndSettle();

    // HomeScreen doit apparaître
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // FloatingActionButton pour ajouter contact
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
