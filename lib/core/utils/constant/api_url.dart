import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvManager {
  EnvManager._();

  static String _get(String key, String fallback) =>
      dotenv.env[key]?.trim().isNotEmpty == true ? dotenv.env[key]!.trim() : fallback;

  static String pyDrAi = _get('PY_DR_AI', 'https://example.com/api/chat');
  static String googleMapApiKey = _get('MAP_API_KEY', '');
  static String placeSuggetion = _get(
    'PLACE_SUGGESTION_BASE_URL',
    'https://nominatim.openstreetmap.org/search',
  );
  static String placeLocation = _get(
    'PLACE_LOCATION_BASE_URL',
    'https://nominatim.openstreetmap.org/search',
  );
  static String directions = _get(
    'PLACE_DIRECTIONS_BASE_URL',
    'https://router.project-osrm.org/route/v1/driving',
  );
  static String nearestHospital = _get(
    'NEAREST_HOSPITAL_BASE_URL',
    'https://overpass-api.de/api/interpreter',
  );
  static String generativeModelApiKey = _get('GENERATIVE_MODEL_API_KEY', '');
  static String generativeModelVersion = _get('GENERATIVE_MODEL_VERSION', 'gemini-1.5-flash');
  static String groqApiKey = _get('GROQ_API_KEY', '');
  static String groqModel = _get('GROQ_MODEL', 'llama-3.3-70b-versatile');
  static String medicalTips = _get('DAILY_TIPS_BASE_URL', 'https://example.com/api/medical-tips');
  static String medicalRecord = _get(
    'MEDICAL_RECORD_AND_CONCLUSION_BASE_URL',
    'https://example.com/medical-record/',
  );
  static String medicalRecordPdfBackend = _get(
    'MEDICAL_RECORD_PDF_BACKEND',
    'https://example.com/medical-record/',
  );
  static String defaultMedicalRecordID = _get('DEFAULT_MEDICAL_RECORD_ID', 'demo-record');
}
