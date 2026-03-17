import 'package:flutter/material.dart';
import 'package:verse_bot_client/model/bible_verse.dart';
import 'package:verse_bot_client/model/message.dart';
import 'package:verse_bot_client/screen/bible_chapter_screen.dart';

class MessageBubble extends StatelessWidget {
  final Message message;

  // 성경책 매핑을 static const로 선언하여 메모리 절약
  static const Map<String, int> _bookNameToId = {
    // 구약 39권
    '창세기': 1, '출애굽기': 2, '레위기': 3, '민수기': 4, '신명기': 5,
    '여호수아': 6, '사사기': 7, '룻기': 8, '사무엘상': 9, '사무엘하': 10,
    '열왕기상': 11, '열왕기하': 12, '역대상': 13, '역대하': 14, '에스라': 15,
    '느헤미야': 16, '에스더': 17, '욥기': 18, '시편': 19, '잠언': 20,
    '전도서': 21, '아가': 22, '이사야': 23, '예레미야': 24, '예레미야애가': 25,
    '에스겔': 26, '다니엘': 27, '호세아': 28, '요엘': 29, '아모스': 30,
    '오바댜': 31, '요나': 32, '미가': 33, '나훔': 34, '하박국': 35,
    '스바냐': 36, '학개': 37, '스가랴': 38, '말라기': 39,

    // 신약 27권
    '마태복음': 40, '마가복음': 41, '누가복음': 42, '요한복음': 43, '사도행전': 44,
    '로마서': 45, '고린도전서': 46, '고린도후서': 47, '갈라디아서': 48, '에베소서': 49,
    '빌립보서': 50, '골로새서': 51, '데살로니가전서': 52, '데살로니가후서': 53,
    '디모데전서': 54, '디모데후서': 55, '디도서': 56, '빌레몬서': 57, '히브리서': 58,
    '야고보서': 59, '베드로전서': 60, '베드로후서': 61, '요한일서': 62, '요한이서': 63,
    '요한삼서': 64, '유다서': 65, '요한계시록': 66,
  };

