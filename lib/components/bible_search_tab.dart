import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verse_bot_client/screen/bible_chapter_screen.dart';
import 'package:verse_bot_client/viewmodel/bible_viewmodel.dart';

class BibleSearchTab extends StatefulWidget {
  const BibleSearchTab({super.key});

  @override
  State<BibleSearchTab> createState() => _BibleSearchTabState();
}

class _BibleSearchTabState extends State<BibleSearchTab> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocus,
            decoration: InputDecoration(
              hintText: '성경 구절을 검색하세요...',
              prefixIcon: Icon(Icons.search, color: Colors.brown[600]),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context.read<BibleViewModel>().clearSearch();
                        _searchFocus.unfocus();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide(color: Colors.brown[600]!),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              setState(() {}); // suffixIcon 업데이트를 위해
              if (value.trim().isNotEmpty) {
                // 디바운싱을 위해 잠시 딜레이
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (_searchController.text == value) {
                    context.read<BibleViewModel>().searchVerses(value);
                  }
                });
              } else {
                context.read<BibleViewModel>().clearSearch();
              }
            },
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                context.read<BibleViewModel>().searchVerses(value);
              }
              _searchFocus.unfocus();
            },
          ),
        ),
        Expanded(
          child: Consumer<BibleViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.isLoading) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('검색 중...'),
                    ],
                  ),
                );
              }

              if (viewModel.searchResults.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        _searchController.text.isEmpty
                            ? '검색어를 입력하세요'
                            : '검색 결과가 없습니다',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      if (_searchController.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          '다른 키워드로 검색해보세요',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: viewModel.searchResults.length,
                itemBuilder: (context, index) {
                  final result = viewModel.searchResults[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(
                        result.reference,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.brown[700],
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          result.verse.text,
                          style: const TextStyle(fontSize: 15, height: 1.4),
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BibleChapterScreen(
                              bookId: result.verse.book,
                              chapter: result.verse.chapter,
                              highlightVerse: result.verse.verse,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
