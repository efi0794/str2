# STR2 — 設計資料（課題要件対応版）

## 1. 目的

既存strの「3ゲームの日課を1画面で見る」体験を残しながら、Oracle Databaseの学習課題として次を実装する。

- WebアプリとOracle Databaseを接続
- Web画面からCRUD
- 参照処理はOracle VIEWを中心にする
- JOIN / NVL / CASE / GROUP BY / 集計関数 / 分析関数 / 文字列関数を利用
- 5VIEW以上を作成
- SEQUENCE / TRIGGER / SYNONYMも追加課題として実装
- E-R図、テーブル定義、アーキテクチャ図、AI利用レポートを提出資料に含める

## 2. 使用技術

| 区分 | 技術 |
|---|---|
| クライアント | HTML / CSS / JavaScript |
| Webサーバー | Node.js / Express |
| DBドライバー | node-oracledb Thin mode |
| Database | Oracle Database 23ai Free / FREEPDB1 |
| DB確認 | SQL*Plus / A5:SQL Mk-2 等 |
| 外部データ | node-hoyolab（任意・非公式） |
| 配置 | 学校PC localhost / 127.0.0.1:3000 |

## 3. システム構成図

```mermaid
flowchart LR
  U[利用者] --> B[Webブラウザ\nHTML / CSS / JavaScript]
  B -->|HTTP / JSON| E[Node.js + Express\n127.0.0.1:3000]
  E --> D[node-oracledb\nThin mode]
  D -->|SELECT: VIEW| O[(Oracle Database 23ai Free\nFREEPDB1)]
  D -->|INSERT / UPDATE / DELETE: 実表| O
  H[HoYoLAB\n外部サービス] -->|最新状態| E
```

設計方針:

- SELECTはOracle VIEWを参照する。
- INSERT / UPDATE / DELETEは対象実表へ行う。
- HoYoLABが利用できなくてもOracle CRUDは動作する。
- 外部公開を前提にせず、localhostの単一ユーザー発表用とする。

## 4. E-R図

```mermaid
erDiagram
    USERS ||--o{ TASK_RECORDS : records
    USERS ||--o{ RESOURCE_LOGS : saves
    USERS ||--o{ STAMINA_USE_LOGS : records
    USERS ||--o{ HOYO_RESOURCE_SNAPSHOTS : observes
    GAMES ||--o{ DAILY_TASKS : contains
    GAMES ||--o{ RESOURCE_LOGS : measures
    GAMES ||--o{ STAMINA_USE_LOGS : spends
    GAMES ||--o{ HOYO_RESOURCE_SNAPSHOTS : observes
    DAILY_TASKS ||--o{ TASK_RECORDS : tracks
    HOYO_RESOURCE_SNAPSHOTS |o--o| STAMINA_USE_LOGS : estimates

    USERS {
      NUMBER user_id PK
      VARCHAR2 display_name
    }
    GAMES {
      NUMBER game_id PK
      VARCHAR2 game_code UK
      VARCHAR2 game_name
      VARCHAR2 accent
      VARCHAR2 resource_label
      NUMBER resource_max
    }
    DAILY_TASKS {
      NUMBER task_id PK
      NUMBER game_id FK
      VARCHAR2 title
      NUMBER target_count
      NUMBER sort_order
      NUMBER is_active
    }
    TASK_RECORDS {
      NUMBER record_id PK
      NUMBER user_id FK
      NUMBER task_id FK
      DATE record_date
      NUMBER progress
      VARCHAR2 note
      TIMESTAMP updated_at
    }
    RESOURCE_LOGS {
      NUMBER resource_id PK
      NUMBER user_id FK
      NUMBER game_id FK
      NUMBER current_amount
      NUMBER max_amount
      TIMESTAMP measured_at
    }
    HOYO_RESOURCE_SNAPSHOTS {
      NUMBER snapshot_id PK
      NUMBER user_id FK
      NUMBER game_id FK
      NUMBER current_amount
      NUMBER max_amount
      TIMESTAMP_TZ observed_at
      VARCHAR2 observed_at_key UK
    }
    STAMINA_USE_LOGS {
      NUMBER use_id PK
      NUMBER user_id FK
      NUMBER game_id FK
      NUMBER amount
      TIMESTAMP_TZ used_at
      VARCHAR2 source
      VARCHAR2 note
      NUMBER snapshot_id FK
    }
```