  // 파싱 결과 캐싱을 위한 static 맵
  static final Map<String, Map<String, int>?> _parseCache = {};

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.type == MessageType.user) {
      return _buildUserMessage(context);
    } else {
      return _buildBotMessage(context);
    }
  }

  Widget _buildUserMessage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: Colors.blue[500],
                borderRadius: BorderRadius.circular(18.0),
              ),
              child: Text(
                message.content,
                style: const TextStyle(color: Colors.white, fontSize: 16.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotMessage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.auto_stories, color: Colors.brown),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.bibleSuggestion != null) ...[
                    // 구절 번호 (최적화된 터치 영역)
                    _buildVerseReference(context, message.bibleSuggestion!),
                    const SizedBox(height: 12),

                    // 성경 말씀 (최적화된 터치 영역)
                    _buildVerseText(context, message.bibleSuggestion!),
                    const SizedBox(height: 12),

                    // 설명 부분
                    _buildExplanation(message.bibleSuggestion!),
                  ] else ...[
                    // 일반 텍스트 메시지
                    Text(
                      message.content,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 구절 참조 위젯 (분리하여 성능 최적화)
  Widget _buildVerseReference(
    BuildContext context,
    BibleSuggestion suggestion,
  ) {
    return InkWell(
      onTap: () => _navigateToBibleVerse(context, suggestion),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.orange[100],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.orange[200]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '1. ${suggestion.reference}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.orange[800],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.open_in_new, size: 14, color: Colors.orange[700]),
          ],
        ),
      ),
    );
  }

  // 구절 텍스트 위젯 (분리하여 성능 최적화)
  Widget _buildVerseText(BuildContext context, BibleSuggestion suggestion) {
    return InkWell(
      onTap: () => _navigateToBibleVerse(context, suggestion),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '"${suggestion.verse}"',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.menu_book, size: 16, color: Colors.brown[600]),
                const SizedBox(width: 4),
                Text(
                  '전체 보기',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.brown[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 설명 위젯 (분리하여 성능 최적화)
  Widget _buildExplanation(BibleSuggestion suggestion) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          child: Icon(
            Icons.lightbulb_outline,
            size: 16,
            color: Colors.orange[600],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            suggestion.explanation,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // 성경 구절로 이동하는 함수 (최적화된 버전)
  void _navigateToBibleVerse(BuildContext context, BibleSuggestion suggestion) {
    // 캐시된 파싱 결과 확인
    final verseInfo = _getCachedParseResult(suggestion.reference);

    if (verseInfo != null) {
      final isRangeVerse = suggestion.reference.contains('-');

      if (isRangeVerse) {
        // 범위 구절의 경우 간단한 스낵바로 안내 (액션 버튼 제거하여 성능 향상)
        _showSnackBar(
          context,
          '${suggestion.reference}의 시작 구절로 이동합니다',
          isError: false,
        );

        // 짧은 딜레이 후 이동 (사용자 경험 향상)
        Future.delayed(const Duration(milliseconds: 500), () {
          _navigateToChapter(context, verseInfo);
        });
      } else {
        // 단일 구절의 경우 바로 이동
        _navigateToChapter(context, verseInfo);
      }
    } else {
      _showSnackBar(context, '해당 구절을 찾을 수 없습니다', isError: true);
    }
  }

  // 캐시된 파싱 결과 가져오기 (성능 최적화의 핵심)
  Map<String, int>? _getCachedParseResult(String reference) {
    // 캐시에서 먼저 확인
    if (_parseCache.containsKey(reference)) {
      return _parseCache[reference];
    }

    // 캐시에 없으면 파싱 후 캐시에 저장
    final result = _parseVerseReference(reference);
    _parseCache[reference] = result;

    // 캐시 크기 제한 (메모리 절약)
    if (_parseCache.length > 100) {
      _parseCache.clear();
    }

    return result;
  }

  // 최적화된 파싱 함수 (범위 구절 지원)
  Map<String, int>? _parseVerseReference(String reference) {
    try {
      final spaceIndex = reference.indexOf(' ');
      if (spaceIndex == -1) return null;

      final bookName = reference.substring(0, spaceIndex);
      final chapterVerseSection = reference.substring(spaceIndex + 1);

      final colonIndex = chapterVerseSection.indexOf(':');
      if (colonIndex == -1) return null;

      final chapter = int.parse(chapterVerseSection.substring(0, colonIndex));
      final verseSection = chapterVerseSection.substring(colonIndex + 1);

      // 절 범위 처리 (예: "5-6" 또는 "1")
      int startVerse;
      final dashIndex = verseSection.indexOf('-');
      if (dashIndex != -1) {
        // 범위가 있는 경우 (예: "5-6")
        startVerse = int.parse(verseSection.substring(0, dashIndex));
      } else {
        // 단일 절인 경우 (예: "1")
        startVerse = int.parse(verseSection);
      }

      final bookId = _bookNameToId[bookName];
      if (bookId == null) return null;

      return {'bookId': bookId, 'chapter': chapter, 'verse': startVerse};
    } catch (e) {
      return null;
    }
  }

  // 최적화된 스낵바 함수
  void _showSnackBar(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    // 스낵바가 이미 표시 중이면 제거
    ScaffoldMessenger.of(context).removeCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red[400] : Colors.blue[600],
        duration: Duration(seconds: isError ? 2 : 1), // 에러가 아닌 경우 더 짧게
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // 최적화된 네비게이션 함수
  void _navigateToChapter(BuildContext context, Map<String, int> verseInfo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BibleChapterScreen(
          bookId: verseInfo['bookId']!,
          chapter: verseInfo['chapter']!,
          highlightVerse: verseInfo['verse']!,
        ),
        // 메모리 최적화를 위한 설정
        settings: RouteSettings(name: '/bible_chapter', arguments: verseInfo),
      ),
    );
  }
}
