# 白圖任務（Mission white）單次耗時 5 小時 38 分，且 19:22 起 TeamClickFail 連發

**狀態**：待辦（open）——**純觀察，尚不知是否異常**
**發現日期**：2026-10-02（/game-log-review ankulua）

## 事實（log＋已看截圖）

1. 第 1 場白圖：`18:10:15 x -- Mission white, Use Time: 337min 52sec`（`AutoMissionGo` 337min 56sec）。其間 `RemainCheck` 三次各 85min 38sec（14:42:46）、86min 33sec（16:12:21）、108min 17sec（18:03:29，`tmp: 293, Result: 88`）。整輪 `Round finish, Use Time: 389min 30sec`（18:16:12）。對照其他關：Mission 52 約 20~25 分、66 約 30 分、81n 約 36~45 分。**10-02 之前的 log 沒有 white 任務紀錄可比，不知 5.6 小時是否為此活動關卡的常態。**
2. 第 2 場白圖（`Today white Fight: 1/4`，19:09:11 開始）：
   - 19:13:12~19:14:28 `EnterWhite NoMissionEnter` ×3＋`EnterWhiteTitleResult`，約 2 分鐘後 `EnterWhite Mission`，進入成功。
   - 19:15 `TeamIn: Team9.png` → 19:17:54 `GFMissionLongClickFail` → 19:18:23 `TeamIn: Team11.png`（19:18:52 `No Team, swipe down`）→ 19:19:39 `GFMissionTeamIn Start Mission`。
   - **19:22:44、19:25:18、19:27:58、19:30:56 四次 `TeamClickFail`**，每次 `GFMissionTeamClick` 耗時遞增（2min26→2min32→2min49）、之後 `FillBattleTeam: MissionStep.png`，Detail 顯示每 ~25 秒一組 `GFMissionLongClick`（約 10 秒）＋`ExistClickAway: MissionStep.png`。截至 19:33 仍在重複。
   - **畫面（已看，`runtime/evidence/2026-10-02-log-review/1930_TeamClickFail_whitemap.png`）**：戰鬥地圖「回合 01」「計畫模式」，第 9 隊在指揮部、第 11 隊已部署，行動點數 04——**不是**隊長彈窗，是地圖部署階段。
3. 同日較早的白圖流程是否也有 `TeamClickFail`：10-02 全日 `TeamClickFail` 共 6 筆，其中 4 筆是 19:22~19:30 這一串，其餘 2 筆發生在較早時段（**未逐一對照**）。

## 不能下的結論

- 不能判定 19:22 起這一串是「正常的白圖部署步驟」還是「新的卡點」——兩種都吻合現有證據。**需要下一輪（約 19:45 後）log 看是否推進到戰鬥中**。
- 與 10-01 12:56~13:12 前兆（`LongClickFail` 連發＋`TeamClickFail`）型態**相似**，但這次畫面證實不是缺隊長；是否同一機制未知。

## 待使用者決定

- 白圖任務單場數小時是預期嗎？
- 要不要在這段繼續被動觀察，等下一次例行 review 再判斷？

## 後續結果（2026-10-03 例行追蹤，log 已驗證）

- 19:22~19:30 那串 `TeamClickFail` **自行結束**：第 2 場白圖 `19:36:02 Mission white, Use Time: 26min 51sec` 完成。
- 之後 5 場白圖耗時 **23min 58sec（20:19）、23min 17sec（21:00）、26min 17sec（21:47）、26min 54sec（22:33）、27min 14sec（23:28）**；全部正常完成。
- 因此第 1 場 **337min 52sec 是離群值**（其他 6 場約 23~27 分），當時三次 RemainCheck 各 85~108 分鐘；原因**仍未查**（可能是卡住或重試，與「白圖本來就慢」不符）。19:22 的 TeamClickFail 連發**不是**卡死。

## 更新（2026-10-04 review）——**337 分鐘不是離群值，10-03 又出現一次**

