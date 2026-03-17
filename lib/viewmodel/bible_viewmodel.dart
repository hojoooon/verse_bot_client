import 'package:flutter/foundation.dart';
import 'package:verse_bot_client/model/bible_book.dart';
import 'package:verse_bot_client/service/bible_service.dart';

class BibleViewModel extends ChangeNotifier {
  final BibleService bibleService = BibleService();

  List<BibleBook> _allBooks = [];
  List<BibleBook> _oldTestamentBooks = [];
  List<BibleBook> _newTestamentBooks = [];
  BibleChapter? _currentChapter;
  List<BibleSearchResult> _searchResults = [];
  BibleSearchResult? _randomVerse;

  bool _isLoading = false;
  String _error = '';

  // Getters
  List<BibleBook> get allBooks => _allBooks;
  List<BibleBook> get oldTestamentBooks => _oldTestamentBooks;
  List<BibleBook> get newTestamentBooks => _newTestamentBooks;
  BibleChapter? get currentChapter => _currentChapter;
  List<BibleSearchResult> get searchResults => _searchResults;
  BibleSearchResult? get randomVerse => _randomVerse;
  bool get isLoading => _isLoading;
  String get error => _error;

  // 성경책 목록 로드
  Future<void> loadBooks() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _allBooks = await bibleService.getBibleBooks();
      _oldTestamentBooks = await bibleService.getOldTestamentBooks();
      _newTestamentBooks = await bibleService.getNewTestamentBooks();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 특정 장 로드
  Future<void> loadChapter(int bookId, int chapter) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _currentChapter = await bibleService.getChapter(bookId, chapter);
    } catch (e) {
      _error = e.toString();
      _currentChapter = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 성경 검색
  Future<void> searchVerses(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _searchResults = await bibleService.searchVerses(query);
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 랜덤 구절 로드
  Future<void> loadRandomVerse() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _randomVerse = await bibleService.getRandomVerse();
    } catch (e) {
      _error = e.toString();
      _randomVerse = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 검색 결과 초기화
  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  // 에러 초기화
  void clearError() {
    _error = '';
    notifyListeners();
  }
}
