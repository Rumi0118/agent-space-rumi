# pokecard-friendclick-check-region-scope（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-check-region-scope`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 證據檔：`runtime/plan-evidence/pokecard-friendclick-check-region-scope/`（17 個文字檔）。
- 個資已換成佔位符。

---

## Contract

objective: `friend_click()` 的 FLOW 第 3 步 check（`common.pic_click("1780562428575.png", method="find_all", return_count=True) > 2`）與 `_process_friend_queue` 內的 `click_all` 都沒帶 `region`，是全螢幕搜尋。account1 在佇列頁時，account2（尚未在佇列頁）的 check 會被 account1 視窗的按鈕滿足 → `detect_stage` 回傳 idx=2 → 跳過導航、直接跑 `_process_friend_queue`，在 `region.exists("1780562135525.png", 30)` 空等 30 秒後 `ProcessFriendQueue fail`，該 tick 零點擊。10-07 舊 log 以 `evidence/classify_friendclick_ticks.py` 重算（輸出存 `evidence/baseline_1007_classify.txt`，輸入 `Detail\PokeCard_2026-10-07_Log.txt` 27546 行、md5 `0c29d1e539e619ffe6164577935c8b80`）：account2 的 friend_click tick 61 個，其中「零點擊且無導航」27 個、合計 855 秒（先前口頭量測 851 秒係另一種切法，以腳本輸出 855 為準）；account1 同口徑 0 個。「account2 未在佇列頁」是由 log 型態（30 秒 exists 失敗＋fail）推得的推論；直接畫面證據僅 `Detail\095308_1780562135525.p.png` 顯示 account2 視窗在首頁（單一時間點）。此量測的 item 將於 O3 建立為 `items/todo-friendclick-slow-efficiency-measurement.md`（目前尚不存在）。本次只做使用者裁示的「選項 A」：這兩處補上 `region=region`，讓判斷與點擊只看自己帳號的視窗，其餘不動。
inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（含 §2 P1/P3/P4、§3 規則 8/9/9a、§4 收工前）、`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 1、3、4、5、6）、`commands/sikulix-maintain-checklist.md`（11 組逐組核對寫在 Evidence）、`CONTRACT.rules.json`（I-1-1 至 I-1-6 皆為本 Contract 審核依據）
本次明確排除（使用者只裁示 A）：`click_all` 雙重 `sleep(delay)`（選項 B）、導航 90 秒 `find` 等待與「他人的收藏」點擊無跳轉（選項 C）、`fc_dragged_total > 40` 計數結束條件（選項 D）、`_process_friend_queue`／`_dropdown_page` 開頭 30 秒 `exists` 的 timeout 值、`FRIEND_CLICK_TIMEOUT` 與 `reboot_count>3` 的去留、對 `PokeCard.py` 工作區其他 WIP hunk 的任何處置、`dragDrop` 全域搜尋（見下方 F1，disposition defer）。
預先聲明的 findings 與 disposition（Evidence 須逐條回填實測）：
  - F1 `_process_friend_queue` 內 `dragDrop(Pattern("1780562135525.png").targetOffset(...), ...)` 是不帶 region 的全域搜尋（與 `region.exists(..., 3)` 的區域判斷不同範圍），同屬「跨視窗」類問題 → defer（超出選項 A 範圍；記入新 item 的待裁示）。
  - F2 修後 account2 在 account1 佇列期間，所有 check 皆 False → idx=-1 → `unknown stage` → `BackTitle(acc)` recover → 從步驟 0 導航（與 10-07 10:16:06–10:16:16 的真實 log 一致）。`BackTitle`（`PokeCard.py:330-362`）的升級路徑觸發條件：account2 視窗內**無** HOME 標記（`1778643797854.png`；有則直接 `return True`、不升級）**且** `time.time() - acc["status_time"] > BACKTITLE_TIMEOUT`（15 分鐘）**且** `RunningCheck()` 失敗（遊戲視窗數不足）；三者同時成立才 `utility.RebootRemote()`（整台遠端重開），否則只截圖並重設 `status_time`。修後不新增觸發條件，只是 account2 在此路徑被呼叫 `BackTitle` 的次數增加 → accept；AGENT.md P4：真的出現 `WhileForceBreak_Reboot`／`RebootRemote` 時須通知使用者，O4 Evidence 須掃描新 log 有無此關鍵字並如實記錄。
  - F3 修後 `> 2` 變成「自己視窗內的按鈕數」：視窗內按鈕 ≤2 時 check 為 False → idx=1 → 多跑一次 `_dropdown_page`（滾回頂端）→ accept（單視窗原設計行為）。
  - F4 修後不再跨視窗點擊對方帳號的按鈕（舊行為：兩帳號同在佇列時各自點到兩個視窗的按鈕）→ accept（預期行為變更，非副作用）。
  - F5 `region=None` 情境（對應 S4）：`pic_click` 內 `reg = SCREEN if region is None else region`，帶 `region=None` 等同修前的全螢幕搜尋；但 `friend_click()` 內 `region.exists` 對 None 會例外，`Game_run` 把 `region is None` 且非 IDLE/HOME/EXIT 的帳號導去 HOME（`PokeCard.py:1235`），實務上走不到 `friend_click` → accept，行為與修前相同，本次不處理。
commit 邊界與執行順序：遊戲 repo（`<GIT-DATA-ROOT>/game-automation.git`）**不 commit**——`friend_click()` 的重寫版是使用者未 commit 的 WIP，HEAD 是舊版（含 chunk 常數與 13 分鐘出口），改動無法單獨乾淨 commit（Evidence 附 HEAD 無第 842 行 check 的比對輸出，作為檢查清單群組 6「HEAD 快照隔離」不適用的證據）；workflow-backup **commit 但不 push**：(1) 先單獨 commit 本 Contract 檔（只 stage 本檔，`git diff --cached --stat` 確認僅一檔）；(2) 之後才改 `PokeCard.py`；(3) 文件與 Evidence 另行 commit（`contract-amend:` 前綴僅在 Contract 被改動時使用）。共用 index 的其他 session 變更一律不 stage。
預檢（改檔前，結果寫入 Evidence）：P1 PokeCard 是否在跑（`Get-CimInstance Win32_Process` java 命令列有無 `-r ..\PokeCard.sikuli`）；P3 遊戲 repo 與 workflow-backup 的 `git status`；改檔當下重算 `PokeCard.py` md5，必須等於 `a5aaed0f2add7cbed596cbf7a11fd811`（使用者可能正在 IDE 編輯，不等則停下重新取快照並重算 O1）。

targets:
  - plans/pokecard-friendclick-check-region-scope/**
  - project/repeatable/game-automation/pokecard/agent/PROJECT.md
  - project/repeatable/game-automation/pokecard/STATE.md
  - project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/pokecard/USER-PROMPT.md
  - project/repeatable/game-automation/pokecard/items/todo-friendclick-slow-efficiency-measurement.md
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡盤點 `PokeCard.py` 內 (a) 所有 `common.pic_click(..., method="find_all"|"click_all")` 呼叫點，與 (b) `friend_click()` 函式範圍內所有不帶 `region.` 前綴的全域搜尋 API（`dragDrop`／`exists`／`find`／`findAll`／`click`／`hover` 等）；逐一判定所在函式、是否帶 `region`、不帶是否為刻意的跨視窗設計。目的：確認本次只改應改的兩處，沒有誤改刻意跨視窗的呼叫，且 `friend_click()` 內其餘全域搜尋都有明確 disposition。
    scope: (a) `grep -nE 'method="(find_all|click_all)"' PokeCard.py`，撰寫 Contract 時為 5 處：809、842、1120、1123、1316，(b) 為 7 行（hover、wait×5、dragDrop），合計 12；(b) 以 `awk '/^def friend_click/{f=1;next} /^def /{f=0} f' PokeCard.py | grep -nE '(^|[^.A-Za-z_])(dragDrop|exists|find|findAll|click|hover|wait)\(' ` 取得清單（`wait(數字)` 為 sleep、`hover(m)` 吃 Match 物件、`Pattern(...)` 本身非搜尋，列出但判定「非搜尋」）。evidence 的 `checked` 必須等於執行當下 (a)+(b) 兩個命令的實際輸出行數總和，`enumeration` 貼完整輸出與每處判定。
    verification: 每一處有「所在函式／帶不帶 region／判定（應改／刻意不改／defer／非搜尋）」四欄。(a) 中判定「應改」恰為 2（`friend_click()` 內 809、842）；1120（`== 2` 跨兩視窗計數 `pvp_password_ready_marker`，函式為 self_pvp 的雙帳號同步閘，改成單視窗會使 `== 2` 永遠不成立）與 1123（緊接 1120 的同一區塊，兩視窗各按一次「對戰」）、1316（`OpenGame()`，`region` 不存在於該函式）三處必須各自引用該處原始碼（行號＋前後文）說明為何刻意不帶 region，不得只寫「刻意」。(b) 中 `dragDrop` 對應 F1，disposition 為 defer 並寫明理由。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `PokeCard.py` `friend_click()` 內，`_process_friend_queue` 的 `common.pic_click("1780562428575.png", method="click_all")` 改為 `... method="click_all", region=region)`，FLOW 第 3 步 check 改為 `... method="find_all", region=region, return_count=True) > 2`；另加一行 `# plans/pokecard-friendclick-check-region-scope（2026-10-08）：<摘要>` 指標註解；其餘與改動前快照逐位元組相同；不新增函式／常數／fallback。
    verification: 以下命令一律用變數展開成絕對路徑執行（不依賴 cwd），命令與輸出存入 `$EV/O2_*.txt`。變數：`PC=<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py`、`EV=<LEGACY-BACKUP-REPO>/plans/pokecard-friendclick-check-region-scope/evidence`、`JAR=<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/SKL/sikulix.jar`。（1）快照 `$EV/PokeCard.pre-A.py`（md5 `a5aaed0f2add7cbed596cbf7a11fd811`，改檔前已複製進 evidence）；`diff $EV/PokeCard.pre-A.py $PC | grep -cE '^[<>]'` 必為 5（2 行舊、2 行新、1 行新註解）；（2）還原測試：`grep -v 'plans/pokecard-friendclick-check-region-scope' $PC | sed '/1780562428575\.png/s/, region=region//' | diff - $EV/PokeCard.pre-A.py` 輸出必為空；（3）`grep -nE 'method="(find_all|click_all)"' $PC` 的 809／842 兩行含 `region=region`，1120／1123／1316 與快照逐字相同（行號可能因新增註解後移 1，以內容為準）；（4）語法：`java -cp $JAR org.python.util.jython $EV/syntax_check.py $PC` 輸出 `SYNTAX_OK`（腳本：對檔案做 `compile(src, path, 'exec')`；改動前基線已確認 `SYNTAX_OK`）；（5）函式數：`grep -cE '^\s*def ' $PC` 與 `grep -cE '^\s*def ' $EV/PokeCard.pre-A.py` 相同；（6）AGENT.md 規則 9a：`grep -nB2 -A2 'pokecard-friendclick-check-region-scope' $PC` 的輸出貼入 Evidence，證明該指標註解前後各至少一行為非註解的程式碼（連續註解 ≤1 行）。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 文件落地：(i) `pokecard/agent/PROJECT.md`「Contract 修復索引」表新增一列（位置、Contract 名稱、一行摘要、commit 欄註明「未 commit（WIP）」）；(ii) 新建 `items/todo-friendclick-slow-efficiency-measurement.md`，內含 baseline 兩行腳本輸出（逐字）、選項 A–D、使用者裁示「先做 A」、F1 待裁示、F2 的 BackTitle 暴露；(iii) `STATE.md` 待辦索引新增一列連到該 item；(iv) `runtime/PROCESS_LOG.md` append 一節，標題恰為 `## 2026-10-08 friend_click 效率：check／click_all 補 region（選項 A）`；(v) `USER-PROMPT.md` verbatim append 使用者兩則訊息（「friend_click() 的效率超級差／需要改進」與「/project-run 先做 A」）；(vi) Evidence 內 `sikulix-maintain-checklist.md` 11 組逐組表。
    verification: 路徑變數（絕對路徑，不依賴 cwd）：`PK=<LEGACY-BACKUP-REPO>/project/repeatable/game-automation/pokecard`、`EV=<LEGACY-BACKUP-REPO>/plans/pokecard-friendclick-check-region-scope/evidence`。(1) `grep -c 'pokecard-friendclick-check-region-scope' $PK/agent/PROJECT.md` ≥1 且該列落在「Contract 修復索引」表內、commit 欄含「未 commit」；(2) item 檔 `$PK/items/todo-friendclick-slow-efficiency-measurement.md` 存在、非空，且 `$EV/baseline_1007_classify.txt` 去掉 `#` 標題行後的兩行輸出，皆能用 `grep -F` 在 item 內逐字找到（確保 item 數字＝腳本重算結果）；(3) item 檔 `grep -cE '已修復|已解決'` 為 0；(4) `grep -c 'todo-friendclick-slow-efficiency-measurement' $PK/STATE.md` ≥1；(5) `grep -cF '## 2026-10-08 friend_click 效率：check／click_all 補 region（選項 A）' $PK/runtime/PROCESS_LOG.md` 為 1；(6) `grep -c 'friend_click() 的效率超級差' $PK/USER-PROMPT.md` ≥1 且 `grep -c '/project-run 先做 A' $PK/USER-PROMPT.md` ≥1；(7) Evidence 的 checklist 表 `grep -cE '^\| *([1-9]|1[01]) *\|'` 為 11，每列含「適用性」與「結論／理由」兩欄且非空；群組 2、10 必須寫「適用，不處理，理由：…」而非省略。
  - id: O4
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: 部署後（下一次 PokeCard 真實排程執行，該次 run 啟動時載入新檔）兩帳號同時處於 friend_click 階段時，account2 在 account1 位於佇列頁期間不再出現「零點擊且無導航的 friend_click tick」，並走自己的導航（導航成功與否、之後是否點擊成功不在本次範圍，只作觀察記錄）。定義（皆以 `$EV/classify_friendclick_ticks.py` 實作，新舊 log 用同一支腳本、同一口徑）：tick＝從一行 `accountN run. ####` 到下一行任一帳號的 `accountN run. ####`；只計該 tick 內含 `Status: friend_click` 者；零點擊＝tick 內無 `[click_all] Clicked` 行且無導航；導航＝tick 內有 `run EnterFriendListEntry` 或 `run EnterOthersCollectionPage`；productive＝tick 內 `Clicked` 行 ≥1；account1 在佇列頁（a1_inq）＝account1 的 friend_click tick 內有 `Clicked` ≥1 或有 `run ProcessFriendQueue`（單純導航不算）；重疊 overlap_q＝account2 的 friend_click tick，其「前一個 account1 tick（任何 status）」是 friend_click 且 a1_inq，且兩者起點相差 ≤90 秒（90 的理由：10-07 baseline 量得 account1 佇列 tick 長 60～74 秒，窗口須大於其最長值；相鄰定義同時排除「account1 在 account2 之後才進佇列」的情形）；bug 簽章 sig＝tick 含 `current stage = ProcessFriendQueue`、無任何 `click_all` 行、有 `ProcessFriendQueue fail`、dur 31～33 秒，僅作人工逐筆確認的輔助，不是自動排除條件。腳本的 from／to 時間參數 from>to 視為跨午夜；腳本輸出帶 CRLF，貼進 Evidence 與 item 前須 `tr -d '\r'`。本 outcome 範圍邊界：只證明「跨帳號誤判空轉」消失，不代表 friend_click 整體耗時達標（選項 B/C/D 不在本次範圍）。
    verification: 取新 run 的 detail log（`Ankulua\0AutoLog\Detail\PokeCard_<遊戲日>_Log.txt`；已被 push-log 封存者取 NAS `Record\Detail\`），在 Evidence 記錄輸入檔路徑、md5、時間範圍，以 `java -cp $JAR org.python.util.jython $EV/classify_friendclick_ticks.py <log> [from] [to]` 重算，輸出貼入 Evidence，同時貼回 baseline 輸出對照（baseline 的 account2：`overlap_q_ticks=29 overlap_q_zero=27 overlap_q_nav=2 overlap_q_productive=0 zero_sig=27`，即舊行為在此判準下為 RED，判準有鑑別力）。GREEN 條件須同時成立，且全部綁定在 overlap_q 的 account2 tick 上（不是全日整體統計）：`overlap_q_ticks≥1`（防止空洞通過）；排除後的 `overlap_q_zero=0`；`overlap_q_nav≥1`（至少有一個 overlap_q tick 真的走了自己的導航，才證明「account2 在 home、account1 在佇列頁」這條路徑被實際走過；`overlap_q_productive` 只是觀察值，不計入 GREEN，因為只有 productive 的 tick 可能從未走過該路徑）；另外 account2 全日 `zero_click_nonnav` 也以同一排除規則判定。排除規則只有一條：只有逐筆開 tick（`-v`）確認為「佇列已空」的非 sig tick 可以排除；`zero_sig`（bug 簽章）的 tick 一律不可排除，出現即 RED。每一筆被排除的非 sig zero tick，Evidence 必須列出它的 `current stage` 行與該 tick 內的 `click_all` 行作為排除依據；GREEN 以排除後的 `overlap_q_zero` 為準，並在 Evidence 寫明排除前後的數字。log 在此屬 AGENT.md 規則 8 的例外（要驗證的是 `run_flow` 步驟選擇這個控制流本身，log 型態就是被驗證對象）；但「導航後真的進到佇列頁」若該 overlap_q tick 附近的 `Detail\` 有截圖，須抽 1 張開檔核對（account1 確在佇列頁、account2 導航後進到佇列頁）；沒有截圖就在 Evidence 寫「沒有畫面證據」（機械判準仍成立，理由即規則 8 例外）。若新 run 沒有任何兩帳號重疊的 friend_click、或該 run 因重開機等其他原因中斷，O4 維持 RED 並誠實記錄，不勉強關閉；若 account2 在 BackTitle 15 分鐘 escalation 路徑出現 `RebootRemote`，如實記錄（F2）並通知使用者。
completion: all outcomes GREEN

## Evidence

預檢（改檔前，2026-10-08）：
- P1：`Get-CimInstance Win32_Process -Filter "Name like 'java%'"` 無輸出，`Get-Process java` 計數 0 → PokeCard 未在跑。semaphore `RemoteRun_lock.txt` 不存在（free）。
- P3：遊戲 repo `git status --short -- …/PokeCard.py` 為 ` M`（使用者既有 WIP）；workflow-backup 工作區有其他 session 的未 commit 變更，本 Contract 的 commit 只 stage 本檔（`git diff --cached --stat`：1 file、48 insertions，commit `254f426`）。
- md5：改檔前 `md5sum PokeCard.py` ＝ `a5aaed0f2add7cbed596cbf7a11fd811`（與 Contract 相同）；改檔後 diff 僅 5 行（見 O2）。
- QA 計畫審核：5 輪，第 5 輪明確核准後才 commit Contract、才改檔。

- outcome: O1
  status: GREEN
  checked: 12
  enumeration: 完整輸出存 `evidence/O1_enumeration.txt`（來源為改檔前快照 `evidence/PokeCard.pre-A.py`；(a) 5 行＋(b) 7 行＝12）。以下行號為快照行號，改檔後 (a)(b) 中 809 之後各行因新增 1 行註解而 +1。
  判定（所在函式／帶不帶 region／判定）：
    (a-1) 809 `common.pic_click("1780562428575.png", method="click_all")`：`friend_click()` 內巢狀 `_process_friend_queue`（803）；改前不帶 region；**應改**（已改）。
    (a-2) 842 `…method="find_all", return_count=True) > 2`：`friend_click()` FLOW 第 3 步 check；改前不帶 region；**應改**（已改）。
    (a-3) 1120 `common.pic_click(Pattern("pvp_password_ready_marker.png").similar(0.90), method="find_all", return_count=True) == 2`：`handle_battle_self_ready`（1101）；不帶 region；**刻意不改**。原始碼上下文：1108 先用 `region.exists(…pvp_password_ready_marker…)` 檢查自己帳號是否已就緒，1113–1118 兩帳號 status 都必須是 `STATUS_BATTLE_SELF_READY`，1120 才用全螢幕 `== 2` 判定「兩個視窗都出現就緒標記」才一起開戰；改成單視窗搜尋最多得到 1，`== 2` 永遠不成立，雙帳號同步閘失效。
    (a-4) 1123 `common.pic_click("1780300945077.png", method="click_all")`：同在 `handle_battle_self_ready`，緊接 1120 的 if 區塊內；不帶 region；**刻意不改**。理由：此區塊的意圖是兩視窗各按一次「對戰」同時開戰（1121–1122 取 battle_self 鎖、1125–1126 兩帳號 status 同步改 `STATUS_BATTLE`），帶 region 會只按一個視窗，另一帳號停在就緒畫面。
    (a-5) 1316 `common.pic_click("1778230771505.png", method="click_all")`：`OpenGame()`（1312）；不帶 region；**刻意不改**。理由：`OpenGame()` 內只有 `for account_name, acc in accounts.items(): acc["enable"] = True`、`EnterGame()`，沒有 `region` 變數可用（函式簽章無參數），且是 `EnterGame()` 之後的全螢幕點擊。
    (b-1) 797 `hover(m)`：`_dropdown_page`；吃上一行 `region.exists(…)` 回傳的 Match；非全域搜尋；判定「非搜尋」。
    (b-2) 799 `wait(1)`、(b-3) 801 `wait(5)`、(b-4) 813 `wait(5)`、(b-5) 820 `wait(2)`：sleep；判定「非搜尋」。
    (b-6) 811 `hover(m)`：`_process_friend_queue` 迴圈內，吃 `region.exists` 回傳的 Match；判定「非搜尋」。
    (b-7) 814 `dragDrop(Pattern("1780562135525.png").targetOffset(344,403), Pattern("1780562135525.png").targetOffset(75,402))`：`_process_friend_queue` 迴圈內；不帶 region，是全域搜尋（與同函式 810 的 `region.exists(…, 3)` 範圍不一致）；判定 **defer（F1）**。理由：超出使用者裁示的選項 A 範圍，改它會改變拖拉行為，需另行裁示；已記入 item 待裁示。
  結論：(a) 判定「應改」恰為 2（809、842），其餘 3 處各自有原始碼上下文的刻意不改理由；(b) 7 行中 6 行非搜尋、1 行 defer。

- outcome: O2
  status: GREEN（靜態驗證；行為驗證見 O4）
  evidence: 完整命令與輸出存 `evidence/O2_verification.txt`。摘要：
    (1) 快照 md5 `a5aaed0f2add7cbed596cbf7a11fd811`；`diff 快照 PokeCard.py | grep -cE '^[<>]'` ＝ 5。
    (2) 還原測試（`grep -v` 指標註解行、`sed` 還原 `, region=region`、對快照 diff）輸出為空，`diff exit=0`。
    (3) `grep -nE 'method="(find_all|click_all)"'`：810、843 兩行含 `region=region`；1121、1124、1317 與快照 1120、1123、1316 逐字相同（行號 +1）。
    (4) `SYNTAX_OK`。
    (5) `def` 數 53 ＝ 53。
    (6) 9a：`sed -n 807,811p` 輸出前一行 808 `for _ in range(3):`、後一行 811 `if region.exists(…)` 皆為非註解程式碼，連續註解 1 行。
    (7) 方法論 1 註解摘要長度：`evidence/comment_len_check.py` 輸出 `SUMMARY_CHARS 9`（≤15）。
    重跑紀錄：執行後 QA 第 1 輪（不核准）指出原註解摘要約 40 字超過 ≤15 字，已縮為「搜尋限定本帳號視窗」並整組重跑 (1)–(7)；(2) 還原測試同時改為只還原 2 處（逐行 sed），輸出為空、`diff exit=0`。|
  HEAD 隔離不適用的證據（檢查清單群組 6）：`git show HEAD:…/PokeCard.py | grep -nE '1780562428575.png'` 輸出（存 `evidence/HEAD_vs_wip_1780562428575.txt`）僅 `804:            common.pic_click("1780562428575.png", method="click_all")`——HEAD 沒有第 842 行的 `find_all` check，FLOW 第 3 步 check 是使用者未 commit 的 WIP 重寫版新增的，本次改動無法離開 WIP 單獨 commit。遊戲 repo 因此不 commit。

- outcome: O3
  status: GREEN（待執行後審核確認）
  evidence: 命令與輸出存 `evidence/O3_verification.txt`。
    (1) PROJECT.md「Contract 修復索引」表（79 行起）第 119 列含本 Contract，commit 欄「未 commit（WIP）」。
    (2) item `items/todo-friendclick-slow-efficiency-measurement.md` 存在、4790 bytes；baseline 兩行輸出以 `grep -cF` 各找到 1 次。
    (3) item `grep -cE '已修復|已解決'` ＝ 0。
    (4) STATE.md 引用 item 1 次。
    (5) PROCESS_LOG 標題 `grep -cF` ＝ 1。
    (6) USER-PROMPT 兩則訊息各 1 次。
    (7) 下表（`grep -cE '^\| *([1-9]|1[01]) *\|'` 應為 11）。

檢查清單 `commands/sikulix-maintain-checklist.md` 11 組逐組核對（改動內容：2 行補 `region=region`＋1 行指標註解）：

| 群組 | 主題 | 適用性 | 結論／理由 |
|---|---|---|---|
| 1 | Contract修復的程式碼註解紀律 | 適用 | 程式碼只留 1 行 `# plans/pokecard-friendclick-check-region-scope（2026-10-08）：…` 指標；PROJECT.md「Contract 修復索引」已新增一列；完整推導留在本 Contract。 |
| 2 | `detect_stage()` check-fallback 導致步驟被呼叫兩次 | 適用，不處理 | 理由：本次沒有調整任何步驟的等待時間或新增 action 參數。被改的第 3 步已有獨立 `check`，只是 check 的搜尋範圍從全螢幕縮到自己視窗（探測次數不變）；第 4 步 `check` 為 `lambda: False`，不依賴 fallback；`region=region` 只加在 `click_all` 與 check 的呼叫上，沒有改共用 action 函式。 |
| 3 | 優先修精準度，不預設延長 timeout | 適用 | 本次修的是搜尋範圍（精準度類），沒有延長任何 timeout；`region.exists(…, 30)` 的 timeout 值明確排除不動。 |
| 4 | 預期出現用 `find`，不確定用裸 `exists` | 不適用 | 沒有新增或轉換任何 `exists`／`find` 檢查點；本次只在既有 `pic_click` 呼叫補 `region` 參數（群組 4 第 5 點要求轉換時保留 region，這裡是補上而非轉換）。 |
| 5 | 多症狀分開記錄，不編因果 | 適用 | 新 item 只記 friend_click 效率；與同日 MuMu商店 3 小時卡住的 item 分開，不合併、不編因果；「account2 未在佇列頁」明確標為推論；F1 另列待裁示。 |
| 6 | HEAD 快照隔離處理未 commit WIP | 不適用 | `friend_click()` 重寫版是使用者未 commit 的 WIP，HEAD 沒有第 842 行 check（O2 的 HEAD 比對輸出），改動無法乾淨獨立 commit，因此遊戲 repo 不 commit，不做隔離。 |
| 7 | 使用者給的範例先查真實出處 | 不適用 | 使用者沒有給程式碼範例；「先做 A」指我列出的選項 A。 |
| 8 | 簡化寫法≠減少 FLOW state | 不適用 | FLOW 步驟數與頁面劃分完全沒變（仍為 4 步），只改參數。 |
| 9 | Pattern 1 成功後單次確認閘 | 不適用 | 沒有動 `handle_friend_click()` 或任何 `BackTitle` 確認結構。 |
| 10 | 跨帳號長呼叫佔用單執行緒主迴圈 | 適用，不處理 | 理由：修後 account2 在 account1 佇列期間改走導航，而不是空等 30 秒；但導航仍是同步長呼叫（含 90 秒 `find`），仍會佔用單執行緒主迴圈，這屬於選項 C／分段設計的範圍，使用者只裁示 A，故不處理；已在 item 記為待裁示。 |
| 11 | Pattern 2 `find` 誤套進多 click | 不適用 | 沒有新增任何 `click1 and click2(method="find")` 鏈式寫法。 |

