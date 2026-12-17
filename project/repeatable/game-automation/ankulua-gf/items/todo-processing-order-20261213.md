# 處理順序與前置條件（2026-12-13 `/game-fix --all gf` 盤點）

**狀態**：暫停，等使用者下指示才開始處理。

## 使用者裁示（2026-12-13，回答「灰域探查／組件回收本輪做到哪裡」）
「你先整理一下處理的順序，有需要前置的先標記好等哪一項完成再繼續，其他都要處理，只是現在電腦有點忙，你先記錄結論，需要開始處理的時候我再下指示」

- 全部 item 都要處理（含新功能）。
- 開始時機由使用者指示；在那之前不跑腳本、不改正式 Lua。

## 開工時的共同前置
- 使用者下指示。
- 改正式 Lua 前：該輪出現 `ExitGame end`、`RemoteRun_lock.txt` 已釋放。
- known-good 快照（本次已有 `D:\GameKnownGood\GF\2026-12-13_1206`，開工時若 Lua 已變動重拍）。

## 順序

| 序 | item（省略 `todo-` 與 `.md`） | 前置（等什麼完成） |
|---|---|---|
| 1 | team1-slot5-emptied-by-change3-wrong-team-1212、change3fail-chain-precedes-leader-empty、team9-zas-position-swapped-1211 | 無。先跑探針取第 7～10 隊「已選中頁籤」彩色樣板 |
| 2 | team11-leader-changed-1211 | 序 1（同一段換隊流程，修完才分得出是否還會改到第 11 隊） |
| 3 | white-mission-never-progresses-0of4-1207 | 無 |
| 4 | longclick-loop-on-lobby-1212、team-not-deployed-start-blocked-1118 | 無 |
| 5 | combatenter-fail-1204（資源上限彈窗按確定照出，12-12 已裁示） | 彈窗樣板圖（出現時的快照） |
| 6 | combatpagefail-factorypagecheck-repeat-1203、gfintopage-combat-repeat-click-1209 | 無（舊 `GFIntoPage` CombatMission 呼叫點改 `GFIntoPageNew`） |
| 7 | skillbook-primary-over-cap-1211 | 無 |
| 8 | server-maintenance-no-handling-1211 | 遊戲內維護公告頁截圖 |
| 9 | auto-retire-components-before-greyzone-1211 | 無。新流程，需進遊戲摸索 |
| 10 | auto-greyzone-explore-1211 | **序 9** |
| 11 | fusion-drill-pick-fewer-count-1211 | 開工時問：兩邊數量相同打哪一個 |
| 12 | fairy-and-humanoid-level-reminder-1211 | 序 1（同在編成頁）。提醒形式沿用快照告警 |
| 13 | logistics-mission-selection-by-stock-1211 | 後勤任務產出表、庫存紀錄（資料蒐集可提早開始） |
| 14 | resource-balance-300k-1211 | **序 13**、妖精製造消耗數字 |
| 15 | 觀察期：friend-dorm-back-button-unmatched-1205、friend-dorm-slow-load-kicked-out-1205、livingroom-visit-panel-already-open-1206、livingroomgo-logistics-popup-stall-1205、exitgamenew-livingroomgo-not-state-flow-1208、gftitle-schedule-open-fail-1204、goinforoom-fail-1204、getrewardpage-gftitle-before-factory-loaded-1209、gunsell-highstar-retire-fail-1208、game-crash-and-black-screen-20261208、nox-process-gone-script-not-reloaded-1202、nox-white-screen-exitgamefail-since-1003-1855、script-exit-white-ankulua-blank-not-restarted-1207、wait-snapshots-retire-equippowerup-getshared | 各自滿 5 個排程日（或 2 次實際執行）→ 晉升。補「觀察檢查：」行可隨時做 |
| 16 | takeback-sangvisferri-fail-1204、autocombat-74-cannot-start-retry-loop、log-silence-gap-hours-1106-1111、claude-desktop-load-sensitivity、lua-run-flow-first-multistep-fix-20261211 | 無。以現況核對後收尾或補修 |
| 17 | code-archive-unused-functions-comments-1211 | 序 15（舊版函式要晉升後才封存） |
| 18 | image-archive-unused-1211、untracked-diagnostic-images | 序 17（函式封存後才知道哪些圖沒人用） |
| 19 | longterm-speedup-total-runtime | 全部完成後整理結案成效 |

## 備註
- `Ankulua\TestRun.lua` 目前是序 1 的探針（未執行；`exeFileName` 仍是 `Auto1.lua`，排程不會跑到）。
- `Ankulua.py` `restartAnkuluaNew` 的 `time.sleep(2)` 沒有使用者或 SPEC 出處，開工時一併問保留或刪除。

## 2026-12-14 log-review 後的順序建議（未改表，等使用者開工時定）
- `combatpage`（工廠頁失敗重開，原第 6）建議提前到換錯隊三件之後：12-13、12-14 是最大時間損失（12-14 十次重開）。

## 2026-12-15 log-review 補記
- 上一段「工廠頁是最大時間損失」更正：12-14 白色任務約 103 分，比工廠頁重開（約 70 分以上）多。表上白色任務已是第 3，順序不需改；工廠頁維持可提前的建議。

## 2026-12-17 log-review 補記
- 白色任務（第 3）三天耗時 147／394／141 分，仍是每天最大時間損失；工廠頁重開 12-16、12-17 各只剩 1 次。順序不需改。
