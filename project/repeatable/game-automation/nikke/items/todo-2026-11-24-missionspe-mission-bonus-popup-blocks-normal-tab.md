# MissionSpe 的 mission 段沒跑成功：「加成獎勵」彈窗蓋住關卡列表（11-24 05:25）

> 2026-11-24 /game-log-review nikke（使用者：「今天missionspe的mission沒有跑成功，處理重點是讓問題往後不再發生」）。review 只記錄與提構想，未改程式碼。

## 事實（log＋截圖）
- 05:25:36 `MissionSpe_Start mission` → 05:27:36 `Failed: MissionSpeSkyNormal.png`（wait 30s）→ 05:27:42 `Failed: MissionSpeSkyRepeat.png` → 05:27:49 `Failed: 1778204300605.png` → 05:27:55 `MissionSpe_mission not run`（程式往下跑挑戰、簽到）。
- 失敗截圖 `Detail\052736_P(MissionSpeSky.png`、`052742_...`、`052749_1778204300605.p.png`：三張相同，畫面是活動主頁（左上「創情活動」，不是「活動關卡」列表）被「加成獎勵」彈窗蓋住（含加成獎勵妮姬列表與右上 X）。因此 Normal 頁籤、重複圖示、後面的鈕都被擋，等多久都找不到。
- 今天同一段前面：05:22:25／05:22:31 PersonalChallenge 前置失敗（已知 `1722408019183`）、05:24–05:25 `PersonalChallengeNew_retry enter 1/2/3`。

## 不能說
- 彈窗是怎麼被打開的：`MissionSpeStory2`（Enter 鈕）點擊用隨機點，`click_away` 只點 (100,100)（在遠端桌面空白處，不在遊戲視窗內）；沒有證據顯示是 Enter 點偏，也可能是進頁面時自動彈出。需要抓到「點 Enter 之前／之後」的畫面才能確定。
- 這個彈窗是否每天第一次進活動頁都會出現：11-23 05:34 同一段沒有 `mission not run`（有跑），但無截圖可比對。

## 分開記的另一個症狀（規則 3）
- 11-23 20:29:54 起同一段也 `mission not run`，但當時**沒有任何 Failed 行**（Repeat 找到了，`1778204311964.png` 那個條件沒找到），成因與今天不同，截圖已無，另案觀察。

## 構想（待 /game-fix 處理；依「前期做對」不調 timeout）
1. 點 Enter 之後立刻確認「到了列表頁」（Normal 頁籤存在）；不在就判斷是否被「加成獎勵」彈窗蓋住，是的話點它的 X 關掉再繼續（關彈窗是畫面上看得見的 X，不是新門檻）。
2. 先取證：下次單跑時在點 Enter 前後各截一張，確認彈窗從哪裡來，再決定是否還要改 Enter 的點擊方式。
3. 逾時規則 10：mission 段沒進列表時，要復原重試，不是記 `mission not run` 就往下跑（現況就是這樣放過）。

## 完成判準
- 排程日 log 連續出現 mission 段確認事件（有 Repeat 點擊並完成），且無 `mission not run`。

## simply-check（2026-11-24）
simply-1 | yes | evidence: 構想 1 對應 initiative「在前期把流程做對」與使用者「讓問題往後不再發生」；構想 2 對應 initiative「卡關就自己查證」；構想 3 對應 game-fix 規則 10 | deviation: （空）


## 2026-11-25 review
- 11-25 早班 `MissionSpe_Start mission`（05:40:34）→ `challenge`（05:44:44）：`MissionSpeSky` 系列與 `1778204300605`／`1778204311964` 都沒有 Failed（11-24 為 3 個）；`1778204322415` 1 次 Failed，與 11-24 相同。截圖 `054531_MissionSpeChalP`／`054548` 顯示已進挑戰關卡畫面。
- 只代表今天沒被「加成獎勵」彈窗擋住，不代表有修（沒做任何修改）；彈窗來源仍未知，保持觀察。

