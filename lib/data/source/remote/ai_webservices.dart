import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

import '../../../core/utils/constant/api_url.dart';

class GenerativeAiWebService {
  GenerativeAiWebService._();

  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<String?> postData({required List<Map<String, String>> messages}) async {
    if (EnvManager.groqApiKey.isEmpty) {
      throw Exception('GROQ_API_KEY is missing in .env');
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${EnvManager.groqApiKey}',
        },
        body: jsonEncode({
          'model': EnvManager.groqModel,
          'messages': messages,
          'temperature': 0.4,
          'max_tokens': 1000,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode >= 400) {
        final message = data is Map<String, dynamic>
            ? (data['error']?['message']?.toString() ?? response.body)
            : response.body;
        throw Exception(message);
      }

      final cleanResponse = data['choices']?[0]?['message']?['content']?.toString().trim();
      if (cleanResponse == null || cleanResponse.isEmpty) {
        throw Exception('Empty response from Groq API');
      }

      log('Groq response: $cleanResponse');
      return cleanResponse;
    } catch (err) {
      log(err.toString());
      rethrow;
    }
  }
}