`sql/08_oracle_advanced_objects.sql`を実行すると、独立した監査用`APP_AUDIT_LOGS`も追加される。

## 5. テーブル定義

### USERS

| 列 | 型 | 制約 | 用途 |
|---|---|---|---|
| USER_ID | NUMBER(10) | PK | ユーザーID |
| DISPLAY_NAME | VARCHAR2(80 CHAR) | NOT NULL | 表示名 |

### GAMES

| 列 | 型 | 制約 | 用途 |
|---|---|---|---|
| GAME_ID | NUMBER(10) | PK | ゲームID |
| GAME_CODE | VARCHAR2(20 CHAR) | UNIQUE / NOT NULL | hsr / genshin / zzz |
| GAME_NAME | VARCHAR2(80 CHAR) | NOT NULL | ゲーム名 |
| ACCENT | VARCHAR2(10 CHAR) | NOT NULL | UI表示用 |
| RESOURCE_LABEL | VARCHAR2(30 CHAR) | NOT NULL | 開拓力等の名称 |
| RESOURCE_MAX | NUMBER(8) | CHECK > 0 | 最大値 |

### DAILY_TASKS

| 列 | 型 | 制約 | 用途 |
|---|---|---|---|
| TASK_ID | NUMBER IDENTITY | PK | タスクID |
| GAME_ID | NUMBER(10) | FK / NOT NULL | GAMES |
| TITLE | VARCHAR2(80 CHAR) | NOT NULL | タスク名 |
| TARGET_COUNT | NUMBER(8) | CHECK > 0 | 目標値 |
| SORT_ORDER | NUMBER(5) | DEFAULT 100 | 表示順 |
| IS_ACTIVE | NUMBER(1) | CHECK 0/1 | 有効状態 |

### TASK_RECORDS

| 列 | 型 | 制約 | 用途 |
|---|---|---|---|
| RECORD_ID | NUMBER IDENTITY | PK | 実績ID |
| USER_ID | NUMBER(10) | FK / NOT NULL | USERS |
| TASK_ID | NUMBER | FK / ON DELETE CASCADE | DAILY_TASKS |
| RECORD_DATE | DATE | NOT NULL / 日付のみ | 対象日 |
| PROGRESS | NUMBER(8) | CHECK >= 0 | 達成値 |
| NOTE | VARCHAR2(200 CHAR) |  | メモ |
| UPDATED_AT | TIMESTAMP | DEFAULT SYSTIMESTAMP | 更新時刻 |

`USER_ID + TASK_ID + RECORD_DATE`はUNIQUE。

### RESOURCE_LOGS

現在のスタミナ等を手動保存する表。`CURRENT_AMOUNT <= MAX_AMOUNT`のCHECK制約を持つ。

### HOYO_RESOURCE_SNAPSHOTS

HoYoLAB取得時点の残量を保存する。`OBSERVED_AT_KEY`で同一観測の重複を防止する。

### STAMINA_USE_LOGS

- `MANUAL`: 実際に使用した日時・量を手動登録
- `ESTIMATED`: 観測間の残量低下から推定

推定は実際の使用時刻ではなく「減少を検知した時刻」。

### APP_AUDIT_LOGS（追加課題）

`sql/08_oracle_advanced_objects.sql`で追加。DAILY_TASKSのINSERT / UPDATE / DELETEをTRIGGERが自動保存する。

## 6. VIEW一覧

### 基本6 VIEW（03_views.sql）

1. V_TASK_CATALOG
2. V_DAILY_TASK_STATUS
3. V_GAME_PROGRESS
4. V_UNFINISHED_TASKS
5. V_COMPLETED_TASKS
6. V_LATEST_RESOURCES

### スタミナ3 VIEW（06_stamina_history.sql）

7. V_STAMINA_USE_HISTORY
8. V_STAMINA_HOURLY_STATS
9. V_STAMINA_DAILY_STATS

### 課題要件対応7 VIEW（07_assignment_views.sql）

