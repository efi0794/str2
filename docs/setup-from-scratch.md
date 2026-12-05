# STR2 完全セットアップ手順（Windows + Oracle Linux / FREEPDB1）

この手順は、学校PCからOracle Database 23ai Freeの`FREEPDB1`へ接続してSTR2を起動するためのものです。

## 1. 前提

- Windows学校PC
- Node.js 20以上
- Oracle Database 23ai Free
- PDB: `FREEPDB1`
- STR2用Oracleユーザー
- Webアプリは`127.0.0.1:3000`でのみ公開

接続例:

```text
192.168.56.101:1521/FREEPDB1
```

VMのIPが違う場合は読み替えてください。

## 2. Oracle側の起動確認

Oracle Linux側:

```bash
sqlplus / as sysdba
```

```sql
SHOW PDBS;
```

`FREEPDB1`が`READ WRITE`になっていることを確認します。

必要に応じて:

```sql
ALTER PLUGGABLE DATABASE FREEPDB1 OPEN;
ALTER PLUGGABLE DATABASE FREEPDB1 SAVE STATE;
```

リスナー:

```bash
lsnrctl status
```

Windows側:

```powershell
Test-NetConnection 192.168.56.101 -Port 1521
```

## 3. STR2ユーザー権限

最低限のコア機能:

```sql
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO STR2;
```

課題のTRIGGER / SYNONYMまで実行する場合は、管理者・先生の許可の上で次も必要です。

```sql
GRANT CREATE TRIGGER, CREATE SYNONYM TO STR2;
```

表領域のQUOTAも必要です。

## 4. GitHubから取得

```powershell
git clone https://github.com/efi0794/str2.git
cd str2
npm install
```

## 5. Oracle SQLを実行

SQL Developer / A5:SQL Mk-2 / SQL*Plus等でSTR2ユーザーへ接続します。

### 新規構築

順番に実行します。

```text
01_schema.sql
02_seed.sql
03_views.sql
06_stamina_history.sql
07_assignment_views.sql
08_oracle_advanced_objects.sql
04_verify.sql
```

### 既存STR2を課題対応版へ更新

既に01〜06を実行済みなら、01〜06は作り直しません。

```text
07_assignment_views.sql
08_oracle_advanced_objects.sql
04_verify.sql
```

`07_assignment_views.sql`は`CREATE OR REPLACE VIEW`中心なので再実行できます。

`08_oracle_advanced_objects.sql`はアプリ本体が依存しない追加課題機能です。CREATE TRIGGER / CREATE SYNONYM権限が不足している場合は、先生・DB管理者に確認してください。

## 6. SQL適用後の目安

`07`まで:

```text
実表: 7
VIEW: 16
```

`08`まで:

```text
実表: 8
VIEW: 17
SEQUENCE: SEQ_APP_AUDIT_LOGS
TRIGGER: TRG_DAILY_TASKS_AUDIT
SYNONYM: SYN_DAILY_STATUS
```

正確な結果は`sql/04_verify.sql`で確認します。

## 7. .env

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

HoYoLABを実演する場合のみ:

```dotenv
HOYO_LTOKEN_V2=
HOYO_LTUID_V2=
HSR_UID=
GENSHIN_UID=
ZZZ_UID=
```

`.env`はGitHubへアップロードしません。

## 8. テスト

```powershell
npm run check
```

ここでは、JavaScript構文・HoYoLABモック・スタミナロジック・VIEW参照方針・SQLファイルの構成を確認します。

実際のOracle SQLが学校環境で成功したかは`sql/04_verify.sql`でも確認してください。

## 9. 起動

```powershell
npm start
```

表示:

```text
STR2 Oracle Edition: http://127.0.0.1:3000
```

ブラウザ:

```text
http://127.0.0.1:3000
```

ヘルスチェック:

```text
http://127.0.0.1:3000/api/health
```

## 10. 課題での重要な設計

### SELECT

Webアプリの参照処理はVIEW経由に整理しています。

例:

```sql
SELECT *
FROM v_game_progress
WHERE user_id = :userId;
```

### INSERT / UPDATE / DELETE

書き込みは実表へ行います。

```sql
INSERT INTO daily_tasks (...)
VALUES (...);
```

このため、複雑なJOINや集計をDB側へ寄せながら、更新対象は明確な実表にできます。

## 11. 追加Oracle機能の確認

タスクをWeb画面から追加・更新・削除した後:

```sql
SELECT *
FROM v_audit_log
ORDER BY audit_id DESC;
```

TRIGGERが自動で履歴を追加します。

SYNONYM:

```sql
SELECT *
FROM syn_daily_status
WHERE user_id = 1;
```

## 12. よくあるエラー

### ORA-28000

アカウントロック。管理者に解除を依頼します。

### ORA-01017

Oracleユーザー名・パスワードを確認します。

### ORA-12541 / NJS-503

リスナー、IP、1521ポート、接続文字列を確認します。

### ORA-12514 / ORA-12154

`FREEPDB1`等のサービス名を確認します。

### ORA-00942

07等の追加VIEWを未実行の可能性があります。

### ORA-01031

権限不足です。特に08のTRIGGER / SYNONYMでは`CREATE TRIGGER` / `CREATE SYNONYM`が必要です。

### ORA-00955

既存オブジェクトと名前が重複しています。01・02・06を既存環境で再実行していないか確認します。

## 13. 毎回の起動手順

Oracle Linux / Oracle Databaseを起動した後、Windowsで:

```powershell
cd <STR2のフォルダ>
npm start
```

ブラウザで:

```text
http://127.0.0.1:3000
```

終了時はNode.js画面で:

```text
Ctrl + C
```

## 14. 発表前最終確認

```powershell
npm run check
npm start
```

Oracle側:

```text
sql/04_verify.sql
```

確認項目:

- Web画面が開く
- INSERT
- SELECT（VIEW）
- UPDATE
- DELETE
- VIEW 16以上
- SEQUENCE
- TRIGGER
- SYNONYM
- V_AUDIT_LOG
- スタミナ統計
- E-R図・テーブル定義・AIレポート・15〜20分PowerPoint