- 10-03 `18:40:16 x -- Mission white, Use Time: 331min 14sec`，三次 `RemainCheck` 各 **83min 26sec（15:13）、111min 44sec（17:08）、81min 54sec（18:34）**，整輪 `Round finish` 357min 33sec（18:47）。與 10-02 的 337min 52sec（85/86/108 分）型態一致。
- 同日較早的白圖：11:48（26min 23sec）、12:39（26min 46sec）都正常。→ **「白圖偶爾一場要 5.5 小時、其餘約 26 分鐘」連兩天重現**，不是偶發；原因仍未查（可能與關卡內某階段的 `MissionRemainCheck` 等待有關，**未驗證**）。
- 這 5.5 小時不是 `GFTitle` 卡死（沒有 ExitGame 密集），log 裡是 `GFMissionRemainCheck Loop` 正常輪詢到 `Result: 88`。

## 更新（2026-10-06 review）

- 白圖單場耗時：10-02＝337 分、10-03＝331 分、10-04＝無（4 場 30~35 分）、10-05＝無（4 場 27~35 分；當天的 5.5 小時長場是 **Mission 52**，見 [done-mission52-remaincheck-251min-1005.md](done-mission52-remaincheck-251min-1005.md)）、**10-06＝297 分**（03:25:01；`RemainCheck` 87／80／73 分×3，Detail 顯示 `MissionRemainCheckWaitStart` 三次，中間夾 `WaitClickRandom: CombatMoniScheduleRun.png`）。→ 「某一場拖 5 小時」**不是每天都有、也不固定在白圖**；10-02、10-03、10-06 為白圖，10-05 為 52。原因仍未查。

## 2026-10-15 觀察（純事實）
- Mission white 的 RemainCheck 單次長：00:46 結束 131min22sec（tmp 314）、02:55 結束 124min15sec（tmp 336）、04:25 結束 85min24sec（tmp 286）；07:51 `Mission white, Use Time: 612min 18sec`、AutoMissionGo 612min。與 10-15 04:51 起「系統 UI 沒有回應」停滯同段時間，因果未證實。

## 2026-10-20 追加（game-log-review 第三輪）

事實：
- 白圖 5 場（Mission Start: white）耗時：12:37 起 41 分；14:09 起 **266 分 15 秒**（至 18:35）；19:26 起 42 分；20:48 起 30 分；21:51 起進行中（至 22:30 仍有 RemainCheck）。266 分那場為離群值（其他 30~42 分）。
- 266 分那場：14:46 起 RemainCheck 迴圈 3600+ 行（`MissionBattleEnterLoading.png` 221 次、`MissionBattleEnd.png` 49 次、`MissionBattleDieOut.png` 47 次、`CombatMoniScheduleEndRun.png` 74 次）；16:43 `RemainCheck 113min35sec tmp 342 Result 6`（White step 7，Mission Get Round 38）；18:16:19 `tmp 276 Result 89`（`RemainCheck 87min54sec`，`Fight error, force end`，GFCancelSet 命中 `Cancel2.png`）。
- 18:16 截圖 `Wait_CombatMoniSchedule.png_1816`：地圖回合 66，畫面為「是否中斷計畫？」對話框（取消／確定）；`Cancel2.png` 是其「取消」按鈕。
- 12:37 場：Round 2 時 `TeamIn: Team7.png` 在 13:11:49 `WaitClickRandom` 後 13:12:30 `No Team, swipe down`、13:12:47 `Wait_Team7.png_1312` 快照；13:16:20 `TeamClickFail`；Team12 TeamIn 2 秒；13:17:53~13:18:51 `Result 2` ×6 → `MissionAutoGo Run Fail break`。19:26 場同型態（20:00:20 Team7 → 20:01:25 `Wait_Team7.png_2001` → 20:05:11 `TeamClickFail` → 20:06:54~20:08:36 `Result 2` ×6）。14:32 與 22:14 的 Team7 TeamIn 沒有 Wait 失敗。
- `TeamIn: Team7.png` 在 10-14~10-18 次數為 0，10-20 才出現（Mission 52 用 11 次含白圖流程 4 次）。同日 `RunFail`：10-14 3、10-15 4、10-16 2、10-17 0、10-18 4、10-20 2。

