// 開始画面が表示されることを確認する、簡単な自動テストです。
// `flutter test` で実行できます。

import 'package:flutter_test/flutter_test.dart';

import 'package:puzzle15/main.dart';

void main() {
  testWidgets('開始画面にタイトルとStartボタンが出る', (WidgetTester tester) async {
    await tester.pumpWidget(const Puzzle15App());

    expect(find.text('Start Game'), findsOneWidget);
  });
}
