# InterceptionBOSS 當日次數用完仍進場、乾等 14 秒（10-21 run2）→ 加「當日完成標記」

**狀態**：待辦（open；程式碼已改於工作區，未被真實排程執行，效果未驗證）
**發現日期**：2026-10-21（`/game-log-review NIKKE` 看到、10-22 `/project-run` 處理）
**Contract**：`plans/nikke-interceptionboss-daily-lock/nikke-interceptionboss-daily-lock.md`

## 事實

- 主 log `0AutoLog\Nikke_2026-10-21_Log.txt`（原文，行號為檔內行號，新在上）：
  - run1：`05:27:59_InterceptionBOSS_Start`（:628）、`05:28:27_InterceptionBOSS_check`（:627）；之後沒有 `1729577218663` 的 Failed（run1 正常進場）。
  - run2：`22:56:59_InterceptionBOSS_Start`（:121）、`22:57:27_InterceptionBOSS_check`（:120）、`22:57:42_[pic_click][wait][22:57:42] Failed: 1729577218663.png`（:119）、`22:57:54_InterceptionBOSS not enter`（:118）。
- 截圖 `0AutoLog\Detail\225742_1729577218663.p.png`（已開檔）：異常個體攔截戰畫面（克拉肯），左上「剩餘攔截次數 0/3」，中央「挑戰」鈕灰色。
- 成因對應程式：`InterceptionBOSS()` 當日次數 0 時仍 `EnterArk()`、`pic_click("1729577218663.png", sec=14, method="wait")` 乾等 14 秒，最後印誤導的 `not enter`。
- 改動（`Nikke.py`，game 倉工作區，**未 commit**，恰好 +5 行、0 刪除）：
  - `:947-950`：`Tuesday Skip`／`Start` 區塊之後、`EnterArk()` 之前，新增指標註解＋`if common.CheckDailyFinish('InterceptionBOSS_' + target, "exists"):` → `common.savelog(1, 'InterceptionBOSS', 'DailyDone Skip')` → `return 0`。
  - `:962`：有效進場分支、第三個 `FinishBattle("1729577685063.png")` 之後新增 `common.CheckDailyFinish('InterceptionBOSS_' + target, "lock")`。
- 這個修法沿用同檔既有「當日完成標記」（先例：`FrontlineBaseGetHeart()` 的 `CheckDailyFinish(..., "exists")`／`"lock"`）。**不是 STATE FLOW**：沒有用 `common.run_flow`，沒有新增函式或樣板圖，沒改 `libs/common.py`。
- Jython 2.7（sikulixide-2.0.5.jar）可編譯改動後的檔案，負向對照（刻意縮排錯誤）會報 `IndentationError`。
- 與 F10（[[done-interceptionboss-fail-0831-f10]]，8/31 攔截戰三次沒跑成功）：症狀不同，預設無關，不合併。

## 不能說

- 未驗證：本次改動只部署於工作區，尚未被真實排程執行；要等下一次真實 run 的主 log 出現 `InterceptionBOSS_DailyDone Skip`（晚間輪）才有執行期證據。
- 未確認 10-21 run2 的 0/3 是 run1 用掉次數所致，還是人工先打；只有 10-21 一天的觀察。
- 不能說這是 InterceptionBOSS 唯一的浪費來源；`not enter` 分支（已是 0/3 的日子）本修法不 lock，該情況下浪費仍每輪發生。
- 未確認標記的遊戲日換日（`ResetHour`，04:00）與遊戲實際攔截次數重置時間一致。
- `FinishBattle()` 可能回傳 False（約 :760-762），本修法無條件 lock、忽略回傳值。
- 不能說 STATE FLOW 化已完成：使用者說「如果是點擊流程最好是可以修改成 STATE FLOW」，本次縮小範圍只做當日完成標記；縮小理由（需判斷 0/3 新樣板、AGENT.md 規則 4 禁即時探測）是推測，不是查證的事實。

## 待裁示（本次未詢問）

