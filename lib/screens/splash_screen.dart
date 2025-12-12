import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import '../services/tflite_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Attendre 2 secondes pour l'animation
    await Future.delayed(const Duration(seconds: 2));

    // Vérifier l'état d'authentification
    final User? user = FirebaseAuth.instance.currentUser;

    // Naviguer vers l'écran approprié
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) {
          if (user != null) {
            // Utilisateur déjà connecté
            print('✅ Utilisateur connecté: ${user.email}');
            return HomeScreenUniversal(tfliteService: TFLiteService());
          } else {
            // Aucun utilisateur connecté
            print('🔒 Aucun utilisateur connecté');
            return const LoginScreen();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade900,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            const Icon(
              Icons.medical_services,
              size: 100,
              color: Colors.white,
            ),

            const SizedBox(height: 20),

            // Titre
            const Text(
              'Pneumonia Detector',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            // Sous-titre
            const Text(
              'Détection IA de pneumonie',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),

            const SizedBox(height: 40),

            // Indicateur de chargement
            const CircularProgressIndicator(
              color: Colors.white,
            ),

            const SizedBox(height: 20),

            // Message de chargement
            StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Text(
                    'Initialisation...',
                    style: TextStyle(color: Colors.white),
                  );
                }
                return const Text(
                  'Chargement de l\'application',
                  style: TextStyle(color: Colors.white),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}