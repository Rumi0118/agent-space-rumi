# 部署梯隊的編輯畫面一直出不來，仍按開始作戰被擋（11-18 14:56、17:06 起）

來源：使用者 2026-11-18 17:56 看畫面反映「梯隊還沒部署好就想進入戰鬥被擋住」。連結：[mission-white 長跑 item](done-mission-white-long-run-and-teamclickfail-0919.md)（同樣出現 `TeamClickFail`／`GFMissionLongClickFail`）。

## 2026-11-18 第 17 輪記錄

### 事實
- 地圖是「回合 00」的部署前準備畫面（使用者先前說明）。截圖 `GFMissionTeamInStartTimeout.png`（17:30:33）與 `GFMissionLongClickFail.png`（17:56:16）都顯示彈窗「我方總部必須部署小隊！」＋ 關閉鈕；背景「開始作戰」鈕在畫面右下。
- 原始碼 `GirlsFrontlineMissionFunction.lua`：
  - `GFMissionTeamClick`（351–365）迴圈等 `MissionTeamEdit.png`，最多 6 圈，每圈 `wait(10)`＋點 `TeamInMapBaseClick`／`TeamInMapNotHeavy`／`TeamInMapTeamDetail`＋`GFMissionLongClick()`；仍沒有就 `Snapshot("TeamClickFail")`、回傳 0。
  - `GFMissionLongClick`（335–349）每圈 `exists("MissionTeamEdit.png",10)`，6 圈都沒出現就存 `GFMissionLongClickFail`，一次約 1.5～1.9 分鐘。
  - `GFMissionTeamIn(…,1)`（386–433）：沒有 `MissionTeamEdit` 就只點 `TeamInMapBaseClick`／`NotHeavy`，60 秒後存 `GFMissionTeamInTimeout`；接著 `Start==1` 的迴圈點 `MissionStartCombat`，60 秒內沒走到 `MissionEndRound` 就存 `GFMissionTeamInStartTimeout`、回傳 false。
  - 所以「沒部署就按開始作戰」是 `GFMissionTeamIn` 在第一段逾時**之後仍照常進第二段**所造成；彈窗出現後 `MissionStartInfoClose` 兩張樣板是否匹配彈窗的關閉鈕，截圖上看不出，未驗證。
- 兩段發生區間（主 log）：
  1. 14:56:55～15:08:58（Mission 66，Team11）：前面 14:56 起連續 `LongClickFail`×6（14:56、14:59、15:00、15:02、15:04、15:06），15:06:21 `TeamClickFail`（11min 35sec），15:07:31 `TeamInTimeout`，15:08:53 `TeamInStartTimeout`，15:08:58 `Mission 66, Use Time: 37min 33sec`、`Alert GFMissionTeamInStartfail_1508`，隨即重新 `Mission Start: 66`。之後 15:09 起主流程繼續，16:00 起 BackupMission 正常。
  2. 17:00:26 白色任務 `White step: 1` 起：17:06:55 起 `LongClickFail` 每約 2 分鐘一次；17:13:24 `TeamClickFail`（Team9，12min 54sec）＋17:14:34 `TeamInTimeout`；17:28:06 `TeamClickFail`（Team11，11min 25sec）＋17:29:25 `TeamInTimeout`＋17:30:37 `TeamInStartTimeout`（2min 20sec）＋17:30:44 `No Mission Team,error.`；17:32 起 `LongClickFail` 繼續；17:48:06 `GFMissionScheduleStep_Fail`（17min 27sec）；至 17:56:20 仍在 `LongClickFail`（17:00 起共 29 筆）。
- `GFMissionTeamClickFail`（17:28:02）與 `GFMissionTeamInTimeout`（17:29:22）截圖：畫面為「任務簡報」面板（任務目標／評價條件，左側有介面說明、報酬列表、優勢人形、設置），蓋在回合 00 地圖上；沒有梯隊編輯畫面。
- 14:20 與 14:03 同一個 Mission 66、同一個 Team11 的 `GFMissionTeamIn` 沒有逾時（14:20:49 完成），14:31 起同任務再進時才開始出問題；中間插入 14:35～14:52 賣槍／強化的 BackToTitle 繞路。
- 這兩段的截圖檔名不帶時間（`TeamClickFail`、`GFMissionTeamInTimeout` 等後寫覆蓋前寫），主 log 只能對時間，畫面只剩最後一次。

### 不能說
- 為什麼 `MissionTeamEdit.png` 沒出現：不知道是樣板圖不符、任務簡報面板擋住、點到別處、還是點不到總部。（兩個畫面的簡報面板是誰打開的、何時打開，沒有證據。）
- 14:56 與 17:06 兩段是否同一成因；Mission 66 與白色任務的地圖是否都有 `TeamInMapBaseClick` 圖案。
- 17:56 之後是否自行恢復（記錄時仍未結束）。
- 不確定 `MissionStartInfoClose` 是否能關掉「必須部署小隊」彈窗。

### 待裁示
- 這是目標中的「逐項查成因」。選項：
  1. 走 `/game-fix`：只加診斷（`TeamClickFail`／`GFMissionTeamInTimeout` 截圖加時間戳、`GFMissionTeamClick` 每圈存一張，確認每圈畫面是任務簡報、彈窗還是編輯畫面），不改流程。
  2. 在 `GFMissionTeamIn` 第一段逾時（沒進編輯／沒部署）時不再進第二段點開始作戰，改走復原重試（game-fix 規則 10：逾時只能重試、不得跳過）。
  3. 先不動，等觀測截圖。