不能說：
- 不能說 Team7 Wait 失敗與隊伍 7/8 重編有關；不能說 266 分是卡住或正常長戰鬥；不能說 18:16 的「中斷計畫」對話框是誰觸發的（沒看對話框出現前的畫面）。
- Result 89 同機制（GFCancelSet 命中 Cancel2）也出現在 Mission 52 10-20 08:12（見 done-team-reassignment-1018.md），那次沒有截圖，不確定是否同一對話框。

待裁示：
- 是否在 RemainCheck 的 GFCancelSet 命中時存一張截圖（只截圖，不改判斷）以確認對話框內容；白圖 TeamIn Team7 的 Wait 失敗是否另開 item 追（目前併在本檔）。


## 2026-10-22 追加：10-20 12:37 → 10-22 00:24 白色流程 run 分類（/game-log-review 第四次）

### 事實
- 白色任務 run 依結束方式分兩類：
  - Team7 Wait 失敗類（Team7 Wait snapshot → TeamClickFail → Result 2 ×6 → `MissionAutoGo Run Fail break`）：10-20 12:37（41 分）、10-20 19:26（42 分）、10-21 20:40（38 分）。
  - 走到 step 7 的長 run：約 266／329／335 分（RemainCheck 72–110 分、`Mission Get Round` 36–39），結尾 Result 88，隨後 Result 89 tmp 0（CombatIcon）。
- 因此 23–30 分鐘的 run 是提早結束，不是正常時長；先前寫的「其他 run 約 23–27 分、337 分為離群」需更正，目前資料不支持。
- 新症狀（與上列分開）：Step 2 在 FriendHelp 後反覆 `GFMissionScheduleStep` + `ExistClickRandom: Cancel.png`，直到 `Battle MissionSpe12Step28 fail`（28 步上限）。出現兩次：10-20 20:48 起（21:18:41 fail，約 30 分，maxstep 2）、10-21 21:37 起（22:06:24 fail，約 29 分，maxstep 2）。10-21 該段每循環約 17 秒。
- 10-21 22:34 起的白色 run：10-22 00:22:24 `MissionRemainCheck tmp: 237, Result: 90`（RemainCheck 58 分，AutoMissionGo 108 分，`White step: 0`，`Mission Get Round: -999999`）。尚未查該 run 的前後截圖。
- 截圖佐證：10-21 21:56:45 `Wait_BattleFriendHelpSelectCheck`（友軍選擇列表，tab 7/8/10/12/13/14）。

### 不能說
- 不能說 Team7 Wait 失敗與 10-18 起的 7/8 隊重新分配有關（無證據）。
- 不能說 Step 2 迴圈與 Team7 Wait 失敗同因（兩者結尾不同，分開記）。
- 不能說 Result 89 tmp 0（CombatIcon）是正常返回（未確認）。
- 不能說 Result 90 的 run 異常或正常（未查）。

### 待裁示
- 是否要對 Step 2 的 ScheduleStep/Cancel 迴圈加診斷截圖（需授權才改 Lua）。
- 是否要查 10-22 00:22 Result 90 那一輪的截圖。


## 2026-10-23 追加（review 10-22 12:54 → 10-23 09:39）：白色 Step 2 卡約 7 小時（GFMissionLongClickFail ×233）

