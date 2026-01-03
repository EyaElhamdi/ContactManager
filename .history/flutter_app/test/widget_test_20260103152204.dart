import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// Mock AuthService
class MockAuthService extends AuthService {
  static bool loggedIn = false;

  static @override
  Future<bool> isLoggedIn() async => loggedIn;

  static @override
  Future<void> logout() async => loggedIn = false;
}

void main() {
  testWidgets('Splash → Login → Home navigation', (WidgetTester tester) async {
    // On commence avec utilisateur connecté pour HomeScreen
    MockAuthService.loggedIn = true;

    await tester.pumpWidget(MyApp());

    // SplashScreen apparaît
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // On attend que SplashScreen termine sa navigation
    await tester.pumpAndSettle(Duration(seconds: 2));

    // HomeScreen apparaît
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // FloatingActionButton pour ajouter contact
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Splash → Login navigation for not logged in', (WidgetTester tester) async {
    // Utilisateur non connecté
    MockAuthService.loggedIn = false;

    await tester.pumpWidget(MyApp());

    await tester.pumpAndSettle(Duration(seconds: 2));

    // LoginScreen apparaît
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
  });
}
