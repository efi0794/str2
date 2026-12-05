# STR2 — 15〜20分 発表手順

## 発表前チェック

- Oracle Database 23ai Free / FREEPDB1 が起動している。
- `sql/01_schema.sql` → `02_seed.sql` → `03_views.sql` → `06_stamina_history.sql` → `07_assignment_views.sql` を実行済み。
- SEQUENCE / TRIGGER / SYNONYMも実演する場合は `08_oracle_advanced_objects.sql` を実行済み。
- `.env` にOracle接続情報を設定済み。
- `npm install` → `npm run check` → `npm start` が成功。
- `http://127.0.0.1:3000` が開く。
- `sql/04_verify.sql` でVIEW・TABLE・追加オブジェクトを確認できる。

---

# 発表構成（目安17分）

## 1. タイトル（0:30）

「今回作成したのはSTR2 Oracle Editionです。原神・崩壊：スターレイル・ゼンレスゾーンゼロの日課やスタミナ情報を、Oracle DatabaseとWebアプリを接続して管理するシステムです。」

## 2. 背景・目的（1:00）

「複数ゲームを遊んでいると、ゲームごとに日課やスタミナを確認する必要があります。そこで、3ゲームの状態を1画面で管理しながら、Oracle DatabaseのCRUD、VIEW、JOIN、集計処理を実際のWebアプリで学ぶことを目的にしました。」

## 3. 5W2H（1:00）

- Who: 複数のHoYoverseゲームを遊ぶユーザー
- What: 日課・スタミナ・使用履歴を一元管理
- When: 毎日のゲーム開始前後
- Where: 学校PCのWebブラウザ
- Why: 確認漏れを減らし、DB学習を実アプリに結びつける
- How: HTML/CSS/JavaScript + Node.js/Express + Oracle Database
- How much: 学校のローカル環境で追加費用なし

## 4. 使用技術（1:00）

「画面はHTML・CSS・JavaScript、サーバーはNode.jsとExpress、Oracle接続はnode-oracledb Thin modeを使っています。DBはOracle Database 23ai Free、接続先はFREEPDB1です。HoYoLAB連携は追加機能で、Oracle機能とは独立しています。」

## 5. システム構成図（1:30）

「ブラウザからHTTPでExpressへアクセスし、Expressからnode-oracledbを通してOracleへ接続します。SELECTはVIEWを参照し、INSERT・UPDATE・DELETEは実表へ行います。HoYoLABは外部サービスなので、失敗してもOracleのCRUD機能は利用できます。」

## 6. E-R図（1:30）

「USERSとGAMESを基点に、DAILY_TASKS、TASK_RECORDS、RESOURCE_LOGS、STAMINA_USE_LOGS、HOYO_RESOURCE_SNAPSHOTSを外部キーで関連付けています。タスクを削除した場合はTASK_RECORDSをON DELETE CASCADEで削除します。」

## 7. テーブル定義（1:00）

代表例としてDAILY_TASKSとTASK_RECORDSを説明する。

- DAILY_TASKS: TASK_IDが主キー、GAME_IDが外部キー、TITLE、TARGET_COUNTなどを保持
- TASK_RECORDS: USER_IDとTASK_IDを外部キーで持ち、日付・進捗・メモを記録
- UNIQUE / CHECK / NOT NULL制約で不正な値を防ぐ

コアは7実表。`08_oracle_advanced_objects.sql`を実行すると監査用APP_AUDIT_LOGSが追加され、8実表になる。

## 8. VIEW設計（1:00）

「課題条件は5VIEW以上ですが、STR2ではコア16 VIEWを作成しています。03で6 VIEW、06で3 VIEW、07で7 VIEWです。追加課題SQLを適用するとV_AUDIT_LOGも追加され17 VIEWになります。」

主なVIEW:

- V_DAILY_TASK_STATUS: 今日のタスク状態
- V_GAME_PROGRESS: ゲーム別完了率
- V_LATEST_RESOURCES: 最新リソース
- V_STAMINA_USE_HISTORY: スタミナ使用履歴
- V_RESOURCE_OBSERVATION_HISTORY: 手動・HoYoLAB観測の統合履歴

## 9. SQL解説① LEFT JOIN + NVL + CASE（1:30）

```sql
SELECT ...
       NVL(r.progress, 0) AS progress,
       CASE WHEN NVL(r.progress, 0) >= t.target_count
            THEN 1 ELSE 0 END AS is_done
FROM users u
CROSS JOIN games g
JOIN daily_tasks t ON t.game_id = g.game_id
LEFT JOIN task_records r
  ON r.user_id = u.user_id
 AND r.task_id = t.task_id
 AND r.record_date = TRUNC(SYSDATE);
```

説明:

「今日の実績がまだ登録されていないタスクも表示するためLEFT JOINを使っています。実績がない場合はNULLになるのでNVLで0にし、CASEで目標値以上なら完了と判定しています。」

