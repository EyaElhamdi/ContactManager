import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';

void main() {
  // Point d'entrée de l'application
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // MaterialApp configure le thème, la navigation et la page d'accueil
    return MaterialApp(
      title: 'Contact Manager', // Titre de l'application
      debugShowCheckedModeBanner: false, // Supprime le bandeau debug
      theme: ThemeData(
        primarySwatch: Colors.blue, // Couleur principale
        useMaterial3: true, // Utiliser le style Material 3
        fontFamily: 'Roboto', // Police par défaut
      ),
      home: SplashScreen(), // Page initiale (écran de chargement)
    );
  }
}

// Écran de splash/loading initial
class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Vérifie si l'utilisateur est connecté dès l'initialisation
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Attendre 1 seconde pour afficher l'effet splash
    await Future.delayed(Duration(seconds: 1));

    // Vérifier si l'utilisateur a un token actif
    final isLoggedIn = await AuthService.isLoggedIn();

    if (mounted) {
      // Naviguer vers l'écran approprié selon le statut de connexion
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
    // UI du splash screen
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Gradient de fond
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo rond avec ombre
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.contacts,
                  size: 70,
                  color: Color(0xFF667eea),
                ),
              ),
              SizedBox(height: 30),

              // Nom de l'application
              Text(
                'Contact Manager',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 10),

              // Slogan
              Text(
                'Gérez vos contacts facilement',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 50),

              // Cercle animé pour montrer que l'app se charge
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
