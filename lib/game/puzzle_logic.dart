// =============================================================
// puzzle_logic.dart
// 15パズルの「ルールに関する計算」だけを集めたファイルです。
// 画面（見た目）には一切触れず、ここでは
//   ・盤面を作る／完成形か調べる
//   ・タイルを動かせるか判定する／動かす
//   ・必ず解ける配置にシャッフルする
// を行います。
//
// 盤面は「長さ16の整数リスト」で表します。
//   値 0      … 空きマス
//   値 1〜15  … タイルの数字
//   位置(index) … row * 4 + col （左上が0、右下が15）
// =============================================================

import 'dart:math';

// 盤面の一辺のマス数（4×4なので 4）
const int boardSize = 4;

// マスの総数（16）
const int tileCount = boardSize * boardSize;

// -------------------------------------------------------------
// 完成形の盤面 [1,2,3,...,15,0] を作る
// （最後のマスが空き＝0）
// -------------------------------------------------------------
List<int> solvedBoard() {
  return [
    for (int i = 1; i < tileCount; i++) i,
    0, // 最後は空きマス
  ];
}

// 盤面が完成しているか
bool isSolved(List<int> board) {
  final goal = solvedBoard();
  for (int i = 0; i < tileCount; i++) {
    if (board[i] != goal[i]) return false;
  }
  return true;
}

// 空きマス（0）の位置を返す
int emptyIndex(List<int> board) => board.indexOf(0);

// 2つの位置が「上下左右に隣り合っている」か判定する
bool _isAdjacent(int a, int b) {
  final ra = a ~/ boardSize, ca = a % boardSize;
  final rb = b ~/ boardSize, cb = b % boardSize;
  // 同じ行で左右隣 もしくは 同じ列で上下隣
  final sameRow = ra == rb && (ca - cb).abs() == 1;
  final sameCol = ca == cb && (ra - rb).abs() == 1;
  return sameRow || sameCol;
}

// その位置のタイルを動かせるか（＝空きマスの隣にあるか）
bool canMove(List<int> board, int index) {
  if (board[index] == 0) return false; // 空きマス自体は動かせない
  return _isAdjacent(index, emptyIndex(board));
}

// タイルを動かした新しい盤面を返す。
// 動かせない場合は元の盤面をそのまま返す（呼び出し側で判定済みでも安全）。
List<int> moveTile(List<int> board, int index) {
  if (!canMove(board, index)) return board;
  final result = List<int>.from(board);
  final empty = emptyIndex(board);
  // タイルと空きマスを入れ替える
  result[empty] = board[index];
  result[index] = 0;
  return result;
}

// -------------------------------------------------------------
// 必ず解けるようにシャッフルする。
// ランダムな盤面を作るとごく稀に「解けない配置」になるため、
// 完成形から「合法な移動」をたくさん繰り返して崩します。
// これなら逆順にたどれば必ず完成形へ戻せる＝解けることが保証されます。
// -------------------------------------------------------------
List<int> shuffledBoard({int steps = 500}) {
  final random = Random();
  List<int> board = solvedBoard();
  int last = -1; // 直前に動かした位置（戻し合いを避ける）

  for (int i = 0; i < steps; i++) {
    // 空きマスの隣にある「動かせるタイル」を集める
    final empty = emptyIndex(board);
    final candidates = <int>[];
    for (int p = 0; p < tileCount; p++) {
      if (_isAdjacent(p, empty) && p != last) {
        candidates.add(p);
      }
    }
    if (candidates.isEmpty) continue;

    // ランダムに1つ選んで動かす
    final pick = candidates[random.nextInt(candidates.length)];
    last = empty; // 次は「今動かした先（=元の空き位置）」を避ける
    board = moveTile(board, pick);
  }

  // まれにシャッフル結果が完成形のままなら、もう一度崩す
  if (isSolved(board)) return shuffledBoard(steps: steps);
  return board;
}