0. 本次與 F10 是否有關：預設無關、不合併；若使用者認為相關再合併。
1. 是否要完整 `common.run_flow` 化（EnterArk→切換標籤→挑戰→FinishBattle 拆成 FLOW 步驟）：需要新增「0/3」判斷樣板，風險對照 `sikulix-maintain-checklist` 群組 2（沒有獨立 `check` 的步驟會被 `detect_stage()` 呼叫兩次）與群組 8（簡化寫法不等於減少 state 數量）；樣板重抓需被動等排程截圖，不能即時探測。
2. R1 取捨：「進場成功即 lock」代表當日第一輪進場後若 3 場戰鬥中途失敗，晚間輪也會被 skip、不補打；與現況（晚間輪若次數未用完本可補打）相比是行為取捨，要不要保留由使用者裁示。
3. `not enter` 分支是否也要 lock（已是 0/3 的日子）。
4. game 倉 `Nikke.py` 是否 commit／push：待使用者決定（AGENT.md 規則 6）。

## 2026-10-22 追加（`/game-log-review nikke`）
事實：10-22 唯一一輪 run 的 `InterceptionBOSS_Start 13:02:48`、`check 13:03:14`，`13:04:31` 建立 `Nikke_InterceptionBOSS_module_2026-10-22_Log.txt`（當日標記）；主 log 沒有 `InterceptionBOSS_DailyDone Skip`（本日第一次執行）。
不能說：`DailyDone Skip` 分支尚未被真實觀察，效果未驗證；`InterceptionBOSS not enter`/`1729577218663` 本日無 Failed 行（原因未判定）。
待裁示：同 §待裁示，無新增。


## 2026-10-23 追加（/game-log-review nikke）
**事實**
- 23:46:25 `InterceptionBOSS_Start` → 23:47:23 `InterceptionBOSS not enter`；截圖 `234711_1729577218663.p.png` 顯示異常個體攔截戰「剩餘攔截次數 0/3」、挑戰鈕灰色。05:56 的 run 另有一次 InterceptionBOSS（已建 module log）。
- 這是 10-21 已記錄的「次數用完仍進場」再現（0/3 畫面）；未見 `DailyDone Skip`。
**不能說**
- 當日標記是否在 10-23 已建立／被讀取未判定（本次未回原始碼＋Detail log 對照）。
**待裁示**
- 沿用本 item 既有待裁示。

## 2026-10-30 追加：改版後每日 3 場 → 5 場（使用者告知）
- 事實：`InterceptionBOSS`（Nikke.py ~1159）原本連呼叫 3 次 `FinishBattle("1729577685063.png")`；依使用者指示加到 5 次。改前確認無 SikuliX IDE（java 程序僅 PokeCard／Ankulua 的 -r 執行）。
- 觀察：目前 Nikke.py 的 `InterceptionBOSS` 內沒有 `CheckDailyFinish('InterceptionBOSS_'…)`（本 item 先前記載的 +5 行當日完成標記不在目前檔案中，原因未查）。
- 不能說：未實測（伺服器維護中）；多出的 2 次在場次用完時的空轉成本未知；「0/3」相關的樣板圖／判斷可能需隨改版改為 0/5，未檢查。
- 待裁示：維護結束後實跑一次，確認 5 場都打完且不卡；當日完成標記是否重新加入。

### 2026-10-30 診斷（使用者指示「先加 1、2」）
- 改動：`InterceptionBOSS` 的 5 次 `FinishBattle` 改為 `for i in range(5)`，每場印 log `InterceptionBOSS battle N result:<True|False|None>`；5 場結束後截圖 `<HHMMSS>_InterceptionBOSSEnd.png`（Detail）。流程與 `FinishBattle` 本身未動。
- 回傳值判讀（依原始碼，樣板圖實際畫面未核對）：True＝點到 1722255763597 或 1749126561682；False＝點到 1722243109526；None＝`EnterPic` 重現、另一組錨點同時出現而 break，或撞上限（撞上限另有 `FinishBattle WhileForceBreak`＋`_FinishBattleCap` 截圖）。
- 驗證方式（待真實 run）：主 log 應出現 `battle 1`～`battle 5` 各一筆；對照 `InterceptionBOSSEnd` 截圖上的剩餘次數。出現幾筆 False／None 各代表什麼，要看到實際畫面才能下定論。
- 狀態：未實測（伺服器維護中）；診斷 log／截圖本身是否可靠，也要等第一次實跑確認。
- 不能說：現在不能說「5 場都會打完」。

