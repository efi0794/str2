# STR2 課題要件チェックリスト

この文書は、Oracle Database課題の提出条件とSTR2の対応箇所を1対1で確認するための資料です。

## 結論

- WebアプリとOracle Databaseの接続: 対応済み
- Web画面からCRUD: 対応済み
- 実表3つ以上: コア7表、追加課題SQLまで実行すると8表
- VIEW 5つ以上: コア16 VIEW、追加課題SQLまで実行すると17 VIEW
- プログラムの参照SQLをVIEW中心にする: 対応済み
- JOIN / 集計 / CASE / NVL / 分析関数 / 文字列関数: 対応済み
- SEQUENCE / TRIGGER / SYNONYM: `sql/08_oracle_advanced_objects.sql` に追加
- テーブル定義書 / E-R図 / システム構成図: `docs/design.md` と発表資料に掲載
- AI利用INPUT / OUTPUT: `docs/ai-report.md` に記録
- 15〜20分発表: `docs/presentation.md` とPowerPointを15〜20分構成に更新

## SQL実行順

新規構築:

1. `sql/01_schema.sql`
2. `sql/02_seed.sql`
3. `sql/03_views.sql`
4. `sql/06_stamina_history.sql`
5. `sql/07_assignment_views.sql`
6. `sql/08_oracle_advanced_objects.sql`
7. `sql/04_verify.sql`

既存STR2を更新する場合:

1. `git pull`
2. `npm install`
3. Oracleで `sql/07_assignment_views.sql` を実行
4. Oracleで `sql/08_oracle_advanced_objects.sql` を実行
5. `npm run check`
6. `npm start`
7. `sql/04_verify.sql` で確認

`07`はCREATE OR REPLACE VIEWのみなので再実行可能です。
`08`はアプリ本体が依存しない追加課題用です。CREATE TRIGGER / CREATE SYNONYM権限がない場合は、学校の管理者・先生に権限を確認してください。

## 課題条件との対応

| 課題条件 | STR2での対応 |
|---|---|
| Oracle Databaseと自作Webアプリを接続 | Node.js / Express → node-oracledb Thin mode → Oracle Database |
| CRUD | タスク・実績・リソース・スタミナ履歴でINSERT / SELECT / UPDATE / DELETE |
| テーブル3つ以上 | USERS / GAMES / DAILY_TASKS / TASK_RECORDS / RESOURCE_LOGS / HOYO_RESOURCE_SNAPSHOTS / STAMINA_USE_LOGS。08適用後はAPP_AUDIT_LOGSも追加 |
| VIEW 5つ以上 | 03で6、06で3、07で7、08で1。最大17 VIEW |
| 参照はVIEW | server.js / hoyo-bridge.js / stamina.js の参照系SELECTをVIEW経由へ統一 |
| JOIN | V_TASK_CATALOG / V_DAILY_TASK_STATUS / V_STAMINA_USE_HISTORYなど |
| 集計 | COUNT / SUM / GROUP BY / ROUND |
| CASE | V_DAILY_TASK_STATUS / V_GAME_PROGRESS |
| NVL | 未記録値の0補完・完了判定 |
| 分析関数 | ROW_NUMBER() OVER(PARTITION BY ... ORDER BY ...) |
| 文字列関数 | TRIM / UPPER / TO_CHAR / SUBSTR |
| SEQUENCE | SEQ_APP_AUDIT_LOGS |
| TRIGGER | TRG_DAILY_TASKS_AUDIT |
| SYNONYM | SYN_DAILY_STATUS |
| E-R図 | docs/design.md / PowerPoint |
| テーブル定義 | docs/design.md / PowerPoint |
| アーキテクチャ図 | docs/design.md / PowerPoint |
| AI利用レポート | docs/ai-report.md |

## 壊さないための方針

- 既存の7実表は削除・変更しない。
- 既存の9 VIEWも削除しない。
- `07`は参照用VIEWを追加するだけ。
- `08`は監査ログ用の独立表・SEQUENCE・TRIGGER・SYNONYMを追加するだけで、Webアプリ本体は依存しない。
- INSERT / UPDATE / DELETEは従来通り実表へ行う。
- SELECTは課題条件に合わせてVIEW経由に統一する。
