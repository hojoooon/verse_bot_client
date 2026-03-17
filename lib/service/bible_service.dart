import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:verse_bot_client/model/bible_book.dart';

class BibleService {
  Map<String, dynamic>? _bibleData;
  List<BibleBook>? _books;
  List<BibleVerse>? _verses;

  // 성경 데이터 로드 (한 번만 실행)
  Future<void> _loadBibleData() async {
    if (_bibleData != null) return;

    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data/korean_bible.json',
      );
      _bibleData = jsonDecode(jsonString);

      // 성경책 목록 파싱
      _books = (_bibleData!['books'] as List)
          .map((book) => BibleBook.fromJson(book))
          .toList();

      // 모든 구절 파싱
      _verses = (_bibleData!['verses'] as List)
          .map((verse) => BibleVerse.fromJson(verse))
          .toList();
    } catch (e) {
      throw Exception('Failed to load bible data: $e');
    }
  }

  // 성경책 목록 조회
  Future<List<BibleBook>> getBibleBooks() async {
    await _loadBibleData();
    return List.from(_books!);
  }

  // 구약 성경책만 조회
  Future<List<BibleBook>> getOldTestamentBooks() async {
    await _loadBibleData();
    return _books!.where((book) => book.testament == 1).toList();
  }

  // 신약 성경책만 조회
  Future<List<BibleBook>> getNewTestamentBooks() async {
    await _loadBibleData();
    return _books!.where((book) => book.testament == 2).toList();
  }

  // 특정 책의 정보 조회
  Future<BibleBook?> getBook(int bookId) async {
    await _loadBibleData();
    try {
      return _books!.firstWhere((book) => book.id == bookId);
    } catch (e) {
      return null;
    }
  }

  // 특정 장의 모든 구절 조회
  Future<BibleChapter> getChapter(int bookId, int chapter) async {
    await _loadBibleData();

    final book = await getBook(bookId);
    if (book == null) {
      throw Exception('Book not found: $bookId');
    }

    final chapterVerses = _verses!
        .where((verse) => verse.book == bookId && verse.chapter == chapter)
        .toList();

    if (chapterVerses.isEmpty) {
      throw Exception('Chapter not found: ${book.name} $chapter');
    }

    // 절 번호순으로 정렬
    chapterVerses.sort((a, b) => a.verse.compareTo(b.verse));

    return BibleChapter(
      book: bookId,
      chapter: chapter,
      verses: chapterVerses,
      bookName: book.name,
    );
  }

  // 특정 구절 조회
  Future<BibleVerse?> getVerse(int bookId, int chapter, int verse) async {
    await _loadBibleData();

    try {
      return _verses!.firstWhere(
        (v) => v.book == bookId && v.chapter == chapter && v.verse == verse,
      );
    } catch (e) {
      return null;
    }
  }

  // 성경 전체 검색
  Future<List<BibleSearchResult>> searchVerses(String query) async {
    if (query.trim().isEmpty) return [];

    await _loadBibleData();

    final results = <BibleSearchResult>[];
    final searchQuery = query.toLowerCase();

    for (final verse in _verses!) {
      if (verse.text.toLowerCase().contains(searchQuery)) {
        final book = await getBook(verse.book);
        if (book != null) {
          results.add(BibleSearchResult(verse: verse, bookName: book.name));
        }
      }
    }

    // 최대 100개 결과만 반환
    return results.take(100).toList();
  }

  // 특정 책에서 검색
  Future<List<BibleSearchResult>> searchInBook(int bookId, String query) async {
    if (query.trim().isEmpty) return [];

    await _loadBibleData();

    final book = await getBook(bookId);
    if (book == null) return [];

    final results = <BibleSearchResult>[];
    final searchQuery = query.toLowerCase();

    final bookVerses = _verses!.where((verse) => verse.book == bookId);

    for (final verse in bookVerses) {
      if (verse.text.toLowerCase().contains(searchQuery)) {
        results.add(BibleSearchResult(verse: verse, bookName: book.name));
      }
    }

    return results;
  }

  // 랜덤 구절 조회
  Future<BibleSearchResult> getRandomVerse() async {
    await _loadBibleData();

    final randomIndex = DateTime.now().millisecondsSinceEpoch % _verses!.length;
    final randomVerse = _verses![randomIndex];

    final book = await getBook(randomVerse.book);

    return BibleSearchResult(
      verse: randomVerse,
      bookName: book?.name ?? '알 수 없음',
    );
  }

  // 책의 총 장 수 조회
  Future<int> getBookChapterCount(int bookId) async {
    final book = await getBook(bookId);
    return book?.chapters ?? 0;
  }

  // 특정 장의 총 절 수 조회
  Future<int> getChapterVerseCount(int bookId, int chapter) async {
    await _loadBibleData();

    return _verses!
        .where((verse) => verse.book == bookId && verse.chapter == chapter)
        .length;
  }
}
