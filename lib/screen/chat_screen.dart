import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verse_bot_client/components/message_bubble.dart';
import 'package:verse_bot_client/viewmodel/chat_viewmodel.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isNotEmpty) {
      _messageController.clear();
      await context.read<ChatViewModel>().sendMessage(message);
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          '성경 구절 추천',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.brown[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<ChatViewModel>().clearMessages();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 환영 메시지
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.brown[50],
            child: Text(
              '현재 상황에 맞는 성경 구절을 추천해드립니다.\n마음의 고민이나 상황을 말씀해주세요.',
              style: TextStyle(color: Colors.brown[700], fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),

          // 채팅 메시지 영역
          Expanded(
            child: Consumer<ChatViewModel>(
              builder: (context, viewModel, child) {
                return ListView.builder(
                  controller: _scrollController,
                  itemCount:
                      viewModel.messages.length + (viewModel.isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < viewModel.messages.length) {
                      return MessageBubble(message: viewModel.messages[index]);
                    } else {
                      // 로딩 인디케이터
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.auto_stories,
                                color: Colors.brown,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              '구절을 찾고 있습니다...',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),

          // 메시지 입력 영역
          Container(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 28.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.3),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: '현재 상황이나 고민을 입력해주세요.',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: BorderSide(color: Colors.brown[700]!),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 12.0,
                      ),
                    ),
                    maxLines: null,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8.0),
                Consumer<ChatViewModel>(
                  builder: (context, viewModel, child) {
                    return CircleAvatar(
                      backgroundColor: Colors.brown[700],
                      child: IconButton(
                        icon: viewModel.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send, color: Colors.white),
                        onPressed: viewModel.isLoading ? null : _sendMessage,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
