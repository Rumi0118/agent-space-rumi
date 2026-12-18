# todo — 12-18 早班 PVPSpecial 戰鬥中 flow failed、卡 20 分且當天沒有特殊競技場戰鬥紀錄（2026-12-18 /game-log-review）

## 事實
- 04:57:46 `PVP_Special`、04:57:47 `detect Lobby` → 05:02:03 截圖 `050202_PVPSpecialFlowF.png`：畫面是特殊競技場戰鬥進行中（剩 2:36、雙方 BURST），不是清單／大廳。
- 05:02 → 05:17:27 只有 `detect RemoteList`×17／`unknown stage`×4；05:17:27 `ExitAPP`＋`BackTitle_WhileForceBreak` 重開（約 20 分）。
- 當天 log 沒有 `PVPSpecial_battle 1／2`（12-17 早班有 05:13、05:15）→ 特殊競技場 2 場沒打完；重開後 05:27 `PVPchampion_skip locked`。
- 04:49:58 `PVPNew_Start` → 04:51:35 `Finish` 正常；`PVProokie` 5 場 04:55:58 完成。

## 成因（待證）
- 「戰鬥中被判 flow failed」：可能是戰鬥時間比等待久、或戰鬥畫面不在流程 state 內；未驗。與 12-16 PVPNew 空轉（`todo-2026-12-17-pvpnew-offseason-no-exit-lost-whole-day.md`）分開記，不合併。

## 待做（走 /game-fix）
- 在 PVPSpecial 流程加「戰鬥中」state（等戰鬥結束再繼續），並補「戰鬥結束結果」證據；對照 12-17 同功能成功的時間（約 2 分/場）找出本次多出的原因。

## 2026-12-18 處理紀錄（/game-fix --all）
- 成因（已證）：`050202_PVPSpecialFlowF.png` 顯示戰鬥進行中（倒數 02:36），`PVPSpecialPlayBattle` 固定等 240 秒到點就回 False → flow failed → `BackTitle` 卡在戰鬥畫面約 15 分鐘。這是規則 10 的逾時跳過。
- 修法：戰鬥中樣板 `PVPspecial_inbattle.png`（右上 TAB/ESC 鈕，80x54，取自 050202 截圖）出現就重算 240 秒閒置計時；沿用既有 `PVPSpecial` 的 `run_flow`（Battles 步驟的等待迴圈），沒有另加上限（simply-check 指出原先 15 分鐘總上限無出處，已刪）。
- 檢查：flow-check（PlayBattle 為修改、PVPSpecial 已是 RunFlow）、dup-check 無重複、simply-check 已刪無出處上限。
- 單跑（run-test，`BackTitleNew(); PVPSpecial()`）：回傳 True 但無 `battle` 紀錄；截圖 115533 顯示三個「進入戰鬥」鈕為深色、無藍色免費標記 → 今天免費 2 場已用完（12-18 05:02 那兩場在遊戲內仍扣掉了）。左上票券 2 為付費票，不使用。**戰鬥超過 240 秒的路徑今天無法實測，狀態＝未驗證**。
- 待驗：12-19 排程的 PVPSpecial；預期 log 有 `battle 1`、`battle 2`，無 `flow failed`／`WhileForceBreak`。兩邊證據：有免費場次 → 打、無免費場次 → 不打且回 True（後者今天已驗）。
- 觀察檢查：確認事件＝`PVPSpecial_battle 1` 與 `battle 2` 同日出現，連續 5 個排程日。
