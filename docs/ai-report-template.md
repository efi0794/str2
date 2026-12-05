# AI利用レポート：INPUT / OUTPUT 記録用テンプレート

授業の指定に沿って、実際にAIへ入力した質問（INPUT）と、AIから返ってきた内容（OUTPUT）を記録してください。

完成例は`docs/ai-report.md`にあります。

## 1. 作業概要

- 課題名: Oracle DatabaseとWebアプリの接続
- アプリ名: STR2 Oracle Edition
- 利用したAIの名称:
- 実施日:
- 利用内容: 設計 / SQL / エラー調査 / 発表資料 / その他

## 2. INPUT

実際に入力した文章を記録:

```text
ここに実際の質問を書く
```

## 3. OUTPUT

実際に返ってきた内容の要約、SQL、コード等を記録:

```text
ここに回答の要約を書く
```

必要ならスクリーンショットも添付する。

## 4. 自分が確認・修正した点

- SQL Developer / A5:SQL Mk-2等で確認した内容:
- `sql/04_verify.sql`の結果:
- Web画面からCRUDを行った結果:
- `npm run check`の結果:
- AI案から自分で変更した点:

## 5. 最終構成の確認

- コア実表: 7
- 08適用後の実表: 8
- コアVIEW: 16
- 08適用後のVIEW: 17
- SEQUENCE: SEQ_APP_AUDIT_LOGS
- TRIGGER: TRG_DAILY_TASKS_AUDIT
- SYNONYM: SYN_DAILY_STATUS

上記はSQLファイル上の設計数です。実際にOracleへ作成できたかは必ず実機で確認してください。

## 6. 注意

- 存在しない会話・実行結果を記載しない。
- AIの回答をそのまま正しいと決めつけない。
- Oracle環境で実行して確認する。
- HoYoLAB Cookie、Oracleパスワード等の認証情報はレポートへ載せない。