### 2026-10-30 追加：ARK 畫面變了，EnterArk 有沒有被影響
事實：
- `EnterArk`（Nikke.py:780）只用兩張圖：`1722242228573.png`（大廳「方舟」按鈕）與 `1754626062761.png`（ARK 內「PVP ARENA」卡片，作為已在 ARK 的判斷）。
- 10-30 主 log：23:31:24 `InterceptionBOSS_Start` → 23:31:53 `check` 通過，其間沒有任何 EnterArk／`1754626286606`（INTERCEPTION 卡片）的 Failed；05:49:57 那輪同樣 Start → check 通過。Detail 內沒有任何 `*1754626*` 失敗截圖。
- 23:32:07 `Failed: 1729577218663.png`（「挑戰」按鈕）→ 23:32:19 `InterceptionBOSS not enter`。截圖 `233207_1729577218663.p.png`：BOSS 頁左上「剩餘擊截次數 0/5」，「挑戰」按鈕灰色（0/5）。
- 樣板 `1729577218663.png` 圖內文字是「挑戰 剩餘擊截次數 3/3」；`1729577307006.png` 是「進入戰鬥 剩餘擊截次數 3/3」。兩張都把「3/3」烙在圖裡。
- 05:50 那輪沒有 `not enter`，主 log 未見 Failed（當時是否已是 5 場、剩幾次，沒有證據）。
不能說：
- 這次 `not enter` 的原因不能確定：可能是當日 5 場已用完（按鈕灰、0/5），也可能是樣板圖含 3/3 在 5 場版本下比對不到——兩者在這張截圖無法區分。
- 不能說 EnterArk 沒受影響以外的 ARK 畫面變化（只有今晚這一輪的證據；其他用到 ARK 的功能 PVP／PVProokie／TribeTower 沒逐項查）。
- 不能說 5 場改版後樣板圖在 5/5、4/5…各次數仍能比對（未測）。
待裁示：
- 重新截「挑戰」「進入戰鬥」按鈕（5/5 狀態）取代含 3/3 的樣板，或改成裁掉次數文字的樣板；需在遊戲 5/5 時截圖。
- 同時確認 PVP／PVProokie／TribeTower 對 ARK 改版後的樣板是否仍符合（查各 Failed）。

### 2026-10-31 追加：使用者回報 ARK 的 INTERCEPTION 卡片樣板已不在畫面（待對照）
事實：
- 使用者回報：`1754626286606.png`（ARK 內 INTERCEPTION／WASTELAND 卡片，`InterceptionBOSS` 進攔截戰頁用，Nikke.py:1152）「現在畫面上應該不存在了，已被替換」。來源是使用者口述，沒有截圖。
- 與 log 對照：10-30 05:49:57→05:50:24 與 23:31:24→23:31:53 兩輪，`InterceptionBOSS_Start`→`check` 皆通過，期間無 `Failed: 1754626286606.png`，Detail 無 `*1754626*` 失敗截圖。最新 Nikke log 停在 10-31 00:00:48（10-30 檔），沒有更晚的 run 可對照。
- 此樣板只被 `InterceptionBOSS` 使用；`EnterArk` 用的是 `1754626062761.png`（PVP ARENA）與 `1722242228573.png`（方舟按鈕），使用者未說這兩張有變。
不能說：
- 不能說樣板已失效（log 到 23:31 仍比得到；若改版發生在其後，現有 log 看不到）。
- 不能說 EnterArk 受影響。
待對照（下次真實 run 後）：
- 查主 log 有無 `Failed: 1754626286606.png`，有則看 `HHMMSS_1754626286606.p.png` 截圖確認新 ARK 畫面長相。
- 若確認失效：重截 INTERCEPTION 卡片，與「挑戰」「進入戰鬥」（含 3/3 字樣）一起換樣板。
- 向使用者要新版 ARK 畫面截圖。


