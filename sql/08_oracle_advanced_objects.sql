-- STR2 課題要件対策: SEQUENCE / TRIGGER / SYNONYM / 文字列関数
-- アプリ本体はこのSQLに依存しません。実行しなくても従来機能は壊れません。
-- 発表・提出でOracleの追加技術を示すための監査ログ機能です。
-- 必要権限: CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE TRIGGER, CREATE SYNONYM
SET DEFINE OFF

-- 8つ目の実表: タスク変更の監査ログ
-- 既に存在する場合はそのまま残す。
BEGIN
  EXECUTE IMMEDIATE '
    CREATE TABLE app_audit_logs (
      audit_id     NUMBER PRIMARY KEY,
      action_type  VARCHAR2(10 CHAR) NOT NULL,
      target_table VARCHAR2(30 CHAR) NOT NULL,
      target_id    NUMBER,
      detail_text  VARCHAR2(200 CHAR),
      created_at   TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
    )';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -955 THEN RAISE; END IF;
END;
/

-- 明示的なSEQUENCE。監査ログの主キー採番に利用する。
BEGIN
  EXECUTE IMMEDIATE '
    CREATE SEQUENCE seq_app_audit_logs
      START WITH 1
      INCREMENT BY 1
      NOCYCLE
      CACHE 20';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -955 THEN RAISE; END IF;
END;
/

-- DAILY_TASKSのINSERT / UPDATE / DELETEを自動記録するTRIGGER。
-- SUBSTR・NVL・文字列連結も使っている。
CREATE OR REPLACE TRIGGER trg_daily_tasks_audit
AFTER INSERT OR UPDATE OR DELETE ON daily_tasks
FOR EACH ROW
DECLARE
  v_action VARCHAR2(10 CHAR);
  v_id     NUMBER;
  v_detail VARCHAR2(400 CHAR);
BEGIN
  IF INSERTING THEN
    v_action := 'INSERT';
    v_id := :NEW.task_id;
    v_detail := 'title=' || NVL(:NEW.title, '(null)') ||
                ', target=' || TO_CHAR(:NEW.target_count);
  ELSIF UPDATING THEN
    v_action := 'UPDATE';
    v_id := :NEW.task_id;
    v_detail := 'title:' || NVL(:OLD.title, '(null)') || ' -> ' || NVL(:NEW.title, '(null)') ||
                ', target:' || TO_CHAR(:OLD.target_count) || ' -> ' || TO_CHAR(:NEW.target_count);
  ELSE
    v_action := 'DELETE';
    v_id := :OLD.task_id;
    v_detail := 'title=' || NVL(:OLD.title, '(null)') ||
                ', target=' || TO_CHAR(:OLD.target_count);
  END IF;

  INSERT INTO app_audit_logs (
    audit_id, action_type, target_table, target_id, detail_text, created_at
  ) VALUES (
    seq_app_audit_logs.NEXTVAL,
    v_action,
    'DAILY_TASKS',
    v_id,
    SUBSTR(v_detail, 1, 200),
    SYSTIMESTAMP
  );
END;
/

-- 17個目のVIEW: 監査ログを発表用に読みやすく整形する。
CREATE OR REPLACE VIEW v_audit_log AS
SELECT audit_id,
       UPPER(action_type) AS action_type,
       target_table,
       target_id,
       detail_text,
       TO_CHAR(created_at, 'YYYY-MM-DD HH24:MI:SS') AS created_at_text
FROM app_audit_logs;

-- SYNONYMの例。長いVIEW名を短い別名で参照できる。
CREATE OR REPLACE SYNONYM syn_daily_status FOR v_daily_task_status;

PROMPT 08_oracle_advanced_objects.sql completed.
PROMPT Objects: APP_AUDIT_LOGS / SEQ_APP_AUDIT_LOGS / TRG_DAILY_TASKS_AUDIT / SYN_DAILY_STATUS / V_AUDIT_LOG
