# F8 — semaphore：GF2 執行中但 `RemoteRun_lock.txt` 不存在（commit 說法與 wiki 矛盾）

**狀態**：待辦（defer——歸排程層 `../game-scheduler/`，本專案只記錄）
**發現日期**：2026-08-28

## 內容（原 `RESUME.md` F8 逐字保留）

GF2 執行中但 `RemoteRun_lock.txt` 不存在。commit `66221b6` 說「移除 game script 端 lock 呼叫」，wiki 說「呼叫仍保留、未落地」——兩者矛盾。

**disposition**：defer——屬排程層，歸 `../game-scheduler/` 專案處理；本專案只記錄不動手。

## 裁示結果（2026-11-16）
- 我建議標完成封存；使用者回問「完成的收尾有做嗎？連續幾天成功、舊函式收掉、新函式正名、測試內容拿掉」→ 結論：原本 game-fix 沒有這套收尾，已新增規則 11＋流程步驟 11（晉升收尾）與 STATE.md「晉升追蹤」表。本 item 暫不封存，待收尾判準達標後再一併處理。


## 2026-11-21 `/game-fix --all` 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：本輪無新證據（歸排程層，本專案只記錄）。今天 GF2 兩輪皆有正常 Start／End。

## 2026-11-28 /game-fix --all game-scheduler 重查（以現況為準）
- 現況：GF2_2026-11-28_Log 有 `RemoteRun_lock.txt created`（06:18:48）與 `deleted`（07:22:09 等）；Nikke 4 筆、Bahamut 1 筆 created。v1.4.0 起各腳本自己 `Semaphore wait→lock→release`（`RemoteReboot` 同款），「GF2 執行中但鎖不存在」的前提不成立。
- 結論：矛盾已被後續實作取代，本 item 的問題現已不復現；晉升收尾（規則 11）屬 GF2 專案，不在 game-scheduler 範圍。歸 game-scheduler 的部分結案。

## 2026-12-01 歸屬搬移
- 由 gf2 items/ 搬來（/game-log-review gf2 規則 8：歸屬其他專案的 item 搬到負責專案）；內容未改。

## 2026-12-03 結案（/game-fix --all game-scheduler）
- 本項 11-28 重查已寫明 game-scheduler 部分結案（各腳本自己 Semaphore wait→lock→release）；晉升收尾屬 GF2。
