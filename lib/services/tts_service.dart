// Simulation de Text-to-Speech
class TTSService {

  Future<void> init() async {
    print('TTS Service initialized (simulation)');
  }

  Future<void> speak(String text) async {
    print('🔊 Speaking (simulation): $text');
    // Simulation - pas de son réel
  }

  Future<void> stop() async {
    print('TTS stopped (simulation)');
  }

  void dispose() {
    print('TTS disposed');
  }
}