**事實**
- 10-22 19:03:44 白色流程開始（今日 0/4）；19:26:10 `GFSpeMissionWhite Step 1 end`，19:26:57 `White step: 2`，19:27:12 `PicFound: MissionWhiteCheck02.png`。
- 19:35:31 起每約 1.5–2 分鐘一筆 `Snapshot: GFMissionLongClickFail`＋`GFMissionLongClick, Use Time: 1min 3x sec`，一直到 10-23 02:16:30，共 233 筆；其間每約 17–22 分鐘一張 `GFMissionScheduleStep_Fail_<HHMM>.png`（19:54、20:15 … 02:16，共 15 張）。
- 02:16:42 `Battle MissionSpe12Step28 fail`、`GFMissionScheduleStep, Use Time: 17min 17sec`、`x -- Mission white, Use Time: 432min 58sec`、`AutoMissionGo, Use Time: 433min 4sec`，之後 `Today Fight: 0`。02:20 `BackToTitle`→ `MissionRunningGary`；本輪結束於 03:31:52（Round 549 分）。
- 截圖（已開 19:54、02:16 兩張）：兩張都是「友軍選擇」視窗（左側梯隊 7/8/12/13/14），畫面內容（含「夜痕夜痕獸 最後上線：23分鐘前」「時之輪 最後上線：2小時前」）**兩張完全相同**，相隔 6 小時 20 分。
- 同日 15:47 與 16:46 的白色流程（各 33、32 分）與 10-22 19:03 同流程前段相同（Result 90 → Team9 → Team11 → Result 0 …）且正常結束（Round 67–68 分），沒有 LongClickFail。
- 與既有記錄比較：10-21/22 先前的 Step 2 迴圈是 `MissionSpe12Step28 fail` ×2（短），這次是同一個 fail 訊息但歷時 7 小時、LongClick 重試 233 次。

**不能說**
- 不能說友軍選擇視窗為何出現／沒關掉；不能說畫面是否凍結（兩張截圖相同只是事實，可能是畫面沒變、也可能是截圖來源沒更新）；不能說與 10-18 後的隊伍變更有關；不能說 LongClick 的目標座標或圖是否錯。

**待裁示**
- 是否要看 `GFMissionLongClick` 的迴圈上限（233 次、433 分鐘仍沒有出口）與 Step 2 對「友軍選擇」視窗的處理——只讀碼，不改。是否要規劃另建新函式做上限／偵測試驗（須你允許，見 AGENT 規則 11）。

## 2026-10-25 追加（review 10-24 10:56 → 10-25 11:08）

**事實**
- 10-24 11:26:52 `Mission Start: white, today: 0/4` → 11:37:51 `MissionRemainCheck tmp: 0, Result: 90` → 11:43:20 `GFMissionTeamInStartTimeout`（`GFMissionTeamInStartfail_1143.png`）→ 11:41–12:43 `GFMissionLongClickFail` snapshot 約 44 張（每 ~80 秒一張）、`GFMissionScheduleStep_Fail` 11:58／12:13／12:28、`CombatMoniScheduleRun_Fail_1243` → 12:43:50 `MissionRemainCheck tmp: 0, Result: 89`（約 62 分後離開）。
- 13:15:52 白色再起 → 13:36:31／13:37:15 `GFMissionTeamSelFail_Team7`（`..._1336.png` 已開：梯隊選擇頁，選中梯隊 7，5 人彈藥 0/30、0/85… 糧 30/60）→ 13:44:48 Result 89 → 14:30:06 `Round finish, Use Time: 94min 3sec`。
- 14:47:36 白色第三次 → 15:00:46 `No Mission Team,error.` → 之後空轉迴圈，見 [todo-remaincheck-loop-game-offscreen-1024-1500](done-remaincheck-loop-game-offscreen-1024-1500.md)。

**不能說**
- 不能說梯隊 7 彈藥 0 是 TeamSelFail 的原因（截圖只顯示補給欄位數值，沒有比對點選動作）。
- 不能說 11:41 與 15:00 的卡住是同一原因。

**待裁示**
- 無（沿用先前節的待裁示）。
## 2026-10-26 追加（review 10-25 11:08 → 10-26 16:38）