## 2026-11-29 /game-log-review（使用者：「Missionspe的mission今天沒有成功」，附圖＝活動關卡列表）只記錄
### 事實
- 11-29 `05:48:00 Start mission` → `05:49:29 Failed: 1778204300605.png` → `05:49:35 mission not run` → `05:50:51 challenge`。`Failed: MissionSpeSky*` 沒有（Hard 頁籤、Event 11 樣板都找到了，Repeat 已點）。
- 截圖 `Detail\054929_1778204300605.p.png`（05:49:29，與使用者附圖同一畫面）：活動關卡列表（Hard 頁籤亮、Normal 暗；Event 09/10/11/12 全「Clear」，09 與 11 有蛋形循環圖示）；右上票數 5/5；**沒有展開 Event 11 的快速戰鬥面板**，也**沒有「加成獎勵」彈窗**。所以不是 11-24 那個彈窗成因，是「點了 Event 11 列之後面板沒出現」。
- 同天對照：11-28 05:34:25 Start mission → 05:37:03 challenge（無 not run，成功）。11-28 21:12:02 Start mission → 21:13:33 `mission not run`，**無任何 Failed 行**（300605 找到、`1778204311964` 的 exist 沒找到）；當天早場已用掉票，按鈕灰屬 OPERATION-DETAILS 載明的預期情況，與今天不同（規則 3，分開看）。
### 不能說
- 為什麼點了 Event 11 列面板沒開：沒有點擊前後的截圖，log 沒有 Repeat 步驟的結果行（`pic_click` 找到即點，不論有沒有真的開面板）。可能是點到列的位置不會觸發、面板動畫比 `delay=10` 慢、或點擊吞掉；無證據排序。
- 5/5 票是否可用：圖上 5/5，但沒有面板，無法看按鈕狀態。
### 構想（待 /game-fix；每條對應來源）
1. Repeat 點擊後確認「面板已展開」（`1778204300605` 即為面板上的鈕）；沒展開就重點 Event 11 列再試——對應規則 10（逾時只能復原重試）與 11-24 item 構想 3。
2. 先取證：下次單跑在 `pic_click(MissionSpeMissionRepeat…)` 前後各截一張（OPERATION-DETAILS「驗證方法」既有做法），看點擊位置與面板出現時間。
3. 11-24 原構想 1（關加成獎勵彈窗）今天沒有證據支持，保留但不是今天的成因。

## 2026-11-29 晚場 /game-log-review（第二次）
- 晚場 `20:32:58 Start mission` → `20:34:26 Failed: 1778204300605.png` → `20:34:33 mission not run`；截圖 `Detail\203426_1778204300605.p.png` 與早場 05:49:29 **同一畫面**：關卡列表、Hard 頁籤亮、票數 5/5、沒有展開面板、沒有彈窗。
- **11-29 兩場 2/2 重現**（早 05:49、晚 20:34），同一失敗點；對照 11-28 早場 05:34 成功。不是偶發。票數兩次都是 5/5（未消耗），所以不是「票用完」。
- 「11-26 活動更新換樣板、11-27 改 Event 11 列」之後，11-28 早場成功、11-28 晚場 `not run`（無 Failed，按鈕灰屬預期）、11-29 早晚 Failed——還沒有證據說明 11-28 早場成功與 11-29 失敗差在哪（沒有 11-28 早場點擊前後截圖）。

## 2026-11-30 /game-fix 結果
- 根因（實測確認）：Event 11 列那步 `click_away=True` 在 delay=10 後點 (100,100)，把剛展開的面板關掉。拿掉後單跑面板展開、快速戰鬥有點到（00:47～00:54 單跑，無 Failed、無 mission not run）。
- 改法：新函式 `MissionSpeMissionNew()` 已接進 `MissionSpe()`；面板沒展開則 BackTitle 重來（規則 10）。最終版 01:02 單跑：面板展開、無 retry、無 1778204300605 Failed（`mission not run` 因票已用掉，屬預期）。
- 尚缺：**最終版用新票的確認**——等 11-30 04:xx 排程早場看到 MISSION 段無 Failed／無 mission not run 才算確認（規則 7）；之後連續 5 個排程日觀察（規則 11）。運作細節已寫入 runtime/OPERATION-DETAILS.md。

## 2026-11-30 早場 live 確認（/game-log-review）
- 11-30 早場 05:44:06 `Start mission` → 05:47:59 `challenge`：這 3m53s 內**沒有** `Failed: 1778204300605.png`、沒有 `mission not run`、沒有 `mission panel not open, retry`；`1778204322415.png` 也無 Failed → 面板展開、快速戰鬥按鈕有點到。這是最終交付版用新票的第一次排程確認（規則 7 的確認事件，只有 log、沒有畫面截圖）。
- 規則 11 觀察：11-30 為第 1 個排程日（還差 4 天）。晚場 11-30 尚未發生。

## 2026-12-04 /game-fix --all nikke 現況
MISSION 段自 12-03 起 `mission end date skip`（`MissionSpeMissionEndDate`），下一次 MISSION 更新前沒有可觀察的執行。12-04 05:34:07 `1778204322415` Failed 出現在 challenge 段，對應未接線的 `MissionSpeQuickBattleNew`。

## 2026-12-06 /game-log-review
- MISSION 段 06:24:25～06:24:50：快速戰鬥→MAX→確認→關閉 全部 Found，無 `mission not run`。實際場數沒有畫面可確認。
- 挑戰段 06:26:33 `new challenge` → 06:26:43 `Failed: 1778204322415.png`（`062643_1778204322415.p.png`：1-2 CHALLENGE 面板只有「進入戰鬥」可按，沒有次數視窗）→ 06:26:47 點到 `1778985410326`。多耗約 10 秒；10 秒後就開始返回大廳，該場是否打完沒有畫面可確認。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 無 mission not run 回報；挑戰段 wait Failed 依 AGENT.md 3b 為預期。