- 現況（17:56）腳本仍在這個迴圈；是否由使用者手動處理由使用者決定。

## 裁示結果（2026-11-18）
- 使用者選「先加診斷截圖 (Recommended)」：不改流程，只讓 GFMissionTeamClick／GFMissionTeamIn 逾時處存帶時間的截圖（並考慮 GFMissionTeamClick 每圈存一張）。決定：fix（僅診斷），另走 /game-fix；『逾時改復原重試』本次不做。待裁示段已裁示。


## 2026-11-19 01:52 第 17 輪續：使用者回報「同樣狀況現在又出現」

### 事實
- 完整 log 在 `0AutoLog\Detail\GirlsFrontline_Nov_18/19.txt`（`0AutoLog` 的同名檔是精簡版，到 22:25 沒有後續行）。
- 這是第三段（Mission 66 14:56、白色任務 17:00～18:44 之後）：
  - 17:00～18:44 白色任務：LongClickFail 持續，18:43:34 `MissionRemainCheck Result: 89`、18:44:04 `Mission white, Use Time: 119min 18sec`，自行結束。
  - 19:46:15 白色任務走 `PosiRunError`（另一條，不併入）。
  - 20:37:24 白色任務 `White step: 1`：20:50:13 `TeamClickFail`（12min 44sec）→ 20:51:23 `TeamInTimeout` → 21:05:48 `TeamClickFail`（12min 25sec）→ 21:07 `TeamInTimeout`／21:08:21 `TeamInStartTimeout`／21:08:28 `No Mission Team,error.` → 之後 `LongClickFail` 與 `GFMissionScheduleStep_Fail`（21:27、21:47、22:06）→ 22:25:50 `CombatMoniScheduleRun_Fail`。
  - 22:25:52 `MissionRemainCheckWaitStart`，此後 Detail 只有 `GFHelpMode Start/End`、`CancelSet`、`GFMissionRemainCheck Loop Round----` 重複，到 01:52:39 為止約 805 圈（每圈約 17 秒），沒有 `MissionRemainCheckWaitFinish`。
- 最後一張 `GirlsFrontlineGFMissionLongClickFail.png`（22:25:39）：仍是「我方總部必須部署小隊！」彈窗（回合 00）；此後沒有新截圖，所以 22:25 之後畫面沒有證據，現況畫面只有使用者看到的。
- 排程器 `Tick skipped (hour < 4)`：00:03 後到 04:00 不會再觸發新的 Ankulua；目前 GF 腳本仍在同一圈迴圈。
- 原始碼 `GirlsFrontlineMissionFunction.lua:289–292`（`GFMissionRemainCheck` 的 while 內）：
  ```
  if (os.time() > (Time+180))then ExistClickRandom("MissionBattleDieOut.png",0)
  elseif (os.time() > (Time+1200))then Snapshot(...)
  elseif (os.time() > (Time+TimeLimit))then returnnum=89; break;
  end
  ```
  這是 if／elseif 串：進入迴圈 180 秒後第一個條件永遠成立，後面兩個（1200 秒截圖、`TimeLimit=1680` 秒設 89 並離開）不會被執行。因此這個 while 只能靠圖片匹配（`CombatMoniSchedule` 讀到剩餘次數、`MissionStartCombat`→90、`CombatIcon`→89、`GFCancelSet(0)` 等）離開。
- `MissionStartCombat.png` 在這個清單中 click=false，找到才 `returnnum=90` 離開；「必須部署小隊」彈窗上，`MissionStartInfoClose`／`MissionStartInfoClose2` 是否有匹配、`MissionStartCombat` 是否被彈窗遮住而匹配不到，沒有驗證。

### 不能說
- 目前畫面是不是又停在「必須部署小隊」彈窗（22:25 之後無截圖，只有使用者的描述）。
- 迴圈為什麼 3.5 小時都沒有任何一張圖匹配。
- 17:00～18:44 那次是靠哪一張圖離開（log 只寫 Result 89）。
- 時間上限分支不可達是否就是這次卡住的原因：它只解釋「為什麼沒有逾時出口」，不解釋「為什麼畫面沒進入戰鬥」。兩件事分開看。

### 待裁示
- 這是目標中的「逐項查成因，決定修／接受／延後」。上一輪已裁示先加診斷截圖；這輪新增一個原始碼事實（時間上限不可達）。選項：
  1. 診斷截圖照原裁示做，另外在 `GFMissionRemainCheck` 把 `elseif` 改成各自獨立的 `if`，讓 1200 秒截圖與 1680 秒離開真的會執行（離開後走既有的 89 流程 `GFMissionRunningClose`＋`GFTitle`，是復原重試，不是跳過）。
  2. 只照原裁示加診斷截圖，不動時間上限。
  3. 先不動。
- 現況（01:52）腳本仍在迴圈；是否手動處理由使用者決定。

## 裁示結果（2026-11-19）
- 使用者選「只加診斷截圖」：維持 11-18 裁示，不動 GFMissionRemainCheck 的 elseif 時間上限。決定：僅診斷（另走 /game-fix）；elseif 不可達列為已知事實、defer。待裁示段已裁示。

## 2026-12-08
- `GirlsFrontlineMissionFunction.lua` 四個失敗截圖（LongClickFail／TeamClickFail／TeamInTimeout／TeamInStartTimeout）改為帶時間戳，不再互相覆蓋。下次失敗時看圖定成因。