## 2026-11-01 /game-log-review（10-31、11-01 log）
### 事實
- 第一次實跑新診斷：10-31 早班 05:21:20 Start、11-01 早班 06:45:29 Start，兩次主 log 皆印 `battle 1..5 result:True`（約每場 24–26 秒），無 `not enter`、無 `Failed: 1729577218663.png`／`1754626286606.png`。`_InterceptionBOSSEnd` 截圖（11-01 `064800_InterceptionBOS.png`）存在，內容尚未開檢。
- 10-31 晚班 20:11:58 Start → 20:12:45 `Failed: 1729577218663.png` → 20:12:56 `InterceptionBOSS not enter`。開 `201245_1729577218663.p.png`：畫面為 INTERCEPTION 異常個體（克拉肯）頁，左上「剩餘攔截次數 0/5」，「挑戰」鈕灰色，故失敗當下當天次數已用完（早班 05:24 已打 5 場）。
- `1754626286606.png`（INTERCEPTION 卡）樣板檔 LastWriteTime 為 2025-08-08，檔案未被替換；10-31、11-01 早班與 10-31 晚班都沒有它的 Failed。
### 不能說
- 10-30 23:32 `not enter` 是否同為次數用完：本次只驗證了 10-31 晚班這一次（有截圖）；10-30 那次沒有截圖，不能類推。
- 「3/3」樣板在 5/5 畫面能比對成功（早班兩次通過）的原因未查；是否仍需重截 5/5 樣板未定。
- 「晚班跑到才發現 0/5」代表晚班那次呼叫本身是空轉（約 1 分鐘）；是否要補「完成標記」尚未決定（CheckDailyFinish 不在現行 Nikke.py，原因仍未查）。
### 待裁示
- 是否為 InterceptionBOSS 補回「當天已完成」標記，讓晚班不再進入（承前，未答）。
- 是否重截 5/5 的 挑戰／進入戰鬥 樣板（早班目前能通過，非急）。
- 是否保留 per-battle result 診斷（目前 5 場皆 True，與 FinishBattle 回傳 True 的意義：點到打完畫面）。
## 2026-11-09 /game-log-review nikke 追加
**事實**：11-08 晚 InterceptionBOSS 出現 `not enter`（0/5）；11-09 早上排程 5/5 `True`。**不能說**：晚間 `not enter` 的原因（是否為當日次數已用完的預期結果，沒有對照）。**待裁示**：無。

## 裁示結果（2026-11-09，重新載入新版 /game-fix 後統一詢問）
使用者回答：「補回標記（Recommended）」。做法：早班打完 5 場後記「今天已完成」標記，晚班跳過；已知代價＝早班中途失敗時晚班也不補打。其餘待裁示（完整 run_flow 化、重截 5/5 樣板、commit）：沿用先前紀錄，commit 不談；重截樣板非急、不做。

## /game-fix 補回「今天已完成」標記（2026-11-09 19:1x，依裁示「補回標記」）
**改動**（`Nikke.py` `InterceptionBOSS(target)`，共 +5 行、0 刪除；快照 `D:\GameKnownGood\Nikke\2026-11-09_1916`）
- `savelog('Start')` 之後、`EnterArk()` 之前：`if common.CheckDailyFinish('InterceptionBOSS_' + target, "exists")` → `savelog 'DailyDone Skip'` → `return 0`。
- 5 場 `for` 迴圈與 `_InterceptionBOSSEnd` 截圖之後：`common.CheckDailyFinish('InterceptionBOSS_' + target, "lock")`。標記檔 `Detail\Nikke_InterceptionBOSS_module_<遊戲日>_Log.txt`，遊戲日 04:00 換日（`ResetHour`）。
- 沒有新函式、沒有 `run_flow`、沒有新樣板圖、沒動 `libs/common.py`。`not enter` 分支（已是 0/5）沒 lock（item #3 未裁示，不動）。
**實測（只驗「跳過」路徑，不碰畫面，故未排隊拿鎖）**
- 單跑暫時腳本：先確認當日沒有真實標記→手建標記→呼叫 `InterceptionBOSS("module")`：主 log 19:17:08 `InterceptionBOSS_Start` → `InterceptionBOSS_DailyDone Skip` → 回傳 `Result 0`；之後 `release` 測試標記，`exists=False`。無 Exception、無 java 殘留。測試資料夾已依規則 9 封存到 OldData（MANIFEST 已寫）。
**不能說**
- 「lock 會在 5 場打完後被建立」**沒有 live 證據**：今天早班已打滿（0/5），無法再實戰；要等下一個有次數的日子（隔天早班）看主 log 是否出現 `Detail\Nikke_InterceptionBOSS_module_<日>_Log.txt` 的 `created`，晚班是否 `DailyDone Skip`。因此**不能說已修復**。
- 已知代價沿用裁示：lock 是「5 場迴圈跑完就記」，不看每場回傳值；早班中途失敗（`battle N result` 非 True）時晚班也不補打。
- 沒驗證 04:00 換日點與遊戲實際攔截次數重置時間一致（承前）。
- `MissionSpe` 挑戰段的試驗用 `#DBG`（Nikke.py 約 :1244，10-25 加）仍在，屬 MissionSpe item 診斷，不在本次範圍。
**狀態**：程式已改、跳過路徑 live 通過；lock 建立與晚班跳過待自然排程觀察。

