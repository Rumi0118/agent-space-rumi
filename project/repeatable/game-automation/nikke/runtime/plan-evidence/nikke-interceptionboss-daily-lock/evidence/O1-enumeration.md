# O1 enumeration（43 項；逐項實際開檔／執行核對）

N = `<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`（下稱 Nikke.py）

## (a) `InterceptionBOSS(` 出現處：3
1. `:941` `def InterceptionBOSS(target):`
2. `:1337` `    #InterceptionBOSS("hand")  #"module""hand""body""head""feet"`（註解）
3. `:1352` `    InterceptionBOSS("module")  #"module""hand""body""head""feet"`（有效呼叫）
插入錨點（改動前行號）：`:942-946` `if IsTuesday(): … return 0 / else: savelog(1,'InterceptionBOSS','Start')`，其後 `:947 EnterArk()`；進場分支 `:951 if (exists("1729577307006.png",10)):` 內三個 `FinishBattle("1729577685063.png")`（:955-957），其後 `:958 else:`。（改動後 +4 行位移：新增行在 :947-950，lock 行在 :962。）

## (b) 10-21 log 證據：7（log 與截圖皆開檔核對）
主 log `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Nikke_2026-10-21_Log.txt`（檔內新在上）：
1. `:628` `05:27:59_InterceptionBOSS_Start`
2. `:627` `05:28:27_InterceptionBOSS_check`
3. `:121` `22:56:59_InterceptionBOSS_Start`
4. `:120` `22:57:27_InterceptionBOSS_check`
5. `:119` `22:57:42_[pic_click][wait][22:57:42] Failed: 1729577218663.png`
6. `:118` `22:57:54_InterceptionBOSS not enter`
（`grep 1729577218663` 全檔只有 :119 一行；run1 05:28 之後無 Failed，與 Contract 敘述相符。）
7. 截圖 `0AutoLog\Detail\225742_1729577218663.p.png`（Read 開圖）：Chrome 遠端桌面內 NIKKE 視窗，異常個體攔截戰畫面（BOSS 克拉肯，「異常個體」），左上「剩餘攔截次數 | 0/3」，中央「挑戰」鈕灰色（鈕下方小字亦「剩餘攔截次數 0/3」灰字）。與 Contract 敘述一致。

## (c) `CheckDailyFinish(` 於 Nikke.py：13（以改動前檔案為準；所在函式以 def 標註）
| # | 行 | 分類 | 所在 | 內容 |
|---|---|---|---|---|
| 1 | 420 | exists | `FrontlineBaseMissionComplete` | `'NikkeBaseMission', "exists"` |
| 2 | 428 | 其他（非合法 action：`"Complete not found"`，走 common 的 Invalid action 分支，只寫 log、回 False） | 同上 | |
| 3 | 430 | lock | 同上 | `'NikkeBaseMission', "lock"` |
| 4 | 433 | exists | `FrontlineBaseMissionSetOff` | |
| 5 | 441 | 其他（`"SetOff not found"`，同 #2） | 同上 | |
| 6 | 443 | lock | 同上 | |
| 7 | 518 | exists | `FrontlineBaseGetHeart` | `'FrontlineBaseGetHeart', "exists"`（本修法的先例） |
| 8 | 522 | get | 同上 | `finish_title, "get"` |
| 9 | 524 | lock | 同上 | 達 10 |
| 10 | 529 | increase | 同上 | |
| 11 | 536 | lock | 同上 | CountReached 分支 |
| 12 | 1329 | 其他（被註解的 `#common.CheckDailyFinish('Nikke', "lock")`，主程式 try 區塊內，非函式） | module-level | |
| 13 | 1362 | lock | module-level（主程式收尾） | `'Nikke', "lock"` |
（本表來自 `awk` 對 before 快照的輸出；12-13 的 awk 歸屬到最後一個 def `ExitAPP` 是 awk 殘留，實際在檔尾主程式區塊。）
`libs/common.py:668` `def CheckDailyFinish(DetailLogTitle, action="exists")`；`"exists"` → `_marker_exists(path)`、`"lock"` → 直接覆寫建立標記並 `write_log`；檔名 `{ProjectName}_{DetailLogTitle}_{game_day}_Log.txt`，game_day 以 `ResetHour` 換日。

