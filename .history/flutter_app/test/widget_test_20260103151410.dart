import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/lib/main.dart';
import 'package:flutter_app/lib/screens/login_screen.dart';
import 'package:flutter_app/lib/screens/home_screen.dart';

// Version mock de AuthService pour le test
class MockAuthService {
  static bool loggedIn = false;

  static Future<bool> isLoggedIn() async {
    return loggedIn;
  }
}

// SplashScreen modifié pour accepter un "checkLogin" en paramètre (pour test)
class TestableSplashScreen extends StatefulWidget {
  final Future<bool> Function() checkLogin;

  TestableSplashScreen({required this.checkLogin});

  @override
  _TestableSplashScreenState createState() => _TestableSplashScreenState();
}

class _TestableSplashScreenState extends State<TestableSplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(Duration(seconds: 1));
    final isLoggedIn = await widget.checkLogin();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => isLoggedIn ? HomeScreen() : LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

void main() {
  testWidgets('Splash → Login → Home navigation', (WidgetTester tester) async {
    // --------------------------
    // Cas 1 : utilisateur non connecté
    // --------------------------
    MockAuthService.loggedIn = false;
    await tester.pumpWidget(MaterialApp(
      home: TestableSplashScreen(checkLogin: MockAuthService.isLoggedIn),
    ));

    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    // --------------------------
    // Cas 2 : utilisateur connecté
    // --------------------------
    MockAuthService.loggedIn = true;
    await tester.pumpWidget(MaterialApp(
      home: TestableSplashScreen(checkLogin: MockAuthService.isLoggedIn),
    ));

    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
