-- STR2 課題要件対策: プログラム側の参照をOracle VIEWへ統一する追加VIEW
-- 既存の表・VIEWは削除しません。sql/06_stamina_history.sql の後に実行してください。
-- CREATE OR REPLACE VIEWのみなので、既存環境でも再実行できます。
SET DEFINE OFF

-- 10. ゲームマスタ参照用VIEW
-- TRIM / UPPER を使い、文字列操作関数の利用例も兼ねる。
CREATE OR REPLACE VIEW v_games_catalog AS
SELECT game_id,
       game_code,
       UPPER(game_code) AS game_code_upper,
       TRIM(game_name) AS game_name,
       accent,
       resource_label,
       resource_max
FROM games;

-- 11. 有効なタスクだけを参照するVIEW
CREATE OR REPLACE VIEW v_active_task_catalog AS
SELECT task_id, game_id, game_code, game_name,
       title, target_count, sort_order
FROM v_task_catalog
WHERE is_active = 1;

-- 12. DBサーバー日時を参照する1行VIEW
-- プログラムからDUALを直接SELECTしないためのVIEW。
CREATE OR REPLACE VIEW v_app_clock AS
SELECT SYSDATE AS db_now,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS db_time,
       TO_CHAR(TRUNC(SYSDATE), 'YYYY-MM-DD') AS today
FROM dual;

-- 13. Oracleへ手動保存したリソース履歴
CREATE OR REPLACE VIEW v_resource_log_history AS
SELECT r.resource_id AS entry_id,
       r.user_id,
       r.game_id,
       g.game_name,
       r.current_amount,
       r.max_amount,
       'ORACLE' AS source,
       FROM_TZ(r.measured_at, SESSIONTIMEZONE) AS observed_at,
       TO_CHAR(
         FROM_TZ(r.measured_at, SESSIONTIMEZONE) AT TIME ZONE '+09:00',
         'YYYY-MM-DD HH24:MI'
       ) AS observed_at_jst
FROM resource_logs r
JOIN games g ON g.game_id = r.game_id;

-- 14. HoYoLABのリソース観測履歴
CREATE OR REPLACE VIEW v_hoyo_snapshot_history AS
SELECT s.snapshot_id,
       s.snapshot_id AS entry_id,
       s.user_id,
       s.game_id,
       g.game_name,
       s.current_amount,
       s.max_amount,
       'HOYOLAB' AS source,
       s.observed_at,
       s.observed_at_key,
       TO_CHAR(s.observed_at, 'YYYY-MM-DD"T"HH24:MI:SS.FF3TZH:TZM') AS observed_at_iso,
       TO_CHAR(s.observed_at AT TIME ZONE '+09:00', 'YYYY-MM-DD HH24:MI') AS observed_at_jst
FROM hoyo_resource_snapshots s
JOIN games g ON g.game_id = s.game_id;

-- 15. ユーザー・ゲームごとの最新HoYoLAB観測値
CREATE OR REPLACE VIEW v_latest_hoyo_snapshot AS
SELECT snapshot_id, entry_id, user_id, game_id, game_name,
       current_amount, max_amount, source,
       observed_at, observed_at_key, observed_at_iso, observed_at_jst
FROM (
  SELECT h.*,
         ROW_NUMBER() OVER (
           PARTITION BY h.user_id, h.game_id
           ORDER BY h.observed_at DESC, h.snapshot_id DESC
         ) AS rn
  FROM v_hoyo_snapshot_history h
)
WHERE rn = 1;

-- 16. 手動保存とHoYoLAB観測を1つにまとめた履歴VIEW
CREATE OR REPLACE VIEW v_resource_observation_history AS
SELECT entry_id, user_id, game_id, game_name,
       current_amount, max_amount, source,
       observed_at, observed_at_jst,
       observed_at_key
FROM v_hoyo_snapshot_history
UNION ALL
SELECT entry_id, user_id, game_id, game_name,
       current_amount, max_amount, source,
       observed_at, observed_at_jst,
       CAST(NULL AS VARCHAR2(24 CHAR)) AS observed_at_key
FROM v_resource_log_history;

PROMPT 07_assignment_views.sql completed. STR2 core now has 16 VIEWs.
