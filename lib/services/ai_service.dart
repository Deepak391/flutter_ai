import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:new_ai_app/models/message_model.dart';

class AIService {
  static const String apiKey = 'Api_key';
  static const String geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  Future<String> getAIResponse(String message, List<Message> history) async {
    try {
      if (apiKey != 'Api_key') {
        return await _getGeminiResponse(message, history);
      }

      return 'AI provider not configured';
    } catch (e) {
      return 'Sorry, I encountered an error: ${e.toString()}';
    }
  }

  Future<String> _getGeminiResponse(
    String message,
    List<Message> history,
  ) async {
    try {
      String context = history
          .take(5)
          .map((msg) {
            return '${msg.isUser ? "User" : "AI"}: ${msg.text}';
          })
          .join('\n');

      String fullPrompt = context.isNotEmpty
          ? '$context\nUser: $message\nAI:'
          : message;

      final response = await http.post(
        Uri.parse('$geminiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': fullPrompt},
              ],
            },
          ],
          'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 500},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'].trim();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(
          'Gemini API error: ${error['error']['message'] ?? response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Gemini error: $e');
    }
  }
}
