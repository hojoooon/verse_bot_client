import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verse_bot_client/viewmodel/bible_viewmodel.dart';

class BibleChapterScreen extends StatefulWidget {
  final int bookId;
  final int chapter;
  final int? highlightVerse;

  const BibleChapterScreen({
    super.key,
    required this.bookId,
    required this.chapter,
    this.highlightVerse,
  });

  @override
  State<BibleChapterScreen> createState() => _BibleChapterScreenState();
}

class _BibleChapterScreenState extends State<BibleChapterScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BibleViewModel>().loadChapter(widget.bookId, widget.chapter);

      // 하이라이트된 구절로 스크롤
      if (widget.highlightVerse != null) {
        _scrollToVerse(widget.highlightVerse!);
      }
    });
  }

  void _scrollToVerse(int verseNumber) {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_scrollController.hasClients) {
        final double offset = (verseNumber - 1) * 80.0; // 예상 높이
        _scrollController.animateTo(
          offset,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Consumer<BibleViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.currentChapter != null) {
              return Text(
                '${viewModel.currentChapter!.bookName} ${widget.chapter}장',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              );
            }
            return const Text('로딩 중...');
          },
        ),
        backgroundColor: Colors.brown[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields),
            onPressed: () {
              _showTextSizeDialog(context);
            },
            tooltip: '글자 크기',
          ),
        ],
      ),
      body: Consumer<BibleViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('장을 불러오는 중...'),
                ],
              ),
            );
          }

          if (viewModel.error.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text(
                      '장을 불러올 수 없습니다.',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      viewModel.error,
                      style: TextStyle(fontSize: 12, color: Colors.red[400]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        viewModel.clearError();
                        viewModel.loadChapter(widget.bookId, widget.chapter);
                      },
                      child: const Text('다시 시도'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (viewModel.currentChapter == null) {
            return const Center(child: Text('장 정보가 없습니다.'));
          }

          return Column(
            children: [
              // 장 정보 헤더
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.brown[50],
                  border: Border(bottom: BorderSide(color: Colors.brown[200]!)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.menu_book, color: Colors.brown[600], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${viewModel.currentChapter!.bookName} ${widget.chapter}장',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown[800],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '총 ${viewModel.currentChapter!.totalVerses}절',
                      style: TextStyle(fontSize: 14, color: Colors.brown[600]),
                    ),
                  ],
                ),
              ),

              // 구절 목록
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: viewModel.currentChapter!.verses.length,
                  itemBuilder: (context, index) {
                    final verse = viewModel.currentChapter!.verses[index];
                    final isHighlighted = widget.highlightVerse == verse.verse;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isHighlighted
                            ? Colors.yellow[100]
                            : Colors.white,
                        border: isHighlighted
                            ? Border.all(color: Colors.orange[300]!, width: 2)
                            : Border.all(color: Colors.grey[200]!),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isHighlighted
                            ? [
                                BoxShadow(
                                  color: Colors.orange.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.1),
                                  blurRadius: 3,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isHighlighted
                                    ? [Colors.orange[300]!, Colors.orange[500]!]
                                    : [Colors.brown[200]!, Colors.brown[400]!],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      (isHighlighted
                                              ? Colors.orange
                                              : Colors.brown)
                                          .withValues(alpha: 0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                '${verse.verse}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              verse.text,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.6,
                                color: Colors.black87,
                                fontWeight: isHighlighted
                                    ? FontWeight.w500
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),

      // 하단 네비게이션 버튼
      bottomNavigationBar: Consumer<BibleViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.currentChapter == null) return const SizedBox.shrink();

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.chapter > 1
                        ? () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BibleChapterScreen(
                                  bookId: widget.bookId,
                                  chapter: widget.chapter - 1,
                                ),
                              ),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.arrow_back),
                    label: Text('${widget.chapter - 1}장'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown[600],
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final book = await context
                          .read<BibleViewModel>()
                          .bibleService
                          .getBook(widget.bookId);
                      if (book != null && widget.chapter < book.chapters) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BibleChapterScreen(
                              bookId: widget.bookId,
                              chapter: widget.chapter + 1,
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: Text('${widget.chapter + 1}장'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showTextSizeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('글자 크기 설정'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('작게'),
                leading: Radio<int>(
                  value: 14,
                  groupValue: 16, // 기본값
                  onChanged: (value) {
                    Navigator.pop(context);
                    // 글자 크기 변경 로직
                  },
                ),
              ),
              ListTile(
                title: const Text('보통'),
                leading: Radio<int>(
                  value: 16,
                  groupValue: 16,
                  onChanged: (value) {
                    Navigator.pop(context);
                  },
                ),
              ),
              ListTile(
                title: const Text('크게'),
                leading: Radio<int>(
                  value: 18,
                  groupValue: 16,
                  onChanged: (value) {
                    Navigator.pop(context);
                    // 글자 크기 변경 로직
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