**事實**
- 白圖 10-26 00:00 起（Team9／Team11／Team7／Team12／Team13 輪替），Step 1–6 於 00:07、00:14、00:22、00:34、00:40、00:45:54 結束；Step 2 與 Step 3 各有一次 `GFMissionLongClickFail`（00:02、00:16），00:17:12 `GFMissionTeamSelFail_Team7`（後續 00:17:48 `GFMissionTeamIn` 完成）。
- **00:45:54 `BattleFriendHelpWhite Step 6 end.` 之後無下一個步驟**：Detail 00:45:54 `MissionRemainCheckWaitStart` → 02:36:48 `MissionRemainCheck tmp: 357, Result: 6`（`RemainCheck, Use Time: 110min 55sec`）→ 02:36:51 `White step: 7`、`Mission Get Round: 39`（先前為 3）→ 02:40:16 `Today Fight: 0 ,Mission white Fight: 0` → 03:33:54 `tmp: 265, Result: 90`、`Mission not start, force end.`（`RemainCheck, Use Time: 53min 38sec`）。
- 這段窗內（00:45–03:47）Detail 共 3895 行：`CancelSet Start/End` 各 682、`GFHelpMode Start/End` 約 662、`GFMissionRemainCheck Loop Round` 620、`ExistFindPicAll: MissionBattleEnterLoading.png` 200、`MissionBattleEnd` 58、`MissionBattleDieOut` 40。
- 03:42:51 `ExitGame Start`（`GFTitleGFExitGame_0342`，尚未開）→ 03:46:48 `Mission white, Use Time: 236min 30sec`、`White step: 0`、`Round -99`、Result 89。
- 當日 14:11 另一場白圖：14:19 `Mission Get Round: 0`、14:26 R1、14:31 R2，14:36 `Wait_MissionStepCheckMove` 後 `RemainCheck` ×5（每 ~12 秒）→ 14:37:52 `MissionAutoGo Run Fail break`，`Use Time: 27min 5sec`。

**不能說**
- 不能說 Step 6 之後的 110 分／53 分是同一個卡點；`Mission Get Round` 從 3 跳到 39 的原因不明（不能直接視為戰鬥次數）。
- 02:37–03:33 窗內 `Today Fight: 0` 與 `MissionBattleEnd` 計數並存，未比對。
- 不能說與 10-24 15:00 的 `todo-remaincheck-loop-game-offscreen-1024-1500` 同因。

**待裁示**
- 是否要打開 `Detail` 內 01:00–03:30 的截圖（本機僅看到 `ArkLobbyProbe`／`BTTrace` 等 3 張）以確認此段遊戲畫面？

## 2026-11-02 追加（run 11，窗 10-26 16:38 → 11-02 21:56）

事實
- 白色任務 RemainCheck 長停滯每天 3～4 次（單次 ≥25 分，Use Time）：10-27 97／74／90／82 分；10-28 167／96／116／91 分；10-29 119／112／67 分；10-30 111／99／78 分；10-31 96／103 分；11-01 67／97／110／66 分；11-02 89（17:19）／102（19:06）／91（20:40）分。型態同 10-26：某個 White step N end 後 RemainCheck 空轉，Mission Get Round 一路數上去（11-02 15:50:16 Step 6 end → 17:19:15 為止 88 分 58 秒，Round 3→34；17:19 Step 7 → 19:06 102 分；20:40 結束 `White step: 0`／`Round: -99`），其間只有 CancelSet／GFHelpMode／MissionBattleDieOut 反覆。
- 11-02 13:30–13:37：白色 Step 2 end 13:31:39 → White step 3；13:33:38 `GFMissionLongClickFail` 快照、13:34:13 `GFMissionTeamSelFail_Team7`（截圖為第七隊選單 5 人齊，畫面正常顯示）；13:36:27 `Wait_MissionStepCheckMove` 截圖為白圖地圖「回合 02」、行動點數 1、執行計畫鈕在；13:36:58～13:37:56 RemainCheck 連 6 次 `tmp 0, Result 1` → 13:37:56 `MissionAutoGo Run Fail break`。之後 GFTitle／BackToTitle 循環；13:42:13 Round finish（44 分 48 秒）；13:50:49 ExitGame；14:17／14:38／14:54／15:02 四次 `GFTitleGFExitGame`（14:17 截圖：遊戲停在標題載入畫面 100%）；15:09 GFTitle 結束，15:12:35 白色 Step 1 再開。救援循環只此一句帶過。
- 11-02 20:49:41 Round finish 423 分 27 秒（13:46 起），20:53 下一輪。