預先聲明 findings 的 disposition（回填）：
- F1 `dragDrop` 全域搜尋：**defer**。O1 (b-7)；已記入 item「待裁示」。
- F2 修後 BackTitle 暴露增加：**accept**。靜態上 `BackTitle` 升級條件未改；O4 驗證時必須掃描新 log 的 `WhileForceBreak_Reboot`／`RebootRemote`，出現須通知使用者（AGENT.md P4）。已記入 item。
- F3 `> 2` 變成自己視窗內按鈕數：**accept**。視窗內按鈕 ≤2 時多跑一次 `_dropdown_page`（單視窗原設計行為）。
- F4 不再跨視窗點擊：**accept**。預期行為變更。
- F5 `region=None`：**accept**。`pic_click` 的 `reg = SCREEN if region is None else region` 使其等同改前行為；`Game_run` 守衛使實務上走不到；本次不處理。

- outcome: O4
  status: RED
  evidence: 尚未有部署後的真實 run。baseline（舊行為，10-07）已存 `evidence/baseline_1007_classify.txt`，account2 為 `overlap_q_ticks=29 overlap_q_zero=27 overlap_q_nav=2 overlap_q_productive=0 zero_sig=27`，在 O4 判準下為 RED（判準有鑑別力）。須待下一次 PokeCard 排程 run 兩帳號同時 friend_click，以 `java -cp $JAR org.python.util.jython $EV/classify_friendclick_ticks.py <新 log>` 重算並依 Contract 條件判定；不勉強關閉。

