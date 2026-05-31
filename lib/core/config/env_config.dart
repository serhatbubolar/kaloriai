import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static String get openAiKey => _require('OPENAI_API_KEY');

  static String get visionEndpoint =>
      dotenv.env['VISION_ENDPOINT'] ?? 'https://api.openai.com/v1/responses';

  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError('Env değişkeni eksik: $key');
    }
    return value;
  }
}

