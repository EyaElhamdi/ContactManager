import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// On crée une version mock de AuthService
class MockAuthService extends AuthService {
  bool _loggedIn;

  MockAuthService(this._loggedIn);

  @override
  Future<bool> isLoggedIn() async {
    return _loggedIn;
  }

  @override
  Future<void> logout() async {
    _loggedIn = false;
  }
}

void main() {
  testWidgets('Splash → Home navigation', (WidgetTester tester) async {
    // Ici on instancie le mock avec utilisateur connecté
    final authService = MockAuthService(true);

    // Injecter le mock dans l'application
    await tester.pumpWidget(MyApp(authService: authService));

    // SplashScreen doit apparaître
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // On attend que la navigation automatique se fasse
    await tester.pumpAndSettle(Duration(seconds: 2));

    // HomeScreen doit être affiché
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // FloatingActionButton pour ajouter contact
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Splash → Login navigation', (WidgetTester tester) async {
    // Mock avec utilisateur non connecté
    final authService = MockAuthService(false);

    await tester.pumpWidget(MyApp(authService: authService));

    // SplashScreen doit apparaître
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // On attend que la navigation automatique se fasse
    await tester.pumpAndSettle(Duration(seconds: 2));

    // LoginScreen doit apparaître
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Nom d\'utilisateur'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
  });
}
