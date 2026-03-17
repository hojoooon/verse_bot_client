import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verse_bot_client/components/bible_search_tab.dart';
import 'package:verse_bot_client/components/random_verse_dialog.dart';
import 'package:verse_bot_client/model/bible_book.dart';
import 'package:verse_bot_client/screen/chapter_list_screen.dart';
import 'package:verse_bot_client/viewmodel/bible_viewmodel.dart';

class BibleReaderScreen extends StatefulWidget {
  const BibleReaderScreen({super.key});

  @override
  State<BibleReaderScreen> createState() => _BibleReaderScreenState();
}

class _BibleReaderScreenState extends State<BibleReaderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BibleViewModel>().loadBooks();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          '성경 읽기',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.brown[700],
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: '구약', icon: Icon(Icons.library_books, size: 20)),
            Tab(text: '신약', icon: Icon(Icons.book, size: 20)),
            Tab(text: '검색', icon: Icon(Icons.search, size: 20)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle, color: Colors.white),
            onPressed: () {
              _showRandomVerse(context);
            },
            tooltip: '오늘의 말씀',
          ),
        ],
      ),
      body: Consumer<BibleViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.allBooks.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('성경 데이터를 불러오는 중...'),
                ],
              ),
            );
          }

          if (viewModel.error.isNotEmpty) {
            return _buildErrorWidget(viewModel);
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildBooksList(viewModel.oldTestamentBooks),
              _buildBooksList(viewModel.newTestamentBooks),
              const BibleSearchTab(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorWidget(BibleViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              '데이터를 불러오는 중 오류가 발생했습니다.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              viewModel.error,
              style: TextStyle(fontSize: 12, color: Colors.red[400]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                viewModel.clearError();
                viewModel.loadBooks();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시도'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown[700],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBooksList(List<BibleBook> books) {
    if (books.isEmpty) {
      return const Center(child: Text('책 목록이 없습니다.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: books.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final book = books[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.brown[300]!, Colors.brown[500]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.brown.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                book.shortName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          title: Text(
            book.name,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          subtitle: Text(
            '${book.chapters}장',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.grey[400],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChapterListScreen(book: book),
              ),
            );
          },
        );
      },
    );
  }

  void _showRandomVerse(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const RandomVerseDialog(),
    );
  }
}
