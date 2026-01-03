import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/services/auth_service.dart';

// ==================== MOCK AUTH SERVICE ====================
class MockAuthService extends AuthService {
  bool _mockLoggedIn;

  MockAuthService({bool loggedIn = false}) : _mockLoggedIn = loggedIn;

  @override
  Future<bool> isLoggedIn() async => _mockLoggedIn;

  @override
  Future<void> login() async => _mockLoggedIn = true;

  @override
  Future<void> logout() async => _mockLoggedIn = false;
}

// ==================== TEST WIDGET ====================
void main() {
  testWidgets('Splash → Home navigation', (WidgetTester tester) async {
    final mockAuth = MockAuthService(loggedIn: true);

    await tester.pumpWidget(MyApp(authService: mockAuth));

    // SplashScreen apparaît
    expect(find.text('Contact Manager'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Attendre la navigation
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // HomeScreen doit apparaître
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes Contacts'), findsOneWidget);

    // FloatingActionButton présent
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
