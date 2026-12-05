-- 提出用SQL動作確認。SQL Developerのスクリプト実行(F5)推奨
SET LINESIZE 200
SET PAGESIZE 100
COLUMN view_name FORMAT A35
COLUMN object_name FORMAT A35
COLUMN object_type FORMAT A18

PROMPT === 1. TABLE / VIEW 件数 ===
SELECT COUNT(*) AS core_table_count
FROM user_tables
WHERE table_name IN (
  'USERS','GAMES','DAILY_TASKS','TASK_RECORDS','RESOURCE_LOGS',
  'HOYO_RESOURCE_SNAPSHOTS','STAMINA_USE_LOGS'
);

SELECT COUNT(*) AS all_str2_table_count
FROM user_tables
WHERE table_name IN (
  'USERS','GAMES','DAILY_TASKS','TASK_RECORDS','RESOURCE_LOGS',
  'HOYO_RESOURCE_SNAPSHOTS','STAMINA_USE_LOGS','APP_AUDIT_LOGS'
);

SELECT COUNT(*) AS str2_view_count
FROM user_views
WHERE view_name IN (
  'V_TASK_CATALOG','V_DAILY_TASK_STATUS','V_GAME_PROGRESS',
  'V_UNFINISHED_TASKS','V_COMPLETED_TASKS','V_LATEST_RESOURCES',
  'V_STAMINA_USE_HISTORY','V_STAMINA_HOURLY_STATS','V_STAMINA_DAILY_STATS',
  'V_GAMES_CATALOG','V_ACTIVE_TASK_CATALOG','V_APP_CLOCK',
  'V_RESOURCE_LOG_HISTORY','V_HOYO_SNAPSHOT_HISTORY','V_LATEST_HOYO_SNAPSHOT',
  'V_RESOURCE_OBSERVATION_HISTORY','V_AUDIT_LOG'
);

SELECT view_name
FROM user_views
WHERE view_name LIKE 'V_%'
ORDER BY view_name;

PROMPT === 2. 主要VIEWの確認 ===
SELECT * FROM v_task_catalog ORDER BY game_id, sort_order;
SELECT * FROM v_daily_task_status WHERE user_id = 1 ORDER BY game_id, sort_order;
SELECT * FROM v_game_progress WHERE user_id = 1 ORDER BY game_id;
SELECT * FROM v_unfinished_tasks WHERE user_id = 1 ORDER BY game_id;
SELECT * FROM v_completed_tasks WHERE user_id = 1 ORDER BY game_id;
SELECT * FROM v_latest_resources WHERE user_id = 1 ORDER BY game_id;
SELECT * FROM v_games_catalog ORDER BY game_id;
SELECT * FROM v_active_task_catalog ORDER BY game_id, sort_order;
SELECT * FROM v_app_clock;

PROMPT === 3. スタミナ統計・履歴VIEW ===
SELECT * FROM v_stamina_use_history ORDER BY used_at DESC FETCH FIRST 30 ROWS ONLY;
SELECT * FROM v_stamina_hourly_stats ORDER BY game_id, hour_jst;
SELECT * FROM v_stamina_daily_stats ORDER BY day_jst DESC, game_id;
SELECT * FROM v_resource_observation_history
 WHERE user_id = 1
 ORDER BY observed_at DESC FETCH FIRST 30 ROWS ONLY;

PROMPT === 4. CRUD後の実表確認 ===
-- Web画面からINSERT / UPDATE / DELETEを実演した後に確認する。
SELECT * FROM daily_tasks ORDER BY game_id, task_id;
SELECT * FROM task_records ORDER BY record_id;
SELECT * FROM resource_logs ORDER BY resource_id;
SELECT * FROM hoyo_resource_snapshots ORDER BY observed_at DESC FETCH FIRST 30 ROWS ONLY;

PROMPT === 5. SEQUENCE / TRIGGER / SYNONYM / 監査ログ ===
-- sql/08_oracle_advanced_objects.sqlを実行済みなら表示される。
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
  'SEQ_APP_AUDIT_LOGS','TRG_DAILY_TASKS_AUDIT','SYN_DAILY_STATUS','APP_AUDIT_LOGS','V_AUDIT_LOG'
)
ORDER BY object_type, object_name;

SELECT * FROM v_audit_log ORDER BY audit_id DESC FETCH FIRST 20 ROWS ONLY;

PROMPT 04_verify.sql completed.