10. V_GAMES_CATALOG
11. V_ACTIVE_TASK_CATALOG
12. V_APP_CLOCK
13. V_RESOURCE_LOG_HISTORY
14. V_HOYO_SNAPSHOT_HISTORY
15. V_LATEST_HOYO_SNAPSHOT
16. V_RESOURCE_OBSERVATION_HISTORY

### 追加課題VIEW（08）

17. V_AUDIT_LOG

コア機能だけで16 VIEW。08まで適用すると17 VIEW。

## 7. SQL解説① LEFT JOIN + NVL + CASE

`V_DAILY_TASK_STATUS`では、実績が未登録のタスクも表示する必要がある。

```sql
LEFT JOIN task_records r
  ON r.user_id = u.user_id
 AND r.task_id = t.task_id
 AND r.record_date = TRUNC(SYSDATE)
```

LEFT JOINによりTASK_RECORDSがない場合でもタスクを残す。

```sql
NVL(r.progress, 0) AS progress,
CASE WHEN NVL(r.progress, 0) >= t.target_count
     THEN 1 ELSE 0 END AS is_done
```

NULLを0へ変換し、目標値以上なら完了と判定する。

## 8. SQL解説② GROUP BY + COUNT + SUM

`V_GAME_PROGRESS`ではゲーム単位に集計する。

```sql
COUNT(s.task_id) AS total_count,
NVL(SUM(s.is_done), 0) AS done_count,
CASE WHEN COUNT(s.task_id) = 0 THEN 0
     ELSE ROUND(100 * NVL(SUM(s.is_done), 0)
                / COUNT(s.task_id), 1)
END AS percent_done
```

これにより「全タスク数」「完了数」「完了率」をDB側で計算できる。

## 9. SQL解説③ ROW_NUMBER

`V_LATEST_RESOURCES`と`V_LATEST_HOYO_SNAPSHOT`で分析関数を使う。

```sql
ROW_NUMBER() OVER (
  PARTITION BY user_id, game_id
  ORDER BY measured_at DESC, resource_id DESC
) AS rn
```

ユーザー・ゲームごとに最新順で番号を付け、`rn = 1`だけを最新値として取得する。

## 10. 追加Oracle技術

`sql/08_oracle_advanced_objects.sql`:

- SEQUENCE: `SEQ_APP_AUDIT_LOGS`
- TRIGGER: `TRG_DAILY_TASKS_AUDIT`
- SYNONYM: `SYN_DAILY_STATUS`
- VIEW: `V_AUDIT_LOG`
- 文字列関数: `SUBSTR` / `UPPER` / `TRIM` / `TO_CHAR`

TRIGGERはDAILY_TASKSの変更を自動監査し、主キーはSEQUENCEで採番する。Webアプリ本体はこの追加機能に依存しないため、追加権限がない環境でもコア機能への影響を避けている。

## 11. CRUDとAPI

| HTTP | API | SQL | 対象 |
|---|---|---|---|
| GET | /api/dashboard | SELECT | VIEW |
| POST | /api/tasks | INSERT | DAILY_TASKS |
| PUT | /api/tasks/:taskId | UPDATE | DAILY_TASKS |
| DELETE | /api/tasks/:taskId | DELETE | DAILY_TASKS |
| POST | /api/records | INSERT | TASK_RECORDS |
| PUT | /api/records/:taskId | UPDATE | TASK_RECORDS |
| DELETE | /api/records/:taskId | DELETE | TASK_RECORDS |
| POST | /api/resources | INSERT | RESOURCE_LOGS |
| GET | /api/stamina/analytics | SELECT | VIEW |
| POST | /api/stamina/use | INSERT | STAMINA_USE_LOGS |
| DELETE | /api/stamina/use/:id | DELETE | STAMINA_USE_LOGS |

SQL値はバインド変数で渡す。

## 12. 安全性と制約

- 学校PC localhost専用。
- 外部公開はしない。
- `.env`はGit管理しない。
- HoYoLAB Cookieはローカル環境変数のみ。
- 自動観測値を正確な使用時刻として扱わない。
- 追加Oracleオブジェクトに必要な権限がなければ、先生・DB管理者へ確認する。
