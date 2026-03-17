import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verse_bot_client/screen/bible_chapter_screen.dart';
import 'package:verse_bot_client/viewmodel/bible_viewmodel.dart';

class RandomVerseDialog extends StatefulWidget {
  const RandomVerseDialog({super.key});

  @override
  State<RandomVerseDialog> createState() => _RandomVerseDialogState();
}

class _RandomVerseDialogState extends State<RandomVerseDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BibleViewModel>().loadRandomVerse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.brown[50]!, Colors.brown[100]!],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.auto_stories, color: Colors.brown[700], size: 28),
                const SizedBox(width: 12),
                Text(
                  '오늘의 말씀',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown[800],
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Consumer<BibleViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.isLoading) {
                  return const Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('말씀을 준비하고 있습니다...'),
                    ],
                  );
                }

                if (viewModel.randomVerse == null) {
                  return Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      const Text('말씀을 불러올 수 없습니다.'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          viewModel.loadRandomVerse();
                        },
                        child: const Text('다시 시도'),
                      ),
                    ],
                  );
                }

                final result = viewModel.randomVerse!;
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.brown.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            result.reference,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.brown[700],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '"${result.verse.text}"',
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              viewModel.loadRandomVerse();
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('새 말씀'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.brown[700],
                              side: BorderSide(color: Colors.brown[300]!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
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
                            icon: const Icon(Icons.visibility),
                            label: const Text('전체 보기'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.brown[700],
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
