// main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:verse_bot_client/screen/main_screen.dart';
import 'package:verse_bot_client/viewmodel/bible_viewmodel.dart';
import 'package:verse_bot_client/viewmodel/chat_viewmodel.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ChatViewModel()),
        ChangeNotifierProvider(create: (context) => BibleViewModel()),
      ],
      child: MaterialApp(
        title: '성경 구절 추천 챗봇',
        theme: ThemeData(primarySwatch: Colors.brown, fontFamily: 'NotoSans'),
        home: const MainScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
