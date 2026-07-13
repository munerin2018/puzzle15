// 15パズルのロジック（盤面・移動・シャッフル）の自動テストです。
// `flutter test` で実行できます。

import 'package:flutter_test/flutter_test.dart';

import 'package:puzzle15/game/puzzle_logic.dart';

void main() {
  group('盤面の基本', () {
    test('完成形は [1..15, 0]', () {
      expect(solvedBoard(), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 0]);
    });

    test('完成形は isSolved が true', () {
      expect(isSolved(solvedBoard()), isTrue);
    });

    test('崩れた盤面は isSolved が false', () {
      final b = List<int>.from(solvedBoard());
      // 14 と 15 を入れ替える
      b[13] = 15;
      b[14] = 14;
      expect(isSolved(b), isFalse);
    });
  });

  group('移動', () {
    test('空きの隣のタイルは動かせる', () {
      // 完成形では index 15 が空き、隣は index 14(値15) と index 11(値12)
      final b = solvedBoard();
      expect(canMove(b, 14), isTrue); // 値15
      expect(canMove(b, 11), isTrue); // 値12
    });

    test('空きから離れたタイルは動かせない', () {
      final b = solvedBoard();
      expect(canMove(b, 0), isFalse); // 左上の値1
    });

    test('移動すると空きと入れ替わる', () {
      final b = solvedBoard();
      final after = moveTile(b, 14); // 値15を空きへ
      expect(after[15], 15); // 空きだった所に15が来る
      expect(after[14], 0); // もとの15の所が空きになる
    });
  });

  group('シャッフル', () {
    test('シャッフル後は完成形ではない（混ざっている）', () {
      final b = shuffledBoard();
      expect(isSolved(b), isFalse);
    });

    test('シャッフル後も16枚すべて揃っている（0〜15が1つずつ）', () {
      final b = shuffledBoard();
      final sorted = List<int>.from(b)..sort();
      expect(sorted, [for (int i = 0; i < 16; i++) i]);
    });
  });
}
