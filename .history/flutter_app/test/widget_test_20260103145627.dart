import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';

void main() {
  testWidgets('Login screen displays all fields and buttons', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // Vérifie que le SplashScreen apparaît d'abord
    expect(find.text('Contact Manager'), findsOneWidget);
    await tester.pumpAndSettle(); // attend la navigation vers login ou home

    // Vérifie que l'on est sur LoginScreen si pas connecté
    expect(find.byType(LoginScreen), findsOneWidget);

    // Vérifie la présence des champs username et password
    expect(find.widgetWithText(TextFormField, 'Nom d\'utilisateur'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Mot de passe'), findsOneWidget);

    // Vérifie le bouton connexion
    expect(find.widgetWithText(ElevatedButton, 'Se connecter'), findsOneWidget);
  });

  testWidgets('Home screen displays contacts list or empty state', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // Simule un utilisateur déjà connecté
    await tester.runAsync(() async {
      await Future.delayed(Duration(seconds: 2)); // laisse le temps au splash de finir
    });
    await tester.pumpAndSettle();

    // Vérifie qu'on est sur HomeScreen
    expect(find.byType(HomeScreen), findsOneWidget);

    // Vérifie le bouton ajouter
    expect(find.widgetWithText(FloatingActionButton, 'Ajouter'), findsOneWidget);

    // Vérifie la présence du texte "Aucun contact" si la liste est vide
    if (find.text('Aucun contact').evaluate().isNotEmpty) {
      expect(find.text('Appuyez sur + pour ajouter'), findsOneWidget);
    }
  });

  testWidgets('Navigation from Home to AddPersonScreen works', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    await tester.runAsync(() async {
      await Future.delayed(Duration(seconds: 2));
    });
    await tester.pumpAndSettle();

    // Appuie sur le bouton Ajouter
    final addButton = find.widgetWithText(FloatingActionButton, 'Ajouter');
    expect(addButton, findsOneWidget);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    // Vérifie que la page AddPersonScreen est affichée
    expect(find.text('Ajouter un Contact'), findsOneWidget);
  });
}