- outcome: O4（2026-10-09 觀察，不改 status）
  status: RED
  evidence: 首個載入新檔的 run（`Detail\PokeCard_2026-10-09_Log.txt`，md5 `ddccab03d2e0e30823f118756f83e257`，4074 行，run 15:23:51–17:00:18，全檔）用同一支 `classify_friendclick_ticks.py` 重算，輸出存 `evidence/O4_observation_1009.txt`。account2：`ticks=16 zero_click_nonnav=0 zero_secs=0 zero_sig=0 nav_ticks=2 productive_ticks=14 overlap_q_ticks=12 overlap_q_zero=0 overlap_q_nav=0 overlap_q_productive=12`（baseline：`overlap_q_ticks=29 overlap_q_zero=27 overlap_q_nav=2 overlap_q_productive=0`）。零點擊 tick 未出現，但 `overlap_q_nav=0` 不滿足 O4 所要求的「account2 走自己的導航」被觀察到的條件，單次 run 不能歸因於本次改動。該 run 無 `WhileForceBreak_Reboot`／`RebootRemote`（F2 的通知義務無事件）。O4 不關閉，待出現 `overlap_q_nav≥1` 且 zero 為 0 的 run。

- outcome: O4（2026-10-10 第 2 個 run 觀察，不改 status）
  status: RED
  evidence: `Detail\PokeCard_2026-10-10_Log.txt`（md5 `28acd8f4ee3fb0ffbf07670b9b57e6a7`，5927 行，run 15:02:11–17:27:07，全檔）以同一支 `classify_friendclick_ticks.py` 重算，輸出存 `evidence/O4_observation_1010.txt`。account2：`ticks=16 zero_click_nonnav=0 zero_secs=0 zero_sig=0 nav_ticks=2 productive_ticks=14 overlap_q_ticks=11 overlap_q_zero=0 overlap_q_nav=0 overlap_q_productive=11`。與 10-09 相同：零點擊 tick 未出現但 `overlap_q_nav=0`，O4 要求的條件仍未滿足，累計 2 個 run 皆未行使到「account2 走自己導航」路徑，不歸因、不關閉。該 run 有 3 次 `WhileForceBreak_Reboot`（15:17:56、15:24:11、15:51:16），全在 `RunSelfPVP` 階段（friend_click 之前），截圖證實為「MuMu商店分頁蓋住遊戲視窗」，於 2026-10-10 game-log-review 回報使用者，並記入 mumu-store item；friend_click 階段無 `WhileForceBreak`／`RebootRemote`。
