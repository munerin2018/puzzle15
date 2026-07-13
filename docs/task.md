## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `puzzle15`）
* パズルロジック（盤面・移動判定・必ず解けるシャッフル・クリア判定）
* ゲーム本体（タップでスライド／手数・時間表示／シャッフル）
* タイルのスライドアニメーション（AnimatedPositioned）
* スタート／クリアのオーバーレイ（開始・再挑戦フロー）
* `flutter analyze` クリア / テスト合格（widget＋ロジック）/ Webビルド成功

## 作業中

* 動作確認・調整（ブラウザでのプレイ感の確認）

## 未着手

### Phase 4: ブラッシュアップ
* [ ] 効果音の実装（スライド・クリア）
* [ ] ドラッグ操作での移動（現状はタップのみ）
* [ ] ベストスコア（最少手数・最短時間）の保存
* [ ] 盤面サイズの選択（3×3 / 4×4 / 5×5）
* [ ] Web版としての最適化

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/game/models.dart` … ゲーム状態（GameState）
  * `lib/game/puzzle_logic.dart` … 盤面・移動・シャッフル・クリア判定
  * `lib/game/game_screen.dart` … ゲーム本体（表示・操作・進行）
* テスト:
  * `test/widget_test.dart` … 開始画面の表示
  * `test/puzzle_logic_test.dart` … 盤面・移動・シャッフル
