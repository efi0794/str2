# STR2 — Oracle Database Edition

STR2は、原神・崩壊：スターレイル・ゼンレスゾーンゼロの日課とスタミナを、**Oracle DatabaseとWebアプリを接続して管理する学習用アプリ**です。

元の`str`は変更せず、`str2`だけで動作します。

## 課題要件への対応

- Oracle Databaseと自作Webアプリを接続
- Web画面からCRUD（INSERT / SELECT / UPDATE / DELETE）
- 参照系SELECTはOracle VIEW中心
- コア7実表 / 16 VIEW
- 追加課題SQLまで実行すると8実表 / 17 VIEW
- JOIN / LEFT JOIN / CROSS JOIN
- NVL / CASE / COUNT / SUM / GROUP BY / ROUND
- ROW_NUMBER分析関数
- TRIM / UPPER / TO_CHAR / SUBSTRなどの文字列関数
- SEQUENCE / TRIGGER / SYNONYM
- E-R図 / テーブル定義 / アーキテクチャ図
- AI利用INPUT / OUTPUTレポート
- 15〜20分用発表資料

詳細は[`docs/assignment-checklist.md`](docs/assignment-checklist.md)を確認してください。

## システム構成

```text
Webブラウザ
HTML / CSS / JavaScript
        ↓ HTTP / JSON
Node.js + Express
127.0.0.1:3000
        ↓ node-oracledb Thin mode
Oracle Database 23ai Free
FREEPDB1

        ＋
HoYoLAB（任意の外部取得）
```

**SELECTはVIEW、INSERT / UPDATE / DELETEは実表**という役割分担にしています。

## 主な機能

- 3ゲームのデイリー進捗表示
- タスクの追加・編集・削除
- 今日の実績の登録・更新・削除
- スタミナ等の残量保存
- スタミナ使用時間の時間帯別・日別統計
- 手動使用履歴の登録・削除
- HoYoLAB残量の観測と減少検知
- HoYoLAB最新状態の表示とOracleへの手動取り込み
- 追加課題としてタスク変更の監査ログ

## 使用技術

- HTML / CSS / JavaScript
- Node.js / Express
- node-oracledb Thin mode
- Oracle Database 23ai Free / FREEPDB1
- node-hoyolab（任意）

## 新規セットアップ

```powershell
git clone https://github.com/efi0794/str2.git
cd str2
npm install
```

Oracle側で次の順に実行します。

1. `sql/01_schema.sql`
2. `sql/02_seed.sql`
3. `sql/03_views.sql`
4. `sql/06_stamina_history.sql`
5. `sql/07_assignment_views.sql`
6. `sql/08_oracle_advanced_objects.sql`
7. `sql/04_verify.sql`

`08_oracle_advanced_objects.sql`では`CREATE TRIGGER`と`CREATE SYNONYM`の権限も必要です。権限がない場合は先生・DB管理者に確認してください。**Webアプリ本体は08に依存しないため、08を実行できなくてもコア機能は壊れません。**

`.env`を作成します。

```powershell
Copy-Item .env.example .env
notepad .env
```

例:

```dotenv
ORACLE_USER=STR2
ORACLE_PASSWORD=自分のパスワード
ORACLE_CONNECT_STRING=192.168.56.101:1521/FREEPDB1
PORT=3000
HOST=127.0.0.1
```

HoYoLABを使う場合だけ追加します。

```dotenv
HOYO_LTOKEN_V2=
HOYO_LTUID_V2=
HSR_UID=
GENSHIN_UID=
ZZZ_UID=
```

認証情報はGitHub・チャット・スクリーンショットへ掲載しないでください。

## 起動

```powershell
npm run check
npm start
```

ブラウザ:

```text
http://127.0.0.1:3000
```

ヘルスチェック:

```text
http://127.0.0.1:3000/api/health
```

## 既存STR2から更新する場合

```powershell
cd str2
git pull
npm install
```

Oracle側で次を実行してください。

```text
sql/07_assignment_views.sql
sql/08_oracle_advanced_objects.sql
sql/04_verify.sql
```

`07`は既存表を変更せずVIEWを追加・更新するだけです。
`08`は監査ログ用の独立機能で、アプリ本体は依存しません。

その後:

```powershell
npm run check
npm start
```

## VIEW

### 03_views.sql: 6 VIEW

- V_TASK_CATALOG
- V_DAILY_TASK_STATUS
- V_GAME_PROGRESS
- V_UNFINISHED_TASKS
- V_COMPLETED_TASKS
- V_LATEST_RESOURCES

### 06_stamina_history.sql: 3 VIEW

- V_STAMINA_USE_HISTORY
- V_STAMINA_HOURLY_STATS
- V_STAMINA_DAILY_STATS

### 07_assignment_views.sql: 7 VIEW

- V_GAMES_CATALOG
- V_ACTIVE_TASK_CATALOG
- V_APP_CLOCK
- V_RESOURCE_LOG_HISTORY
- V_HOYO_SNAPSHOT_HISTORY
- V_LATEST_HOYO_SNAPSHOT
- V_RESOURCE_OBSERVATION_HISTORY

合計16 VIEWです。

### 08_oracle_advanced_objects.sql

- APP_AUDIT_LOGS
- SEQ_APP_AUDIT_LOGS
- TRG_DAILY_TASKS_AUDIT
- SYN_DAILY_STATUS
- V_AUDIT_LOG

08まで実行すると17 VIEWになります。

## SQL解説で使う代表例

### LEFT JOIN + NVL + CASE

`V_DAILY_TASK_STATUS`では未登録タスクを残すためLEFT JOINを使い、NULLをNVLで0へ変換してCASEで完了判定します。

### GROUP BY + COUNT + SUM

`V_GAME_PROGRESS`ではゲーム単位でタスク数・完了数を集計し、完了率を計算します。

### ROW_NUMBER

`V_LATEST_RESOURCES`ではユーザー・ゲーム単位で記録を新しい順に並べ、1番目だけを最新値として取得します。

## スタミナ統計の注意

HoYoLABの自動推定は、前回観測値より最新残量が減っていた場合に差分を`ESTIMATED`として保存します。

これは**正確な使用時刻ではなく減少を検知した時刻**です。自然回復もあるため、正確な記録が必要な場合は手動登録を使います。

## 提出資料

- `docs/design.md` — 設計・E-R図・テーブル定義・SQL解説
- `docs/presentation.md` — 15〜20分の発表台本
- `docs/assignment-checklist.md` — 課題条件との対応表
- `docs/ai-report.md` — AI利用INPUT / OUTPUT
- `docs/ai-report-template.md` — 追記用テンプレート
- `sql/04_verify.sql` — 提出前確認

## セキュリティ

STR2は**学校PCのlocalhost用**です。

- `HOST=127.0.0.1`のまま使用
- `0.0.0.0`へ変更しない
- ポートをインターネット公開しない
- `.env`をGitへコミットしない
- HoYoLAB CookieやOracleパスワードを共有しない

一般公開する場合は別途、ログイン認証・CSRF対策・アクセス制御等が必要です。
