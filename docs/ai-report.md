# STR2 AI利用レポート（INPUT / OUTPUT）

## 1. 作業概要

- 課題: Oracle Databaseと自作Webアプリの接続
- アプリ名: STR2 Oracle Edition
- AI: ChatGPT
- 主な利用内容: Oracle VIEW設計、CRUD構成、スタミナ履歴機能、課題要件確認、発表資料整理

> このレポートは、実際にSTR2制作中に行ったAIとのやり取りを要約したものです。存在しない実行結果は記載していません。最終確認は学校のOracle環境で行います。

## 2. INPUT / OUTPUT 例1：スタミナ履歴機能

### INPUT

「スタミナ使用時間の統計、削除機能、履歴をSTR2にも実装してください」

### OUTPUT（要約）

AIから、既存テーブルを壊さずに次の構成を追加する案とコードが提示された。

- `HOYO_RESOURCE_SNAPSHOTS`：HoYoLAB取得時点のスタミナ残量を保存
- `STAMINA_USE_LOGS`：手動使用と推定使用を記録
- `V_STAMINA_USE_HISTORY`：使用履歴をJST表示
- `V_STAMINA_HOURLY_STATS`：時間帯別集計
- `V_STAMINA_DAILY_STATS`：日別集計
- 手動登録API
- 履歴削除API
- 時間帯グラフと履歴画面

### 自分で確認・修正した点

- 自動取得だけでは実際の使用時刻を確定できないため、「使用時刻」ではなく「減少を検知した時刻」として表示する仕様にした。
- 自然回復が入るため、自動記録の量も「推定」と明示した。
- 既存のタスク実績を自動観測で上書きしないように分離した。

## 3. INPUT / OUTPUT 例2：課題条件への適合確認

### INPUT

「この条件を達しているか、これまでの資料を確認してください」

### OUTPUT（要約）

課題条件とSTR2を比較し、次の不足を確認した。

- メイン画面はVIEWを参照していたが、一部の内部SELECTが実表を直接参照していた。
- E-R図とテーブル定義は設計資料にはあるが、PowerPointへの掲載が不足していた。
- SQL解説2か所以上を発表資料で明確に説明する必要があった。
- SEQUENCE / TRIGGER / SYNONYMを追加した方が課題条件に安全に対応できると判断した。
- 既存資料は4〜6分想定だったため、15〜20分発表向けに再構成が必要だった。

### 自分で確認・修正した点

- 既存の実表を削除・変更せず、参照専用VIEWを追加する方法を採用した。
- アプリ本体がSEQUENCE / TRIGGER / SYNONYMに依存しないよう、追加課題SQLとして分離した。

## 4. INPUT / OUTPUT 例3：課題条件を満たす改修

### INPUT

「今のSTR2を壊さず課題条件をほぼ100%満たすように実装を修正し、そのあとPowerPointも15〜20分版に作り直す」

### OUTPUT（要約）

次の改修を行った。

- `sql/07_assignment_views.sql` を追加
  - `V_GAMES_CATALOG`
  - `V_ACTIVE_TASK_CATALOG`
  - `V_APP_CLOCK`
  - `V_RESOURCE_LOG_HISTORY`
  - `V_HOYO_SNAPSHOT_HISTORY`
  - `V_LATEST_HOYO_SNAPSHOT`
  - `V_RESOURCE_OBSERVATION_HISTORY`
- `server.js` / `hoyo-bridge.js` / `stamina.js` の参照系SELECTをVIEW経由へ変更
- `sql/08_oracle_advanced_objects.sql` を追加
  - `APP_AUDIT_LOGS`
  - `SEQ_APP_AUDIT_LOGS`
  - `TRG_DAILY_TASKS_AUDIT`
  - `SYN_DAILY_STATUS`
  - `V_AUDIT_LOG`
- `SUBSTR` / `UPPER` / `TRIM` / `TO_CHAR` 等の文字列関数も利用
- 確認SQLとテストを更新
- 15〜20分の発表構成へ資料を再設計

## 5. AIを使う際に注意したこと

- AIが出したSQLをそのまま成功したものとして扱わない。
- Oracle Database 23ai Freeの学校環境で実行結果を確認する。
- エラーが出た場合はエラー番号とSQLを確認して修正する。
- HoYoLABのCookieやOracleパスワードなどの認証情報をAIへ貼らない。
- SQL課題では、AIの回答だけでなく「なぜJOIN・VIEW・集計を使うのか」を自分で説明できる状態にする。

## 6. 提出前に実機で記入する項目

- Oracleで `sql/07_assignment_views.sql` が正常終了したか:
- Oracleで `sql/08_oracle_advanced_objects.sql` が正常終了したか:
- `sql/04_verify.sql` のTABLE数:
- `sql/04_verify.sql` のVIEW数:
- SEQUENCE / TRIGGER / SYNONYM の確認結果:
- Web画面からINSERT / SELECT / UPDATE / DELETEを実演した結果:
- `npm run check` の結果:
