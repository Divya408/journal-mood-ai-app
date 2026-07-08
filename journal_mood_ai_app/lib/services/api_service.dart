import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mood_result.dart';
import 'mood_detector_service.dart';

/// Handles all communication with the Node.js backend.
/// If the backend is unreachable (no server running, no internet,
/// timeout, or bad response) this silently falls back to the local
/// on-device mood detector so the app never crashes and always
/// returns a usable result.
class ApiService {
  /// Change this to your deployed backend URL if needed.
  /// 10.0.2.2 is used for Android emulator to reach host machine's localhost.
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  static Future<MoodResult> analyzeMood(String text) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/analyze'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return MoodResult.fromJson(data);
      } else {
        return MoodDetectorService.analyze(text);
      }
    } catch (_) {
      // Backend unreachable / no internet -> local fallback.
      return MoodDetectorService.analyze(text);
    }
  }
}