不能說
- 不知道 RemainCheck 空轉時畫面實際狀態（未取樣該窗截圖）；與 10-26、10-22、10-24 案例是否同因未判定。
- 13:33 的 `LongClickFail`／`TeamSelFail_Team7` 與 Result 1 ×6 的因果關係未判定（TeamSelFail 截圖本身畫面正常）。

待裁示
- 這類長停滯每日 3～4 次、合計每日耗 4～6 小時，是否要在下次停滯期間於 RemainCheck 窗內補拍截圖（需改程式，須另行授權）。

## 追加（2026-11-08 run 13：11-06／11-07 停擺與長停滯）
- 第一個停止點：11-06 17:55:58 `GFMissionTeamIn, Use Time: 0min 33sec`（Team9 白色任務）為最後正常推進；之後 17:56–23:13 主 log 與 Detail 皆零行（約 5 小時 17 分），23:13:30 `Script Load`，23:32／23:47 ExitGame Start。靜默期間沒有 log，也沒有排程器 log 可查（本機只找到 CommuteWeatherApp／JComicDownloader 無關的 .log），畫面證據：無。
- 事實：11-06 03:29–07:21 `Round finish` 約每 29 分鐘一次，同時段每小時僅約 14 行（RemainCheck 停滯樣式）。
- 事實：11-07 03:06–03:58 出現 `GFMissionLongClickFail` ×38（每 1 分 20 秒一次）；03:14:33 `GFMissionTeamClick, Use Time: 9min 52sec` 並 `TeamClickFail` 截圖；03:30、03:45 `GFMissionScheduleStep_Fail`；其後 03:58 前仍有 LongClickFail。`GFMissionLongClickFail` 截圖是單一檔名（每次覆蓋），只剩最後一張（15:46）。
- 事實：11-07 最後一次 `Round finish` 16:16:16；18:12 之後 `GFMissionRemainCheck Loop Round----` 約 150 次／小時；`White step: 7 / Mission Get Round: 39` 於 20:45:08；11-08 00:21 仍在戰鬥偵測。
- 不能說：11-06 靜默 5 小時的原因（腳本凍結、Nox 或遊戲停住、排程器沒觸發）；11-07 18:12 之後是 RemainCheck 長停滯還是正常慢速進行；03 時 LongClickFail 與 TeamClickFail 的關係。
- 待裁示：11-06 靜默窗要不要補診斷（例如定期寫一行 heartbeat log）；11-07 03 時 LongClickFail 截圖是否改成帶時間（只加截圖、不改邏輯）。

## 裁示結果（2026-11-08）
- 靜默 5 小時：使用者選「加」→ 決定 fix（定期寫一行 heartbeat log，只加 log、不改邏輯），走 `/game-fix`。
- `GFMissionLongClickFail` 截圖：使用者選「改成帶時間」→ 決定 fix（只改截圖檔名，不改邏輯），走 `/game-fix`。
- 標題截圖其餘不逐張看：使用者選「等下次停擺再看」→ defer。
- 上方「待裁示」已裁示。

