import 'dart:convert';
import 'package:http/http.dart' as http;

class OllamaService {
  final String baseUrl;

  OllamaService({String? url}) : baseUrl = url ?? 'http://localhost:11434';

  Future<bool> isAvailable() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/tags'));
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Ollama non disponible: $e');
      return false;
    }
  }

  Future<String> generateResponse(String prompt, {String model = 'llama3.2:latest'}) async {
    try {
      print('🤖 Appel Ollama: $model');

      final response = await http.post(
        Uri.parse('$baseUrl/api/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'model': model,
          'prompt': '''
          Tu es un assistant médical spécialisé en pneumologie.
          Réponds de façon précise et prudente.
          
          Question: $prompt
          
          Réponds en français.
          Sois concis et factuel.
          Mentionne toujours de consulter un professionnel de santé.
          ''',
          'stream': false,
          'options': {
            'temperature': 0.3,
            'num_predict': 300,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response']?.toString().trim() ?? 'Pas de réponse.';
      } else {
        return 'Erreur Ollama (${response.statusCode})';
      }
    } catch (e) {
      print('❌ Erreur Ollama: $e');
      return 'Impossible de contacter Ollama. Vérifiez qu\'il est lancé (http://localhost:11434).';
    }
  }

  Future<List<String>> getAvailableModels() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/tags'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final models = data['models'] as List? ?? [];
        return models.map<String>((m) => m['name'].toString()).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<String> getBestAvailableModel() async {
    final models = await getAvailableModels();

    if (models.contains('llama3.2:latest')) return 'llama3.2:latest';
    if (models.contains('llama3.2')) return 'llama3.2';
    if (models.contains('llama3:latest')) return 'llama3:latest';
    if (models.contains('llama3')) return 'llama3';
    if (models.contains('llama2:latest')) return 'llama2:latest';
    if (models.contains('llama2')) return 'llama2';

    return models.isNotEmpty ? models.first : 'llama3.2:latest';
  }
}