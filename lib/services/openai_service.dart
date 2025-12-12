// openai_service.dart - Version simulation complète
class OpenAIService {

  Future<String> getMedicalAdvice(String diagnosis, String question) async {
    // Simulation d'attente réseau
    await Future.delayed(const Duration(seconds: 2));

    return """
🧑‍⚕️ AI Doctor Response (Simulation)

**Diagnosis from AI:** $diagnosis
**Your Question:** "$question"

**Simulated Medical Advice:**
1. This app is currently in demonstration mode
2. All responses are simulated for testing purposes
3. For real medical advice, please consult a healthcare professional
4. The AI model would analyze: symptoms, risk factors, and medical history

**What would a real AI doctor say:**
- Review the chest X-ray with a radiologist
- Consider additional tests if symptoms persist
- Monitor for fever, cough, or breathing difficulties
- Follow up in 24-48 hours if condition worsens

**Disclaimer:** This is NOT real medical advice. Always consult with a licensed healthcare provider for proper diagnosis and treatment.

*To enable real AI responses, add your OpenAI API key in the .env file.*
""";
  }
}