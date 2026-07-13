// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、ゲーム画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'game/game_screen.dart';

void main() {
  runApp(const Puzzle15App());
}

class Puzzle15App extends StatelessWidget {
  const Puzzle15App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '15パズル',
      debugShowCheckedModeBanner: false, // 右上のDEBUG帯を消す
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: const GameScreen(),
    );
  }
}