## 10. SQL解説② GROUP BY + 集計（1:30）

```sql
COUNT(s.task_id) AS total_count,
NVL(SUM(s.is_done), 0) AS done_count,
CASE WHEN COUNT(s.task_id) = 0 THEN 0
     ELSE ROUND(100 * NVL(SUM(s.is_done), 0)
                / COUNT(s.task_id), 1)
END AS percent_done
```

説明:

「ゲームごとにGROUP BYし、COUNTで全タスク数、SUMで完了数を計算します。最後にROUNDして進捗率を出しています。計算をVIEW側へ集約しているため、JavaScript側は結果を表示するだけです。」

## 11. SQL解説③ ROW_NUMBER（0:45）

```sql
ROW_NUMBER() OVER (
  PARTITION BY user_id, game_id
  ORDER BY measured_at DESC, resource_id DESC
) AS rn
```

「ユーザー・ゲームごとに記録を新しい順で並べ、rn=1だけを取得することで最新のスタミナ残量を求めています。」

## 12. CRUD実装（1:00）

- CREATE: 新しいタスク・実績・リソースをINSERT
- READ: VIEWをSELECT
- UPDATE: タスク名・目標値・実績をUPDATE
- DELETE: 今日の実績、タスク、履歴をDELETE

「読み取りはVIEW、書き込みは実表」という役割分担に統一した。

## 13. スタミナ統計・履歴（1:00）

「使用日時と量を手動登録でき、時間帯別・日別に集計できます。HoYoLAB残量の前回値と最新値を比較し、減少した場合はESTIMATEDとして記録します。ただし自然回復があるため、正確な使用時刻や消費量とは限りません。」

## 14. Oracle追加技術（1:00）

`sql/08_oracle_advanced_objects.sql`:

- SEQUENCE: `SEQ_APP_AUDIT_LOGS`
- TRIGGER: `TRG_DAILY_TASKS_AUDIT`
- SYNONYM: `SYN_DAILY_STATUS`
- 文字列関数: `SUBSTR` / `NVL` / `UPPER` / `TRIM` / `TO_CHAR`

「タスクを追加・更新・削除するとトリガーが自動で監査ログへ記録します。監査ログの主キーはSEQUENCEで採番します。」

## 15. AI利用（0:45）

「AIはSQL設計案、エラー調査、スタミナ履歴機能、課題要件確認に利用しました。AIの回答をそのまま提出結果とはせず、SQL Developer・Webアプリ・テストで自分で確認する方針にしています。INPUT / OUTPUTは別レポートに記録しています。」

## 16. 実演（2:30〜3:30）

1. Web画面を表示
2. 「授業デモ」というタスクをINSERT
3. 「授業デモ2」へUPDATE
4. 今日の実績をINSERT
5. 進捗をUPDATEし完了率の変化を確認
6. 今日の実績をDELETE
7. タスクをDELETE
8. スタミナ使用履歴を1件登録し、統計へ反映
9. 履歴を削除し統計から消えることを確認
10. SQL Developerで`sql/04_verify.sql`を実行し、VIEWと実表へ反映されたことを確認

## 17. まとめ（0:45）

「STR2では、Oracle DatabaseとWebアプリを接続し、CRUDだけでなくVIEW、JOIN、CASE、NVL、GROUP BY、分析関数、SEQUENCE、TRIGGER、SYNONYMまで実際のシステムに組み込みました。複雑な参照処理をDB側へまとめることで、アプリ側を単純化できた点が学びになりました。」

---

# 発表で聞かれそうな質問

### Q. なぜVIEWを使うのか？

A. JOIN・完了判定・集計をOracle側にまとめることで、Webアプリ側のSQLを簡単にでき、同じロジックを再利用できるためです。

### Q. なぜSELECTだけVIEWで、INSERT/UPDATE/DELETEは実表なのか？

A. 課題方針に合わせ、複雑な参照ロジックはVIEWへまとめ、更新は対象となる実表を明確にして行う設計にしたためです。

### Q. HoYoLABが止まったらアプリは動かない？

A. OracleのCRUD機能は独立しているため動きます。HoYoLAB部分だけ取得エラーになります。

### Q. 自動スタミナ履歴は正確？

A. 正確な使用時刻ではありません。前回と最新の残量差を、減少を検知した時刻にESTIMATEDとして保存しています。

### Q. TRIGGERは何のため？

A. DAILY_TASKSの変更をアプリ側のコードに依存せずOracle側で自動記録するためです。

---

# 実機確認で必ず見せるもの

- `npm run check` 成功
- Web画面のCRUD
- `sql/04_verify.sql`
- VIEW数
- TABLE数
- SEQUENCE / TRIGGER / SYNONYM
- `V_AUDIT_LOG` の変更履歴
