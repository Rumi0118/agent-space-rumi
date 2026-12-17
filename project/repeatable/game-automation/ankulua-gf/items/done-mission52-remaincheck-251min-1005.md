# 10-05 Mission 52 單場 331 分鐘，`RemainCheck` 空等 251 分鐘（1,296 輪）

**狀態**：待辦（open）——純觀察，原因未知；**尚未讀 `GFMissionRemainCheck` 程式碼**
**發現日期**：2026-10-06（/game-log-review ankulua）

## 事實（log；Detail 還在本機）

- 主 log：`14:02:56 MissionRemainCheck tmp: 1329, Result: 88` → `14:02:57 RemainCheck, Use Time: 251min 7sec` → `14:02:59 x -- Mission 52, Use Time: 330min 59sec`；`15:16:52 AutoMissionGo, Use Time: 423min 17sec`；整輪 `Round finish 15:22:12, 484min 47sec`。對照：同日其他 Mission 52 約 20~26 分（10-04：19~26 分）。
- 起點：`09:51:44 Snapshot: GFMissionLongClickFail`、`09:51:50 Snapshot Alert with time: CombatMoniScheduleRun_Fail_0951`（排程執行步驟失敗；**截圖已被覆蓋，無法取得**）、`09:51:50 MissionRemainCheckWaitStart`。
- 之後 Detail 10:00~14:03 共 **1,296 次 `GFMissionRemainCheck Loop Round----`**（約每 13 秒一次），其餘只有 9 筆 `MissionBattleEnterLoading.png` 與少量 `LogFileCount`；**這 4 小時沒有任何其他事件**，期間 `ExitGame` 為 0。最後以 `Result: 88`（完成）自行結束。
- 兩個 log 都沒有 `Runtime Error`；**什麼結束了這個空等：未知**（可能是遊戲內戰鬥真的跑完，也可能是別的機制）。

## 對照（各自成項，不合併）

- 白圖長場（10-02、10-03、10-06；`RemainCheck` 約 80~110 分×3）：[done-mission-white-long-run-and-teamclickfail-0919.md](done-mission-white-long-run-and-teamclickfail-0919.md)。
- 10-05 20:00 另有一筆同名 `CombatMoniScheduleRun_Fail_2000`（截圖已看，白圖任務「回合 02」地圖，當場後續正常完成，33 分）——**同名快照不一定導致長等待**。

## 未做

- 讀 `GFMissionRemainCheck`（`GirlsFrontlineMissionFunction.lua:218`）：輪詢內容、回傳碼 88 的條件、有沒有以時間／無進度為依據的出口。
- 查 09:51 當下遊戲畫面（無截圖）；是否與 Nox 狀態有關（無對時資料）。

**disposition**：open。


## 2026-10-19 追加：第二次「ScheduleRun_Fail → RemainCheck 空等」（/game-log-review，查到 22:38）
- 10:43:02 Mission 52 開始（腳本仍是 10-18 12:34 載入的舊碼，今天 Detail 無任何 `DataFile read`，隊伍仍用舊的 Team1／Team2：`GFMissionTeamIn Start, TeamIn: Team1.png`、10:46:17 `GFChangeInSpeGun_GunChangeTeam2Leader.png_fail_1046`）。使用者在 10-18 已把 1~4 隊改為後勤、52 改 7/8，所以舊碼進的是現在的後勤隊編號（事實：隊伍編號對不上；是否為本次卡住的原因未證實）。
- 10:49:53 起 `GFMissionLongClick`／`TeamClickFail`，10:52 起每約 2 分鐘一次 `GFMissionLongClickFail`（`Detail\GirlsFrontlineGFMissionLongClickFail.png` 12:52:07 那張是**全白畫面**）；11:36、11:56、12:13、12:32 `GFMissionScheduleStep_Fail`；12:52:23 `GFMissionScheduleRun, Use Time: 19min 42sec` ＋ `CombatMoniScheduleRun_Fail_1252`。
- 12:52:23 進 `MissionRemainCheckWaitStart` → `GFMissionRemainCheck Loop Round` 每約 9 秒一輪（`GFHelpMode`／`CancelSet`），22:37 仍在跑（最後一小時 391 輪）。主 log 12:52 之後沒有新行，只有 Detail 在記。約 10 小時無進展。
- 與 10-05 那筆（331 分、起點有 `CombatMoniScheduleRun_Fail`）起點特徵相同；那次自行結束，這次尚未結束。**未讀 `GFMissionRemainCheck` 原始碼，不知道它的離開條件。**
- 22:39 Detail 下有一張 `223911_*.p.png`，內容是 PC 桌面（無 Nox 視窗），不是 GF 畫面，不能當 GF 證據。

## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