## 裁示結果（2026-11-10（/game-fix --all 第二輪））
使用者回答：「也記（Recommended）」（decision 3）。做法：`not enter` 分支也寫當日完成標記，晚班跳過；改使用者既有函式，已由此裁示許可，走 /game-fix。待裁示已裁示。

## /game-fix 處理 decision 3（2026-11-10 00:3x，依裁示「也記」）
- 改動：`Nikke.py:1222` `InterceptionBOSS not enter` 之後加 `common.CheckDailyFinish('InterceptionBOSS_' + target, "lock")`（+1 行；快照 `D:\GameKnownGood\Nikke\2026-11-10_0032` 前後 diff 僅此一行）。
- 驗證：「lock 建立／exists 跳過／release」的檔案機制 11-09 已直接測過；`not enter` 分支本身沒有實跑（要遊戲裡打不進去才會走到，無法安全製造），故不說已修復。
- 已知代價：偶發的「暫時進不去」（非 0 次）也會被記成當天完成，晚班不補打——這是裁示接受的取捨。
- 6A：+1 行，不涉及重複片段。
- 更正（2026-11-10）：上一節寫的快照 `2026-11-10_0032` **不存在**——`known-good.ps1` 因當日 log（`Nikke_2026-11-10_Log.txt`）尚未產生而拒絕快照，我沒發現就先改了。還原基準改用 `D:\GameKnownGood\Nikke\2026-11-09_1920`（已驗證的版本），與現檔差異僅 `not enter` 分支這一行 `CheckDailyFinish(... "lock")`。

## 2026-11-10 /game-log-review 追加
**事實**：11-09 05:14:10 早班 5 場全 True（05:16:47）；19:17:08 晚班 `DailyDone Skip`（skip 路徑再次正常）；20:48:18 另一輪 `InterceptionBOSS not enter`（20:49:16）——那時 `not enter` 還沒加 lock（改動在 11-10），所以當天沒記完成。11-10 早班 05:22:50 `Tuesday Skip`（星期二略過，非本 item 路徑）。**不能說**：5 場 lock 路徑與 `not enter` lock 路徑都還沒 live 驗證（尚未遇到）。**待裁示**：無。

## 2026-11-18 /game-fix --all 盤點（唯讀，未改程式）
**事實**：11-18 早班（Start 04:xx／End 1/1）本機 log：`InterceptionBOSS battle 1–5 result:True`（05:18:53–05:20:28）、`PVProokie_Daily 5 battles done`（04:58:05）、OpenBox 完整跑完（06:00–06:02）；無 Exception、無 BackTitle／RebootRemote（14:39 的 RebootRemote Fail 是我單跑 ExitAPP 測試所致，非排程）。11-17 的 `BackTitle_WhileForceBreak` 11:22:34 是單跑測試窗，不是排程。
**不能說**：今天沒有症狀不等於已修好；各 item 原本的待驗證條件（晚班 DailyDone Skip、`not enter` 分支、模擬室白畫面等）仍待自然排程事件。
**待裁示**：無。本輪未動程式碼，維持觀察。

## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 使用者原話：「攔截戰每個禮拜二重置會需要手動打贏一場，後面才有辦法快速戰鬥，幫我看一下這邊怎麼規劃」。本輪要查：週二重置後第一場需手動打贏的規則，現行 `InterceptionBOSS` 流程在該日的行為（log 證據），並規劃處理方式（含規則 10）。

