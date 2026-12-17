# GFMissionRemainCheck 空轉迴圈：10-24 15:00:46 起、遊戲不在畫面上（至 10-25 11:08 仍在跑）

## 2026-10-25 建立（review 10-24 10:56 → 10-25 11:08）

**事實**
- 10-24 14:47:36 `Mission Start: white, today: 0/4` → 14:55:46 `MissionRemainCheck tmp: 0, Result: 90` → 14:59:23–15:00:21 `GFMissionTeamIn Mission Start` ×5 → 15:00:41 `Snapshot Alert: GFMissionTeamInStartfail_1500` → 15:00:46 `No Mission Team,error.`
- 此後 Detail 10-24 的 15:00:46–23:59:58 共約 3471 次 `GFMissionRemainCheck Loop Round----`（每次伴隨 `GFHelpMode Start/End`、`CancelSet Start/End`），其間沒有 `Mission Start`、`MissionRemainCheck tmp`、`ExitGame`、`Script Start`；10-25 Detail 檔（目前起於 10:09:18，約 21661 行）同樣以此迴圈為主，到 11:08:05 仍在。
- 截圖：`GFMissionTeamInStartfail_1500.png`（已開）＝Nox 桌面（桌面圖示：AnkuLua Pro2、少女前線等），遊戲不在前景；15:14、15:28、15:42 `GFMissionScheduleStep_Fail`、15:57 `CombatMoniScheduleRun_Fail_1557.png` 與 `GFMissionLongClickFail.png`（15:57:04，皆已開）＝AnkuLua App 的腳本清單頁（將執行腳本 Auto1.lua）。
- 主 log `GirlsFrontline_Oct_24.txt` 最後寫入 15:57:14；10-25 無主 log 檔（Detail 有）。
- 排程器 10-25 00:01:42 `WARNING: orphan lock + untracked java.exe. Use Stop button.`；10-24 20:50:22、20:51:58 `Stop-GameScripts killed 6 process(es)`，之後只重新觸發 Nikke（20:53），Ankulua 每 5 分鐘仍被觸發（見 [todo-scheduler-ankulua-retrigger-every-5min-1024](../../game-scheduler/items/todo-scheduler-ankulua-retrigger-every-5min-1024.md（已於 12-01 搬到 game-scheduler）)）。
- Lua 最後修改仍為 10-22 01:00（ChangeTeam）、10-20（MissionFunction）、10-18（Mission）。

**不能說**
- 不能說這個迴圈與 10-22 白色 Step 2 卡 7 小時同因（該次畫面是友軍視窗）。
- 不能說是誰把遊戲或腳本帶離遊戲畫面；log 沒記。
- 不能說 20:50 的 Stop-GameScripts 有影響到這個迴圈（時間先後而已）。

**待裁示**
- 這個迴圈沒有出口（沿用 [白色 LongClick 迴圈無次數上限](done-mission-white-long-run-and-teamclickfail-0919.md) 的待裁示）；是否要另立「遊戲不在前景時終止」的處理，等使用者決定。
- 目前 Nox 與腳本仍在此狀態，我不操作 Nox／排程器，由使用者手動復原。

## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
