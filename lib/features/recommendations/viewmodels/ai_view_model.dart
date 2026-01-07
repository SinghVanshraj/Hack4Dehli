import 'package:flutter/material.dart';
import 'package:hack4delhi/core/services/firebase_service.dart';
import 'package:hack4delhi/features/dashboard/models/aqi_model.dart';
import 'package:firebase_ai/firebase_ai.dart';

class GeminiAIViewModel extends ChangeNotifier {
  final List<Map<String, String>> _messages = [];
  List<Map<String, String>> get messages => _messages;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void addUserMessage(String message) {
    _messages.add({'role': 'user', 'message': message});
    notifyListeners();
  }

  Future<void> getAIRecommendations({
    required AqiModel aqiData,
    required String location,
    String? userMessage,
    String? userName,
    String? userAge,
    String? userCategory,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final prompt = _buildPrompt(
        aqiData: aqiData,
        location: location,
        userMessage: userMessage,
        userName: userName,
        userAge: userAge,
        userCategory: userCategory,
      );

      final response = await FirebaseService.ai.generateContent([
        Content.text(prompt)
      ]);

      final aiResponse = response.text ?? 'Sorry, I could not generate a response.';

      _messages.add({'role': 'ai', 'message': aiResponse});
    } catch (e) {
      debugPrint('Gemini API Error: $e');
      _messages.add({
        'role': 'ai',
        'message': 'Sorry, I encountered an error: ${e.toString()}. Please check if Firebase Gemini AI is enabled in your Firebase Console.'
      });
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _buildPrompt({
    required AqiModel aqiData,
    required String location,
    String? userMessage,
    String? userName,
    String? userAge,
    String? userCategory,
  }) {
    final userContext = userName != null
        ? 'User Profile: $userName, Age: $userAge years, Category: $userCategory\n'
        : '';

    final baseContext = '''
You are an expert air quality advisor in Delhi, India. Provide personalized, actionable recommendations based on current air pollution data.

$userContext
Current Location: $location
Air Quality Data:
- AQI: ${aqiData.aqi}
- PM2.5: ${aqiData.pm_25} µg/m³
- PM10: ${aqiData.pm_10} µg/m³
- NO2: ${aqiData.no2} ppb
- SO2: ${aqiData.so2} ppb
- CO: ${aqiData.co} ppm

AQI Levels:
- 0-50: Good
- 51-100: Moderate  
- 101-150: Unhealthy for Sensitive Groups
- 151-200: Unhealthy
- 201-300: Very Unhealthy
- 301+: Hazardous
''';

    if (userMessage != null && userMessage.isNotEmpty) {
      return '''
$baseContext

User Question: $userMessage

Provide a clear, concise answer specific to their question, considering the current air quality and their profile. Keep it under 200 words. Use emojis where appropriate.
''';
    } else {
      return '''
$baseContext

Task: Provide comprehensive air quality recommendations based on the current AQI level.

Include:
1. 🏥 Health risk assessment for the current AQI level
2. 🏃 Outdoor activity recommendations (exercise, sports, etc.)
3. 😷 Protective measures needed (masks, air purifiers, etc.)
4. 👶 Special precautions for vulnerable groups (children, elderly, those with respiratory issues)
5. 🏠 Indoor air quality tips (windows, ventilation, etc.)

Format your response with clear sections using emojis. Keep it informative but concise (under 300 words). Be specific to the current AQI level of ${aqiData.aqi}.
''';
    }
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }
}