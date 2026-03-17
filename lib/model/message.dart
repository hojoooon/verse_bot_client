import 'package:verse_bot_client/model/bible_verse.dart';

enum MessageType { user, bot }

class Message {
  final String id;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final BibleSuggestion? bibleSuggestion;

  Message({
    required this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    this.bibleSuggestion,
  });
}
