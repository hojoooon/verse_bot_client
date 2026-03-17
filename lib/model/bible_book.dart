class BibleBook {
  final int id;
  final String name;
  final String shortName;
  final int testament; // 1: 구약, 2: 신약
  final int chapters;

  BibleBook({
    required this.id,
    required this.name,
    required this.shortName,
    required this.testament,
    required this.chapters,
  });

  factory BibleBook.fromJson(Map<String, dynamic> json) {
    return BibleBook(
      id: json['id'],
      name: json['name'],
      shortName: json['short_name'],
      testament: json['testament'],
      chapters: json['chapters'],
    );
  }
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
  final String bookName;

  BibleChapter({
    required this.book,
    required this.chapter,
    required this.verses,
    required this.bookName,
  });

  int get totalVerses => verses.length;
}

class BibleSearchResult {
  final BibleVerse verse;
  final String bookName;

  BibleSearchResult({required this.verse, required this.bookName});

  String get reference => '$bookName ${verse.chapter}:${verse.verse}';
}
