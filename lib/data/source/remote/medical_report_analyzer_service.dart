import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../../../core/utils/constant/api_url.dart';

class MedicalReportAnalyzerService {
  MedicalReportAnalyzerService._();

  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<String> analyzePdf({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    if (EnvManager.groqApiKey.isEmpty) {
      throw Exception('GROQ_API_KEY is missing in .env');
    }

    if (pdfBytes.isEmpty) {
      throw Exception('Selected PDF is empty.');
    }

    try {
      final extractedText = _extractPdfText(pdfBytes);
      if (extractedText.trim().isEmpty) {
        throw Exception('Could not read any text from the selected PDF. Please upload a text-based medical report.');
      }

      final truncatedText = extractedText.length > 12000
          ? extractedText.substring(0, 12000)
          : extractedText;

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${EnvManager.groqApiKey}',
        },
        body: jsonEncode({
          'model': EnvManager.groqModel,
          'messages': [
            {
              'role': 'system',
              'content': 'You are Dr AI, a careful medical report explainer for patients. Do not give a final diagnosis. Use simple English with a little supportive Urdu where useful. Always add a safety note to consult a qualified doctor.'
            },
            {
              'role': 'user',
              'content': _prompt(fileName, truncatedText),
            }
          ],
          'temperature': 0.2,
          'max_tokens': 1200,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode >= 400) {
        final message = data is Map<String, dynamic>
            ? (data['error']?['message']?.toString() ?? response.body)
            : response.body;
        throw Exception(message);
      }

      final text = data['choices']?[0]?['message']?['content']?.toString().trim();
      if (text == null || text.isEmpty) {
        throw Exception('AI returned an empty response.');
      }

      return text;
    } catch (error, stackTrace) {
      log('medical report analyze error: $error');
      log('medical report analyze stackTrace: $stackTrace');
      throw Exception('Medical report analyzer error: $error');
    }
  }

  static String _extractPdfText(Uint8List pdfBytes) {
    final document = PdfDocument(inputBytes: pdfBytes);
    try {
      final extractor = PdfTextExtractor(document);
      return extractor.extractText();
    } finally {
      document.dispose();
    }
  }

  static String _prompt(String fileName, String reportText) {
    return """Analyze this uploaded medical report named '$fileName'.

Rules:
- Do not give a final diagnosis.
- Do not invent values that are not present.
- Clearly mention if some parts are unclear.
- Use simple patient-friendly language.
- Mention abnormal or important findings if visible.
- Keep the answer structured.

Output format:
1. Report Overview
2. Important Findings
3. Abnormal / Notable Values
4. Easy Explanation
5. What To Discuss With Your Doctor
6. Safety Note

Medical report text:
$reportText""";
  }
}
