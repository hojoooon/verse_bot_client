import 'package:flutter/foundation.dart';
import 'package:verse_bot_client/model/message.dart';
import 'package:verse_bot_client/service/api_service.dart';

class ChatViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final List<Message> _messages = [];
  bool _isLoading = false;

  List<Message> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;

  void addUserMessage(String content) {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );

    _messages.add(message);
    notifyListeners();
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    // Add user message
    addUserMessage(content);

    // Set loading state
    _isLoading = true;
    notifyListeners();

    try {
      // Get recommendation from API
      final suggestion = await _apiService.recommendVerse(content);

      // Add bot response
      final botMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: suggestion.explanation,
        type: MessageType.bot,
        timestamp: DateTime.now(),
        bibleSuggestion: suggestion,
      );

      _messages.add(botMessage);
    } catch (e) {
      // Add error message
      final errorMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: '죄송합니다. 오류가 발생했습니다. 다시 시도해주세요.',
        type: MessageType.bot,
        timestamp: DateTime.now(),
      );

      _messages.add(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }
}