## (d) sikulix-maintain-checklist 11 組：11
1. Contract 修復註解紀律：適用——新增 1 行指標註解 `# plans/nikke-interceptionboss-daily-lock（2026-10-22）：…`；PROJECT.md §9 新增 1 列。
2. detect_stage check-fallback：不適用——未動任何 FLOW 步驟。
3. 精準度優先於延長 timeout：不適用——不是樣板／timeout 問題，沒有調整任何等待。
4. find vs exists：不適用——沒有新寫 check／action lambda。
5. 多症狀分開記錄：適用——新 item 只記此症狀；F10 不合併。
6. HEAD 快照隔離：不適用——不 commit game 倉；以兩處精準 Edit 保留工作區既有 WIP（diff 證明）。
7. 使用者範例先查出處：不適用——使用者沒有提供程式碼範例。
8. 簡化寫法 vs 減少 state：適用（僅作對照）——STATE FLOW 化未做，不涉及合併／減少 state，列於待裁示。
9. Pattern 1 成功後單次確認閘：不適用——沒有 BackTitle 確認閘。
10. 觀察：跨帳號長呼叫：不適用——Nikke 單帳號。
11. Pattern 2 find 誤套多 click：不適用——沒有鏈式 click／find。

## (e) 基線：1
- Nikke.py sha256（O1 時點實測）：`a0aca42678bec555fbde929136c43bb489727d99a8f6820cf1d25a7950706556`（與起草參考值相同）；長度 64023 bytes；CR=0、LF=1373、tab=0、無 BOM。
- `git diff -U0 -- Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`（game 倉相對路徑）：16 個 hunk（`72 insertions(+), 35 deletions(-)` 由 `--stat` 另列）；全文存 `evidence/O1-baseline-gitdiff-U0.txt`。
- before 快照：scratchpad `Nikke.before.py`，sha256 同上。

## (f) 前置檢查：3
1. (f1) `Skill("game-sikulix-index")` 已載入（本 session 於 O1 開始前呼叫，輸出可見其 Key Paths／Critical Rules）。
2. (f2) `ListAgents` 一次輸出（O2 之前後補呼叫，於 O3 期間；Nikke.py 未在其後再變動）：main session NIKKE [f51139]；subagents 2（aa752acb8106703ce completed、a6f7d5df96e0e2799 running，後者疑為本 subagent 或同母 session 其他派工，未查）；peers 4：GF2 [4eab61] busy、Ankulua-gf [fc13b3] idle、Pokecard [000f26] busy、Pokecard 遊戲自動化確認 [df867f] offline。沒有其他 Nikke session。時序偏差見 Evidence deviation D1。
3. (f3) `Get-CimInstance Win32_Process`（java／javaw）：3 個行程——PID 4336 空白 IDE `javaw.exe -jar ...SKL\sikulix.jar`（無 `-r`，已知 F5 現象，不阻擋）；PID 3680、3256 `java -cp ...sikulix.jar org.python.util.jython match.py cand-tight.png list.txt o1-scores.txt`（他 session 的離線比對腳本，非 Nikke）；**沒有任何帶 `-r ...Nikke.sikuli` 的行程**。

## (g) 既有 InterceptionBOSS 紀錄：5（各開檔核對）
1. (g1) `items/todo-interceptionboss-fail-0831-f10.md`：F10，open，8/31 攔截三次沒跑成功（log 僅 1 次 `Tuesday Skip`）；症狀與本次（0/3 仍進場乾等）不同，不合併。
2. (g2) `plans/nikke-flow-state-candidate-audit/nikke-flow-state-candidate-audit.md`:22 把 F10 的 `InterceptionBOSS`／`InterceptionBOSSin` 列入不做 state flow 的 defer 範圍；本次也不做 state flow，與該判定一致，STATE FLOW 化留待裁示。
3. (g3) `items/todo-nikke-flow-state-candidates.md`:40 該列把 `InterceptionBOSS`／`InterceptionBOSSin` 對應 `[[todo-interceptionboss-fail-0831-f10]]`；本次新 item 是另一獨立症狀，不改該列。
4. (g4) `STATE.md`:30（10-21 列）記錄 InterceptionBOSS `1729577218663` Failed／`not enter`、22:57 截圖＝0/3、挑戰鈕灰，「尚無 item，未判定是否預期跳過」；STATE.md :124 為 F10 列。本次新 item 補上此症狀。
5. (g5) `runtime/PROCESS_LOG.md`:1198-1200：10-22 00:3x game-log-review 節，「InterceptionBOSS 只記在 STATE 列，未開新 item」「是否預期跳過未判」；本次補開 item。

## 計數：(a)3 + (b)7 + (c)13 + (d)11 + (e)1 + (f)3 + (g)5 = 43
