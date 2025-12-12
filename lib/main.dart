import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/splash_screen.dart';

// Configuration Firebase Web
const firebaseConfig = {
  'apiKey': "AIzaSyANyqceWDmoOLFXNs7CbaaBkZjzqEva0B8",
  'authDomain': "pneumonia-a2a15.firebaseapp.com",
  'projectId': "pneumonia-a2a15",
  'storageBucket': "pneumonia-a2a15.firebasestorage.app",
  'messagingSenderId': "851857248392",
  'appId': "1:851857248392:web:df3e5c574309337b4fcf3d",
  'measurementId': "G-MDGM7036VX"
};

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialisation Firebase pour Web
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: firebaseConfig['apiKey']!,
        appId: firebaseConfig['appId']!,
        messagingSenderId: firebaseConfig['messagingSenderId']!,
        projectId: firebaseConfig['projectId']!,
        authDomain: firebaseConfig['authDomain']!,
        storageBucket: firebaseConfig['storageBucket']!,
      ),
    );
    print('✅ Firebase initialisé avec succès');
  } catch (e) {
    print('⚠️ Firebase non disponible: $e');
    print('⚠️ L\'application continuera sans authentification');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pneumonia Detector',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}