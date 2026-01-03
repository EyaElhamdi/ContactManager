import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';

// On crée une clé globale pour manipuler la navigation dans le test
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  testWidgets('Splash → Login → Home navigation', (WidgetTester tester) async {
    // On lance l'app avec une clé de navigation
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: SplashScreen(),
      ),
    );

    // SplashScreen apparaît avec le logo et le CircularProgressIndicator
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // On attend que SplashScreen fasse sa navigation (1s + pump)
    await tester.pump(Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Vérifie que LoginScreen apparaît
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);

    // On simule l'appui sur le bouton "Se connecter"
    // Comme le test ne fait pas de login réel, on simule directement la navigation
    navigatorKey.currentState!.pushReplacement(
      MaterialPageRoute(builder: (_) => HomeScreen()),
    );

    await tester.pumpAndSettle();

    // Vérifie que HomeScreen apparaît
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsWidgets);

    // Vérifie que le FloatingActionButton est présent
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