## 追加（2026-11-12 run 14：更正 11-06 夜間 29 分間隔）
- 事實：11-10 03:30–07:25 的每約 29 分鐘 `Round finish`，原始碼 log 為 `TimeLimit Wait 30 min`（04:02:52 `TimeLimit Wait 30 min`／`TimeLimit Wait Finish`／` Round finish `），是腳本設計的等待，不是 RemainCheck 停滯。11-08 03:36→07:28、11-09 04:41→07:06 同樣間隔。
- 更正：11-08 run 13 記的「11-06 03:29–07:21 每約 29 分鐘 Round finish（RemainCheck 停滯樣式）」與此同間隔；11-06 當夜未逐行確認是否同為 TimeLimit Wait，該句應降級為「待驗證，很可能是 TimeLimit 等待」。
- 事實：11-11 18:35 `Mission 52, Use Time: 25min 39sec`、`MissionRemainCheck Result: 88` 正常結束；11-11 全日每小時 306–871 行，無長停滯。
- 待裁示：無。

## 追加（2026-11-18 run 15）11-17 17:00 後短週期輪次與 GFMoniQuickError

**事實**
- 11-17 16:59 起每輪 `MissionRemainCheck tmp: 0, Result: 90`，隨後 `Snapshot Alert: PosiRunError`（17:00、18:06、19:37、20:56、21:45、23:xx、11-18 00:00），輪長約 44～88 分；log 同時有 `Today Fight: 17`、`BackupMissionGo` 全隊 `Running Disable`。`GirlsFrontlinePosiRunError.png`（00:00）畫面為地圖「回合 00」、右下「開始作戰」，地圖上沒有已部署部隊。
- 11-18 03:53:26 `Snapshot: GFMoniQuickError`（單次）；之後 05:07～07:03 每 29 分一次 Round finish（TimeLimit Wait 30 min 的設計等待）。
- 11-17 全日 Script Load 2 次（01:04）、ExitGame 48 行、無 Exception；11-17 03:34→04:02 Round finish 前有 195 分鐘長輪（11-18 03:34）。

**不能說**
- 不能說 PosiRunError 是「每日次數用完」造成：`Today Fight: 17` 與 Result 90 同時出現，但 Result 90 的含意與 17 是否為上限，本輪沒有回原始碼確認。
- 不能說 11-17 晚間的空轉是異常或正常設計。

**待裁示**
- 無（先補證據：回原始碼確認 Result 90／PosiRunError 的印出條件，下輪處理）。

**補充（2026-11-18，使用者說明＋原始碼確認）**
- 事實（使用者說明）：地圖「回合 00」表示已進到關卡開戰前的準備（部署）模式，戰鬥還沒開始。
- 事實（原始碼）：`PosiRunError` 由 `GirlsFrontlineMission.lua:459` 印出——`GFMissionAutoGo52e` 在 `GFCombatEnter("Mission",52,2)` 之後呼叫 `GFMissionPosiRun(52)`，回傳 false 即 `Snapshot("PosiRunError")`→`keyevent(4)`（返回）→`return`。`GFMissionPosiRun(52)`（行 210～）靠 `exists("Mission52e2Step3.png",5)` 抓定位點，5 秒找不到就不填座標、回傳 false。
- 所以 11-17 16:59 起的 `PosiRunError` 在 log 上對應「已進入準備畫面，但 `Mission52e2Step3.png` 5 秒內沒比對到」；比對失敗原因（畫面差異、定位點被遮、樣板失效）沒有證據。
- 這個出口是「返回後跳過」，不是重試；依 game-fix 規則 10（逾時只能重試）屬於待處理的違規出口，只記錄，不擴大改動。

**不能說**
- 不能說 `Mission52e2Step3.png` 失效或畫面改版：只看過 00:00 一張截圖，沒有與樣板圖比對。
- 不能說 Result 90 與 `Today Fight: 17` 的關係。

**待裁示**
- 是否讓我走 `/game-fix` 處理：先蒐集（比對該樣板與 PosiRunError 截圖，看定位點為什麼沒中），再決定是否把「跳過」改成「重試」。

