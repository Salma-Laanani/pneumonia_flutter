import 'package:flutter/material.dart';
import 'package:pneumonia_detector/services/ollama_service.dart';

class OllamaChatbotScreen extends StatefulWidget {
  const OllamaChatbotScreen({super.key});

  @override
  _OllamaChatbotScreenState createState() => _OllamaChatbotScreenState();
}

class _OllamaChatbotScreenState extends State<OllamaChatbotScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final OllamaService _ollamaService = OllamaService();
  bool _isLoading = false;
  bool _ollamaAvailable = false;
  String _selectedModel = 'llama3.2:latest'; // CHANGÉ ICI
  List<String> _availableModels = [];

  @override
  void initState() {
    super.initState();
    _checkOllama();
    _addBotMessage(
        '👋 Bonjour ! Je suis votre assistant médical IA.\n\n'
            'Je peux vous informer sur :\n'
            '• Symptômes et diagnostic\n'
            '• Traitements et prévention\n'
            '• Questions générales sur la pneumonie\n\n'
            '⚠️ Ceci est une aide informative, pas un diagnostic médical.'
    );
  }

  Future<void> _checkOllama() async {
    final available = await _ollamaService.isAvailable();
    setState(() {
      _ollamaAvailable = available;
    });

    if (available) {
      final models = await _ollamaService.getAvailableModels();
      final bestModel = await _ollamaService.getBestAvailableModel(); // AJOUTÉ

      setState(() {
        _availableModels = models;
        _selectedModel = bestModel; // UTILISE LE MEILLEUR MODÈLE
      });
    }
  }

  void _addBotMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    _addUserMessage(text);
    _textController.clear();

    setState(() => _isLoading = true);

    if (!_ollamaAvailable) {
      await Future.delayed(const Duration(seconds: 1));
      _addBotMessage(_getFallbackResponse(text));
    } else {
      final response = await _ollamaService.generateResponse(text, model: _selectedModel);
      _addBotMessage(response);
    }

    setState(() => _isLoading = false);
  }

  String _getFallbackResponse(String query) {
    final q = query.toLowerCase();

    if (q.contains('symptom') || q.contains('symptôme')) {
      return 'Symptômes courants de pneumonie :\n• Fièvre et frissons\n• Toux productive\n• Essoufflement\n• Douleur thoracique\n• Fatigue importante\n\nConsultez un médecin si vous présentez ces symptômes.';
    } else if (q.contains('traitement') || q.contains('médicament')) {
      return 'Traitements possibles :\n• Antibiotiques (si bactérienne)\n• Antiviraux (si virale)\n• Repos et hydratation\n• Antipyrétiques pour la fièvre\n\nLe traitement dépend du type de pneumonie et doit être prescrit par un médecin.';
    }

    return 'Je suis actuellement en mode hors-ligne.\nPour des réponses IA complètes, installez et lancez Ollama localement.\n\nInstallation rapide :\n1. Téléchargez Ollama : https://ollama.com\n2. Installez et lancez\n3. Téléchargez un modèle : ollama pull llama3.2\n4. Revenez dans cette application';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant Médical IA'),
        backgroundColor: Colors.blue.shade900, // CORRIGÉ
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_ollamaAvailable ? Icons.cloud_done : Icons.cloud_off),
            tooltip: _ollamaAvailable ? 'Ollama connecté' : 'Ollama non disponible',
            onPressed: _checkOllama,
          ),
          if (_availableModels.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (model) {
                setState(() => _selectedModel = model);
              },
              itemBuilder: (context) {
                return _availableModels.map((model) {
                  return PopupMenuItem(
                    value: model,
                    child: Text(model),
                  );
                }).toList();
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  _selectedModel.split(':').first,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            color: _ollamaAvailable ? Colors.green.shade50 : Colors.orange.shade50, // CORRIGÉ
            child: Row(
              children: [
                Icon(
                  _ollamaAvailable ? Icons.check_circle : Icons.warning,
                  color: _ollamaAvailable ? Colors.green : Colors.orange,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _ollamaAvailable
                        ? '✅ Ollama IA connecté ($_selectedModel)'
                        : '⚠️ Mode hors-ligne (réponses pré-définies)',
                    style: TextStyle(
                      fontSize: 12,
                      color: _ollamaAvailable ? Colors.green.shade800 : Colors.orange.shade800, // CORRIGÉ
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              reverse: false,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ChatBubble(
                  message: message,
                  isUser: message.isUser,
                );
              },
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                _buildQuickSuggestion('Symptômes pneumonie ?'),
                _buildQuickSuggestion('Traitements disponibles ?'),
                _buildQuickSuggestion('Quand consulter ?'),
                _buildQuickSuggestion('Prévention ?'),
              ].map((widget) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: widget,
              )).toList(),
            ),
          ),

          if (_isLoading)
            const LinearProgressIndicator(),

          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildQuickSuggestion(String text) {
    return GestureDetector(
      onTap: () => _handleSubmitted(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: Colors.blue.shade50, // CORRIGÉ
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: Colors.blue),
        ),
        child: Text(
          text,
          style: TextStyle(color: Colors.blue.shade800), // CORRIGÉ
        ),
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade100, // CORRIGÉ
        border: Border(top: BorderSide(color: Colors.grey.shade300!)), // CORRIGÉ
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Posez votre question médicale...',
                border: InputBorder.none,
              ),
              onSubmitted: _handleSubmitted,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blue),
            onPressed: () => _handleSubmitted(_textController.text),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isUser;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser)
            CircleAvatar(
              backgroundColor: Colors.blue.shade100, // CORRIGÉ
              child: const Icon(Icons.medical_services, color: Colors.blue),
            ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: isUser ? Colors.blue.shade50 : Colors.grey.shade100, // CORRIGÉ
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.blue.shade900 : Colors.black, // CORRIGÉ
                ),
              ),
            ),
          ),
          if (isUser)
            CircleAvatar(
              backgroundColor: Colors.blue.shade900, // CORRIGÉ
              child: const Icon(Icons.person, color: Colors.white),
            ),
        ],
      ),
    );
  }
}