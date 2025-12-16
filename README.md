# IMAPsync - メールデータ一括転送ツール

このツールは、CSVファイルに記載された複数のメールアカウントを一括でIMAP同期するためのスクリプトです。

## 前提条件

- `imapsync` コマンドがインストールされていること

## 使用方法

### 1. CSVファイルの準備

`input.csv` ファイルに、同期元と同期先のメールアカウント情報を記載します。

**CSV形式:**
```
同期元ホスト,同期元メールアドレス,同期元パスワード,同期先ホスト,同期先メールアドレス,同期先パスワード
```

**例:**
```
同期元ホスト,同期元メールアドレス,同期元パスワード,同期先ホスト,同期先メールアドレス,同期先パスワード
hoge.fuga.example.com,hoge.fuga1@example.com,hogefuga1,foo.bar.example.com,foo.bar1@example.com,foobar1
hoge.fuga.example.com,hoge.fuga2@example.com,hogefuga2,foo.bar.example.com,foo.bar2@example.com,foobar2
```

### 2. スクリプトの実行

```bash
./mail-data-transfer.sh input.csv
```

### 3. 実行結果

スクリプト実行後、以下のログファイルが生成されます：

- **サマリーログ**: `imapsync_summary_YYYYMMDD_HHMMSS.log`
  - 全体の実行結果と各アカウントの成功/失敗状況を記録
  
- **個別ログ**: `imapsync_ユーザー名_YYYYMMDD_HHMMSS.log`
  - 各メールアカウントの同期処理の詳細ログ

## 出力内容

- 各アカウントの処理状況（進行状況、開始時刻、終了時刻）
- 成功/失敗のカウント
- 終了コード（成功: 0、失敗: 1）

## 注意事項

- CSVファイルの1行目はヘッダー行として自動的にスキップされます
- 空行は自動的にスキップされます
- パスワードは平文でCSVファイルに記載されるため、取り扱いには注意してください
- 大量のメールを同期する場合、処理に時間がかかる可能性があります
