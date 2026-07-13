// =============================================================
// game_screen.dart
// 15パズルの本体。画面表示と進行（ready→playing→cleared）を
// ひとつの State でまとめて管理します。
//
// ・盤面は長さ16の整数リスト（puzzle_logic.dart 参照）
// ・タイルは Stack + AnimatedPositioned で配置し、
//   盤面が変わるとスルッとスライドして動きます
// =============================================================

import 'dart:async';

import 'package:flutter/material.dart';

import 'models.dart';
import 'puzzle_logic.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // 現在の盤面（最初は完成形を入れておく）
  List<int> _board = solvedBoard();
  GameState _state = GameState.ready;

  int _moves = 0; // 手数
  int _seconds = 0; // 経過秒数
  Timer? _timer; // 1秒ごとに時間を進めるタイマー

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // -----------------------------------------------------------
  // タイマー（経過時間）
  // -----------------------------------------------------------
  void _startTimer() {
    _timer?.cancel();
    _seconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  void _stopTimer() => _timer?.cancel();

  // 秒数を「m:ss」形式の文字列にする
  String get _timeText {
    final m = _seconds ~/ 60;
    final s = _seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  // -----------------------------------------------------------
  // ゲーム開始・シャッフル
  // -----------------------------------------------------------
  void _startGame() {
    setState(() {
      _board = shuffledBoard();
      _moves = 0;
      _state = GameState.playing;
    });
    _startTimer();
  }

  // プレイ中にもう一度混ぜ直す
  void _reshuffle() {
    setState(() {
      _board = shuffledBoard();
      _moves = 0;
      _state = GameState.playing;
    });
    _startTimer();
  }

  // -----------------------------------------------------------
  // タイルをタップしたとき
  // -----------------------------------------------------------
  void _onTapTile(int value) {
    if (_state != GameState.playing) return;

    final index = _board.indexOf(value);
    if (!canMove(_board, index)) return; // 空きの隣でなければ何もしない

    setState(() {
      _board = moveTile(_board, index);
      _moves++;
    });

    // 完成したらクリア
    if (isSolved(_board)) {
      _stopTimer();
      setState(() => _state = GameState.cleared);
    }
  }

  // ===========================================================
  // 画面の組み立て
  // ===========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF20232A),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                Expanded(child: Center(child: _buildBoardArea())),
                _buildFooter(),
              ],
            ),
            if (_state == GameState.ready) _buildStartOverlay(),
            if (_state == GameState.cleared) _buildClearOverlay(),
          ],
        ),
      ),
    );
  }

  // 上部：手数と時間の表示
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _infoChip(Icons.touch_app, '手数', '$_moves'),
          const Text(
            '15パズル',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          _infoChip(Icons.timer, '時間', _timeText),
        ],
      ),
    );
  }

  // 手数・時間の小さな表示パネル
  Widget _infoChip(IconData icon, String label, String value) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.amber, size: 16),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 盤面エリア。正方形になるように幅と高さの小さい方に合わせる。
  Widget _buildBoardArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 画面に収まる正方形の一辺（余白を少し残す）
        final side = (constraints.maxWidth < constraints.maxHeight
                ? constraints.maxWidth
                : constraints.maxHeight) -
            24;
        return _buildBoard(side);
      },
    );
  }

  // 盤面そのもの（タイルを並べる）
  Widget _buildBoard(double boardPixel) {
    final tile = boardPixel / boardSize; // 1マスの大きさ

    return Container(
      width: boardPixel,
      height: boardPixel,
      decoration: BoxDecoration(
        color: const Color(0xFF2C313A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // 1〜15のタイルを、それぞれの位置へアニメーションで配置
          for (int value = 1; value < tileCount; value++)
            _buildTile(value, tile),
        ],
      ),
    );
  }

  // タイル1枚（value の現在位置へスライドする）
  Widget _buildTile(int value, double tile) {
    final index = _board.indexOf(value);
    final row = index ~/ boardSize;
    final col = index % boardSize;

    return AnimatedPositioned(
      // key で「同じタイル」と認識させ、位置変化をアニメーションさせる
      key: ValueKey(value),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      left: col * tile,
      top: row * tile,
      width: tile,
      height: tile,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: GestureDetector(
          onTap: () => _onTapTile(value),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFB74D), Color(0xFFF57C00)],
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black38, blurRadius: 3, offset: Offset(1, 2)),
              ],
            ),
            child: Center(
              child: Text(
                '$value',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: tile * 0.4,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 下部：シャッフルボタン（プレイ中のみ操作可）
  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ElevatedButton.icon(
        onPressed: _state == GameState.playing ? _reshuffle : null,
        icon: const Icon(Icons.shuffle),
        label: const Text('シャッフル'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // -----------------------------------------------------------
  // オーバーレイ（開始前 / クリア）
  // -----------------------------------------------------------
  Widget _buildStartOverlay() {
    return _overlayBox(
      title: '🧩 15パズル',
      lines: const [
        '1〜15の数字を順番に並べよう',
        'タイルをタップして空きマスへスライド',
      ],
      buttonLabel: 'Start Game',
      onPressed: _startGame,
    );
  }

  Widget _buildClearOverlay() {
    return _overlayBox(
      title: '🎉 クリア！',
      lines: [
        '手数：$_moves',
        '時間：$_timeText',
      ],
      buttonLabel: 'Restart',
      onPressed: _startGame,
    );
  }

  Widget _overlayBox({
    required String title,
    required List<String> lines,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    line,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: Text(buttonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