## 2026-11-21 /game-fix --all 階段 C：週二重置怎麼規劃（使用者要求「看一下這邊怎麼規劃」）
### 事實（NAS＋本機 10-01～11-21 主 log 逐日數）
- 程式 `InterceptionBOSS`（Nikke.py:1252 起）週二直接 `Tuesday Skip`；週三起才跑 5 場快速戰鬥。10-06／10-13／10-20／11-03／11-10／11-17 週二皆 `Tuesday Skip`、無戰鬥。
- 週三～週一的 5 場 `battle N result:True`：10-31 起才出現（之前沒有 `result:True` 紀錄＝舊 log 無此標籤，不能據此說當時沒打）；11-11～11-20 每天都有。
- `InterceptionBOSS not enter`：10-01～11-10 幾乎每天 1～2 次（含非週二後的日子），**11-11 起到 11-21 為 0**。所以「忘了週二手動打贏導致 not enter」**沒有證據**——not enter 在週三～週日、週一都出現過，不專屬週三。
### 不能說
- 不能說 not enter 的成因是「週二沒手動贏」；也不能說已解決（11-11 後為 0 的原因未確認）。
- 沒開過 not enter 當下截圖（未確認畫面是「尚未解鎖快速戰鬥」還是別的）。
### 規劃（待確認，不動手）
1. 週二仍跳過（現況，不動）。此為「條件客觀上做不到（需人手先贏一場）」，符合規則 10 例外，不算違規。
2. 週三起若 `not enter`：目前會 `CheckDailyFinish lock` 記完成＝該日靜默放棄（規則 10 違規出口）。擬改成：不鎖當日、印明確標籤 `InterceptionBOSS NEED_MANUAL_WIN`＋截圖，下一輪排程再試；連續到當日最後一輪仍失敗才鎖。這樣使用者看 log 找這個標籤就知道週二沒手動打。
3. 提醒管道：目前專案內**沒有**任何通知機制（grep 提醒／notify 無結果）。要「主動提醒」是新增能力，列待裁示，不自作主張。
### 待裁示
- 是否照規劃 2 修改（動主流程 `InterceptionBOSS`，使用者既有程式碼）。
- 是否要新增主動提醒管道（目前只有 log 標籤）。


## 裁示 2026-12-03（/game-fix --all 階段 B）
使用者選「改：不記完成（建議）」。選項內容：進不去時不鎖當天，log 印 NEED_MANUAL_WIN 並截圖，下一輪排程再試；看到這個字樣就知道要手動打一場（規則 10：逾時只能重試不能跳過）。實作：另建 state flow 版（規則 6、18）。未動手、未驗證。

12-03 早班：InterceptionBOSS battle 1–5 皆 result:True（05:25:50–05:27:35），當日已鎖；「進不去」分支今天沒有走到。

## 2026-12-03 /game-fix：InterceptionBOSSNew 已寫（未實跑、未接入）
- `Nikke.py` 新函式 `InterceptionBOSSNew(target)`（state flow：Ark→Boss→Battles）；進不去時印 `NEED_MANUAL_WIN`、截 `_InterceptionBOSSNeedManualWin`、不鎖當天；試 3 次。舊 `InterceptionBOSS` 與主流程未改。
- 編譯檢查通過。10:06 單跑因伺服器維護沒進遊戲，什麼都沒測到。
- 12-03 晚班 21:27:37 `InterceptionBOSS_DailyDone Skip`（舊函式的晚班跳過路徑正常）。
## 2026-12-04 /game-log-review：早班 0 場卻鎖了當天（與「進不去」是不同分支）
**事實**
- 05:13:15 Start → 05:14:03～05:14:50 `battle 1～5 result:None`（每次約 11 秒）→ 05:14:51 建立 `Nikke_InterceptionBOSS_module_2026-12-04`。晚班會 DailyDone Skip。
- 每一輪 `1729577685063.png`（圖面是「快速戰鬥」鈕）都 Found 並點擊，之後 `FinishBattle` 因畫面上仍配得到 EnterPic 而 break。
- 05:14:50 截圖：停在「按照自訂的次數進行快速戰鬥」視窗（剩餘次數 5、1/5、MIN/MAX、取消／進行戰鬥），背景「剩餘攔截次數 5/5」。`FinishBattle` 沒有按「進行戰鬥」的步驟（`1722244380656.png` 圖面是「下一關卡」，不是它）。
- 對照 12-03 早班：battle 1～5 皆 `result:True`，結束畫面 0/5。
- `InterceptionBOSSNew` 用同一個 `FinishBattle`，且迴圈後同樣無條件鎖當天，不涵蓋本症狀。
- 證據：`evidence-2026-12-04-nikke-review/`（`051450_*`、`ref-1203-*`）。
**不能說**
- 這個次數視窗是否為 12-03 維護更新新增：未證實（12-03 沒有「點快速戰鬥之後」的截圖）。
**構想（走 /game-fix，review 不改碼）**
1. 點「快速戰鬥」後出現次數視窗就按「進行戰鬥」（樣板可從今天的截圖裁）。
2. 五場都沒打成（`result:None`）時不記當天完成。依據：12-03 裁示「改：不記完成」（原裁示對象是進不去分支，套到本分支需確認）、game-fix 規則 19。
- 驗證機會：今天 5 次還在（重置前，約 04:00）。單跑前要處理當天的 `InterceptionBOSS_module` 完成檔。
- 完成度檢查（key-function completion）要看 result 值，不能只看有沒有 battle 行。

