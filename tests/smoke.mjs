import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const read = (file) => readFileSync(new URL("../" + file, import.meta.url), "utf8");
const schema = read("sql/01_schema.sql");
const staminaSql = read("sql/06_stamina_history.sql");
const baseViews = read("sql/03_views.sql");
const assignmentViews = read("sql/07_assignment_views.sql");
const advanced = read("sql/08_oracle_advanced_objects.sql");
const server = read("server.js");
const bridge = read("hoyo-bridge.js");
const stamina = read("stamina.js");
const ui = read("public/app.js");

assert.equal((schema.match(/CREATE TABLE /g) || []).length, 5, "base tables count");
assert.equal((staminaSql.match(/CREATE TABLE /g) || []).length, 2, "stamina history tables count");
assert.equal((baseViews.match(/CREATE OR REPLACE VIEW /g) || []).length, 6, "base views count");
assert.equal((staminaSql.match(/CREATE OR REPLACE VIEW /g) || []).length, 3, "stamina history views count");
assert.equal((assignmentViews.match(/CREATE OR REPLACE VIEW /g) || []).length, 7, "assignment read views count");

for (const name of [
  "v_task_catalog", "v_daily_task_status", "v_game_progress", "v_unfinished_tasks",
  "v_completed_tasks", "v_latest_resources", "v_stamina_use_history", "v_stamina_hourly_stats",
  "v_stamina_daily_stats", "v_games_catalog", "v_active_task_catalog", "v_app_clock",
  "v_resource_log_history", "v_hoyo_snapshot_history", "v_latest_hoyo_snapshot",
  "v_resource_observation_history"
]) {
  assert.ok((baseViews + staminaSql + assignmentViews).includes(name), "missing view " + name);
}

assert.ok(advanced.includes("CREATE SEQUENCE seq_app_audit_logs"), "sequence example missing");
assert.ok(advanced.includes("CREATE OR REPLACE TRIGGER trg_daily_tasks_audit"), "trigger example missing");
assert.ok(advanced.includes("CREATE OR REPLACE SYNONYM syn_daily_status"), "synonym example missing");
assert.ok(advanced.includes("SUBSTR(v_detail, 1, 200)"), "string function example missing");
assert.ok(advanced.includes("CREATE OR REPLACE VIEW v_audit_log"), "audit view missing");

for (const path of ["/api/dashboard", "/api/tasks", "/api/records", "/api/resources"]) {
  assert.ok(server.includes(path), "missing route " + path);
}
assert.ok(ui.includes("実績登録") && ui.includes("タスク編集"), "missing CRUD UI");
assert.ok(server.includes("/api/stamina/analytics") && server.includes("/api/stamina/observe"), "stamina API missing");
assert.ok(read("public/index.html").includes("staminaPanel"), "stamina UI missing");

// アプリのSELECTはVIEW経由にする。書き込みは実表へ行ってよい。
for (const source of [server, bridge, stamina]) {
  assert.doesNotMatch(source, /SELECT[^\n\"]*FROM\s+games\b/i, "direct SELECT from GAMES remains");
  assert.doesNotMatch(source, /SELECT[^\n\"]*FROM\s+daily_tasks\b/i, "direct SELECT from DAILY_TASKS remains");
  assert.doesNotMatch(source, /SELECT[^\n\"]*FROM\s+resource_logs\b/i, "direct SELECT from RESOURCE_LOGS remains");
  assert.doesNotMatch(source, /SELECT[^\n\"]*FROM\s+hoyo_resource_snapshots\b/i,
    "direct SELECT from HOYO_RESOURCE_SNAPSHOTS remains");
}

console.log("STR2 smoke checks OK: 7 core tables, 16 core views, CRUD, VIEW-based reads and advanced Oracle examples.");
