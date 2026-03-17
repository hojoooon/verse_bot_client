class BibleSuggestion {
  final String bookName;
  final String chapter;
  final String section;
  final String verse;
  final String explanation;

  BibleSuggestion({
    required this.bookName,
    required this.chapter,
    required this.section,
    required this.verse,
    required this.explanation,
  });

  factory BibleSuggestion.fromJson(Map<String, dynamic> json) {
    return BibleSuggestion(
      bookName: json['book_name'] ?? '',
      chapter: json['chapter'] ?? '',
      section: json['section'] ?? '',
      verse: json['verse'] ?? '',
      explanation: json['explanation'] ?? '',
    );
  }

  String get reference => '$bookName $chapter:$section';
}

class BibleVerse {
  final int book;
  final int chapter;
  final int verse;
  final String text;

  BibleVerse({
    required this.book,
    required this.chapter,
    required this.verse,
    required this.text,
  });

  factory BibleVerse.fromJson(Map<String, dynamic> json) {
    return BibleVerse(
      book: json['book'],
      chapter: json['chapter'],
      verse: json['verse'],
      text: json['text'],
    );
  }
}

class BibleChapter {
  final int book;
  final int chapter;
  final List<BibleVerse> verses;

  BibleChapter({
    required this.book,
    required this.chapter,
    required this.verses,
  });
}