## 2026-12-04 次數視窗＋state flow 版接進主流程（/game-fix --all nikke）
- 症狀：12-04 05:14 按「快速戰鬥」後跳出次數視窗（「按照自訂的次數進行快速戰鬥」1/5），舊 `InterceptionBOSS()` 不會按「進行戰鬥」，0 場打成卻記當日完成。截圖 `Detail\051450_InterceptionBOS.png`。
- 修法（`InterceptionBOSSNew`）：每場按「快速戰鬥」→ `FinishBattle("1778204322415.png")`（進行戰鬥鈕）；只有看到灰色「剩餘攔截次數 0/5」（新樣板 `InterceptionBOSS_zero.png`）才記當日完成，否則重試（最多 3 次）且不記完成。
- 單跑 09:28～09:34：battle 1～5 result:True（09:30:55～09:32:52）、完成檔 09:32:54、截圖 `Detail\093252_InterceptionBOS.png` 為 0/5、ExitAPP 後 09:34:11 放鎖。
- 已接進主流程（取代 `InterceptionBOSS("module")` 呼叫）。主流程版函式本體與單跑版相同；觀察期自 12-04，滿 5 個排程日（週二不算）後走晉升收尾。
- 未實跑到的分支：沒有次數視窗的日子、中途失敗重試。

## 2026-12-04 下午：放棄出口誤判修正、完成判準合併
- 14:34:07 `NEED_MANUAL_WIN` 誤判：次數已 0/5，灰鈕是「挑戰」，舊樣板只認「進入戰鬥」。新增 `InterceptionBOSS_zero_challenge.png`（裁自 `Detail\143407_InterceptionBOS*.png`）。
- 先寫的「進場即記完成」提早出口：simply-check `no`（同一判準兩條擷取／鎖定路徑）→ 已併成單一判準：兩張樣板任一命中就不打、記完成。合併版 simply-check `yes`。
- 提早出口版（合併前）單跑 14:50～14:55 通過（14:53:48 完成檔建立、`Detail\145346_InterceptionBOS.png` 0/5）。

## 2026-12-04 17:13–17:20 合併版單跑（最後交付版）
- `InterceptionBOSS_Start` 17:13:27 → `InterceptionBOSS_check` 17:18:49 → 完成檔建立 17:19:08 → `ExitAPP_Start` 17:20:22 → 鎖檔刪除 17:20:31。
- 結束截圖：剩餘攔截次數 0/5、灰色「挑戰」鈕；之後大廳畫面正常。沒有 `NEED_MANUAL_WIN`。
- 走的是「進場時次數已用完」路徑；連打 5 場的路徑待 12-05 早班排程。
- 觀察：0/5 進場時 `1729577218663.png` 會等滿 14 秒才失敗（灰鈕），之後才由灰鈕樣板判定。
- 截圖封存：`\\192.168.14.14\OldData\00 Old Game Log\Record\Detail\20261204_{171904_1729577218663.p,171906_InterceptionBOS,SR_IB3}.png`

## 2026-12-12 /game-fix --all 查證
12-05～12-12 有 InterceptionBOSS 戰鬥（每日 5 次）與 DailyDone Skip，當日完成鎖路徑兩條都走到。
