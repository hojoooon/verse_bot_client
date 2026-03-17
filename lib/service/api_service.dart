import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:verse_bot_client/model/bible_verse.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000'; // 실제 서버 URL로 변경

  Future<BibleSuggestion> recommendVerse(String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/recommend_verse'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': message}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return BibleSuggestion.fromJson(data['result']);
      } else {
        throw Exception('Failed to get recommendation');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
