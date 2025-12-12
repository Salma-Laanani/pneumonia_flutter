import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pneumonia_detector/services/image_service.dart';
import 'package:pneumonia_detector/services/tflite_service.dart';
import 'package:pneumonia_detector/screens/ollama_chatbot_screen.dart';

class HomeScreenUniversal extends StatefulWidget {
  final TFLiteService tfliteService;

  const HomeScreenUniversal({super.key, required this.tfliteService});

  @override
  _HomeScreenUniversalState createState() => _HomeScreenUniversalState();
}

class _HomeScreenUniversalState extends State<HomeScreenUniversal> {
  ImageData? _selectedImage;
  bool _isLoading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = _auth.currentUser;
  }

  Future<void> _pickAndAnalyze() async {
    setState(() => _isLoading = true);

    try {
      final imageData = await ImageService.pickImage();

      setState(() {
        _selectedImage = imageData;
      });

      final result = await widget.tfliteService.classifyImage(imageData.input);
      _showResult(result);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showResult(Map<String, dynamic> result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Résultat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Diagnostic: ${result['label']}'),
            Text('Confiance: ${result['confidence']}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de déconnexion: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pneumonia Detector'),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        actions: [
          // Avatar utilisateur avec menu déroulant
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _signOut();
              } else if (value == 'profile') {
                _showProfileDialog();
              }
            },
            itemBuilder: (context) => [
              // Info utilisateur
              PopupMenuItem(
                value: 'profile',
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentUser?.displayName ?? 'Utilisateur',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentUser?.email ?? 'Invité',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              // Option déconnexion
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Déconnexion', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: _currentUser?.photoURL != null
                    ? CircleAvatar(
                  backgroundImage: NetworkImage(_currentUser!.photoURL!),
                  radius: 16,
                )
                    : Icon(
                  _currentUser != null
                      ? Icons.person
                      : Icons.person_outline,
                  color: Colors.blue.shade900,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Message de bienvenue
            if (_currentUser != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  'Bonjour, ${_currentUser!.displayName ?? _currentUser!.email?.split('@').first ?? 'Utilisateur'} !',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            // Section image
            if (_selectedImage != null)
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue.shade700, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _selectedImage!.widget,
              )
            else
              const Icon(
                Icons.medical_services,
                size: 100,
                color: Colors.grey,
              ),

            const SizedBox(height: 30),

            // Bouton principal - Analyse d'image
            ElevatedButton(
              onPressed: _isLoading ? null : _pickAndAnalyze,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text(
                'CHOISIR UNE IMAGE',
                style: TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 20),

            // Bouton chatbot
            ElevatedButton.icon(
              icon: const Icon(Icons.smart_toy),
              label: const Text('ASSISTANT MÉDICAL IA'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OllamaChatbotScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                backgroundColor: Colors.purple.shade700,
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 10),
            const Text(
              'Chatbot IA local (nécessite Ollama)',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 20),

            if (_isLoading)
              const Text(
                'Analyse en cours...',
                style: TextStyle(color: Colors.grey),
              ),

            // Section informations
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info, size: 16, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Fonctionnalités disponibles:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Analyse d\'images radiologiques\n• Assistant médical IA\n• Réponses hors-ligne disponibles\n• Compte: ${_currentUser != null ? 'Connecté' : 'Invité'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil utilisateur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_currentUser?.photoURL != null)
              Center(
                child: CircleAvatar(
                  backgroundImage: NetworkImage(_currentUser!.photoURL!),
                  radius: 40,
                ),
              ),
            const SizedBox(height: 16),
            Text('Nom: ${_currentUser?.displayName ?? 'Non défini'}'),
            const SizedBox(height: 8),
            Text('Email: ${_currentUser?.email ?? 'Non défini'}'),
            const SizedBox(height: 8),
            Text('UID: ${_currentUser?.uid.substring(0, 10)}...'),
            const SizedBox(height: 8),
            Text(
              'Créé le: ${_currentUser?.metadata.creationTime?.toLocal().toString().split(' ')[0] ?? 'Inconnu'}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}