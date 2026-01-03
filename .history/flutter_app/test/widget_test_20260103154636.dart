import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';
import '../lib/screens/home_screen.dart';
import '../lib/screens/login_screen.dart';
import '../lib/services/auth_service.dart';

// Mock d'AuthService
class MockAuthService extends AuthService {
  final bool mockLoggedIn;
  MockAuthService({this.mockLoggedIn = false});

  @override
  Future<bool> isLoggedIn() async => mockLoggedIn;
}

void main() {
  testWidgets('Splash → Home navigation', (WidgetTester tester) async {
    // On simule utilisateur connecté
    final mockService = MockAuthService(mockLoggedIn: true);

    await tester.pumpWidget(MyApp(authService: mockService));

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
