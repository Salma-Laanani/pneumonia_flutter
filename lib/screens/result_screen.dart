import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';  // Pour Clipboard
import '../services/openai_service.dart';
import '../services/tts_service.dart';

class ResultScreen extends StatefulWidget {
  final File image;
  final Map<String, dynamic> result;
  final TTSService ttsService;

  const ResultScreen({
    super.key,
    required this.image,
    required this.result,
    required this.ttsService,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final OpenAIService _openaiService = OpenAIService();
  final TextEditingController _questionController = TextEditingController();
  String? _aiResponse;
  bool _isAskingAI = false;
  bool _isSpeaking = false;

  @override
  Widget build(BuildContext context) {
    final className = widget.result['class'] ?? 'Unknown';
    final confidence = (widget.result['confidence'] as double? ?? 0.0) * 100;
    final isNormal = className.toLowerCase().contains('normal');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_aiResponse != null)
            IconButton(
              icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
              onPressed: () {
                if (_isSpeaking) {
                  widget.ttsService.stop();
                  setState(() => _isSpeaking = false);
                } else {
                  widget.ttsService.speak(_aiResponse!);
                  setState(() => _isSpeaking = true);
                }
              },
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNormal
                ? [const Color(0xFF4CAF50), const Color(0xFF81C784)]
                : [const Color(0xFFF44336), const Color(0xFFEF9A9A)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Display
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.file(
                    widget.image,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Result Card
              Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'RESULT',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isNormal ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Diagnosis:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            className.toUpperCase(),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: isNormal ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Confidence:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${confidence.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // AI Doctor Section
              Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.medical_services, color: Colors.blue),
                          SizedBox(width: 10),
                          Text(
                            'Ask the AI Doctor',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _questionController,
                        decoration: InputDecoration(
                          hintText: 'Ask anything about your condition...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: _askAI,
                          ),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 15),
                      if (_isAskingAI)
                        const Center(
                          child: CircularProgressIndicator(),
                        ),
                      if (_aiResponse != null) ...[
                        const SizedBox(height: 20),
                        const Text(
                          'Doctor\'s Response:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(_aiResponse!),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
                              label: Text(_isSpeaking ? 'Stop' : 'Listen'),
                              onPressed: () {
                                if (_isSpeaking) {
                                  widget.ttsService.stop();
                                  setState(() => _isSpeaking = false);
                                } else {
                                  widget.ttsService.speak(_aiResponse!);
                                  setState(() => _isSpeaking = true);
                                }
                              },
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.copy),
                              label: const Text('Copy'),
                              onPressed: () {
                                // Utilisez ClipboardData de Flutter directement
                                Clipboard.setData(ClipboardData(text: _aiResponse!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Copied to clipboard'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Warning
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orange),
                ),
                child: const Text(
                  '⚠️ This system does NOT replace a real medical diagnosis. Please consult a healthcare professional for proper diagnosis and treatment.',
                  style: TextStyle(
                    color: Colors.orange,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              ElevatedButton.icon(
                icon: const Icon(Icons.replay),
                label: const Text('Analyze Another Image'),
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _askAI() async {
    if (_questionController.text.trim().isEmpty) return;

    setState(() {
      _isAskingAI = true;
      _aiResponse = null;
    });

    try {
      final response = await _openaiService.getMedicalAdvice(
        widget.result['class'],
        _questionController.text,
      );

      setState(() {
        _aiResponse = response;
        _isAskingAI = false;
      });
    } catch (e) {
      setState(() {
        _aiResponse = 'Error: $e\n\nPlease check your OpenAI API key in .env file.';
        _isAskingAI = false;
      });
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    widget.ttsService.stop();
    super.dispose();
  }
}