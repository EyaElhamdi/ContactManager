import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// On crée une clé pour trouver facilement les widgets
final splashKey = Key('splash_screen');
final loginKey = Key('login_screen');
final homeKey = Key('home_screen');

class TestAuthService extends AuthService {
  static bool loggedIn = false;

  // On mock isLoggedIn
  static Future<bool> isLoggedIn() async => loggedIn;
}

void main() {
  testWidgets('Navigation Splash → Login → Home', (WidgetTester tester) async {
    // On commence non connecté
    TestAuthService.loggedIn = false;

    // Lancer l'app
    await tester.pumpWidget(MyApp());

    // SplashScreen apparaît
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // On attend que SplashScreen fasse la navigation
    await tester.pumpAndSettle();

    // LoginScreen apparaît
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);

    // On simule utilisateur connecté
    TestAuthService.loggedIn = true;

    // Relancer l'app
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();

    // HomeScreen apparaît
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
