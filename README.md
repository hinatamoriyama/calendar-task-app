# カレンダー & タスク アプリ（Flutter）

プロトタイプ（月カレンダー＋タスクのチェックリスト＋画面下タブ切り替え）を
Flutter で動かせる形にしたものです。

## ファイル構成

```
calendar_task_app/
├─ pubspec.yaml              … 依存ライブラリの設定
└─ lib/
   ├─ main.dart              … 起動・テーマ・下部タブの切り替え
   ├─ models/
   │  └─ task.dart           … タスク1件のデータ
   ├─ services/
   │  └─ task_store.dart     … タスク一覧の管理＋端末への保存
   └─ pages/
      ├─ calendar_page.dart  … 月カレンダー画面
      └─ tasks_page.dart     … タスク一覧画面
```

## 組み込み手順

環境構築（Flutter SDK / Android Studio）が終わったら、次のどちらかで動かせます。

### A. 新規プロジェクトに入れる場合

```bash
flutter create calendar_task_app
cd calendar_task_app
```

生成された `lib/` と `pubspec.yaml` を、このフォルダの同名ファイルで置き換えます
（`pubspec.yaml` は丸ごと差し替えてOK。`shared_preferences` の行が入っている版です）。

### B. このフォルダをそのまま使う場合

`flutter create .` をこのフォルダ内で実行すると、`android/` などの
プラットフォーム用ファイルが補完されます。

## 実行

```bash
flutter pub get          # ライブラリの取得
flutter devices          # 接続中の端末 / エミュレータの確認
flutter run              # 実機 or エミュレータで起動
```

Android 端末で動かす場合は、端末の「開発者向けオプション」で
USB デバッグを有効にして PC に接続してください。

## ビルド（配布用）

```bash
# 動作確認用の APK（端末に直接入れて試せる）
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk

# Google Play へ出すときの形式（AAB）
flutter build appbundle
# → build/app/outputs/bundle/release/app-release.aab
```

## このあと変える場所（Play 公開の準備時）

- アプリ表示名: `android/app/src/main/AndroidManifest.xml` の `android:label`
- アプリ ID（パッケージ名・あとから変更不可）: `android/app/build.gradle` の `applicationId`
- アイコン: `flutter_launcher_icons` などのパッケージで差し替えると楽です
- 署名（リリースに必須）: keystore を作成し、`key.properties` と
  `build.gradle` の signingConfig を設定

## できること（現状）

- 月の移動（‹ ›）、今日を丸で強調、日曜=赤・土曜=青
- 期日付きタスクのある日にはカレンダー上に点を表示
- タスクの追加 / 完了トグル / 左スワイプで削除
- 入力内容は端末に保存され、アプリを閉じても残る