**補充（2026-11-18，使用者說明 GFMissionTeamIn 的第二參數）**
- 事實（使用者說明）：`GFMissionAutoGo52e` 行 466 `GFMissionTeamIn(ChooseTeam[trainteam],1)` 的 `1` 表示部署完成後進入關卡（開始作戰）。
- 事實（原始碼 `GirlsFrontlineMissionFunction.lua:386-433`）：`Start==1` 時第二段迴圈反覆點 `MissionStartCombat` 等，直到看到 `MissionEndRound` 或 `Mission21EndCount` 才回傳 true；60 秒（`TimeLimit`）內沒看到會 `GFMissionTeamInStartTimeout` 截圖並 break，回傳 false，行 466 即 `return`（本輪任務放棄）。第一段迴圈同樣 60 秒逾時 `GFMissionTeamInTimeout` 後往下走。
- 順序：`PosiRunError`（行 459）發生在部署（行 461～）之前，所以截圖上沒有部隊、回合 00 是預期畫面；它失敗的只是定位樣板 `Mission52e2Step3.png` 沒中，尚未進到 `GFMissionTeamIn`。
- 這兩個逾時出口（行 392/414→466 return）也是「跳過」，同屬 game-fix 規則 10 的待處理出口，只記錄。11-06 17:55:58 第一個停止點 `GFMissionTeamIn` 與此函式同名，是否相關沒有證據。

## 2026-11-20 第 19 輪補記（11-20 09:06 → 22:01，Nox 重啟後第一個完整日）

**事實**
- 09:32:27 Script Load（Nox 全白空轉結束後恢復；誰重啟沒有 log 證據）。之後整輪正常推進，三個完整 Round finish：14:53、18:52、20:56。
- 從 09:32 起：`TeamClickFail`、`LongClickFail`、`TeamInTimeout`、`TeamInStartTimeout`、`PosiRunError`、`No Mission Team`、`ExitGameFail`、Exception、Change3Fail 全為 0；11-18 的「必須部署小隊」類症狀本日未出現。
- AutoMissionGo 本日跑過 Mission 81（11:07–13:01，4 輪，每輪 24～28 分）、52（16:01–18:36）、66（19:38–20:50，4 輪，11-18 14:56 出問題的同一任務／Team11 本日 4 輪正常）。RemainCheck 每輪 5～9 分鐘離開。
- 單筆異常（事實）：17:45:24 Mission 52 一輪 `RemainCheck, Use Time: 0min 38sec`，同時印 `Fight error, force end.`、Result 89，`Cancel find, break` → MissionQuit。尚未查成因。
- 其他：`CombatMoniFail*` 截圖 5 次、`FriendCallFail` 2 次、`GoInfoRoomFail` 2 次、`LivingRoom Click Good Fail` 15 次（14:24–14:37 一段）、14:53 Round finish 前 `Round finish 320min`（本日第一輪較長，含 13:03–14:41 LivingRoomGo 38 分）。
- 21:55:58 起白色任務入口（`EnterWhite`）：`Title` → `NoMissionEnter` ×4（截圖 `EnterWhiteNoMissionEnter4` 是「裂變鏈接」章節選擇畫面，難度「困難」，第二章 9/12、第三章 9/12）→ 21:57:29 `EnterWhite Mission.` → 返回標題 → 22:01:25 又 `EnterWhite Title.`；至 22:01 仍在循環，尚未進到戰鬥。本日 `Today white Fight: 0/4`。

**不能說**
- `EnterWhite` 找不到入口的原因未判定（章節畫面樣板、捲動位置、難度設定皆有可能，未驗證）。
- 17:45 那一輪 Fight error 的原因未查。
- 本日未再出現 TeamClickFail 系列，不等於 11-18 的成因已排除（只是同一 Nox 重啟後未重現）。

**待裁示**：無新增（診斷截圖的 /game-fix 仍待你說開始）。

## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。 `TeamClickFail` 仍有（最近 12-04:1），由 todo-team-not-deployed-start-blocked-1118 追蹤。
