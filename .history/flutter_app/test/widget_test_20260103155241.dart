import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Splash → Home navigation', (WidgetTester tester) async {
    // Simuler un token pour que isLoggedIn retourne true
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abcdefghijklmnopqrstuvwxyz123456' // >30 caractères
    });

    await tester.pumpWidget(const MyApp());

    // Vérifie le SplashScreen
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attend la navigation
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Vérifie que HomeScreen apparaît
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // Vérifie le FloatingActionButton
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
