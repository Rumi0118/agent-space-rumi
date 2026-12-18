# gf2-dispatch-scroll-diagnostic-frame（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-dispatch-scroll-diagnostic-frame`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-dispatch-scroll-diagnostic-frame/`（15 個文字檔）。
- 未帶入：13 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 使用者 2026-10-16 裁示「先做第一個，加診斷存幀」。`GF2.py` `LivingRoom()` 派遣迴圈在第 4 個里程碑（`dx == 355`，對應 25 次）點擊、確認鍵 `exist` 之後，把「本週派遣收益」對話框往下捲一點並多存 1 幀 `_DispatchScroll`，讓日後能看到對話框第 4 列（25）的領取狀態與領取鈕是否在捲動後出現。只做診斷存證：不點擊任何新目標、不改控制流程、不領取。
使用者原話（逐字，執行時 USER-PROMPT.md 必須逐字記入）：
  - 兩行，原文開頭沒有左括號：第一行 `25」領取 今天看是失敗的`、第二行 `前幾天的有領去`
  - 一行：`先做第一個，加診斷存幀`
inherits: project/repeatable/game-automation/gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md（2026-10-16 兩節：第十二次存幀觀察、使用者回報「25」領取失敗）；plans/gf2-livingroom-dispatch-weekly-claim（O3 的 GREEN 條件，本 Contract 不改它、不宣稱它）；plans/gf2-dispatch-click-frame-and-capturepic-path（前一次存幀改動，同一迴圈）。
0.5 治理桶判斷：屬既有 `project/repeatable/game-automation/gf2/`（沿用，不新建）。
部署事實（起草時快照，執行時以活的狀態為準）：`SKL\GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli`（folder mode），工作區 `.py` 就是部署版，改檔即生效於下一次啟動。2026-10-16 起草時實測：java／javaw 行程有 1 個沒有 `-r` 的空白 SikuliX IDE（PID 16184，不是 GF2 的 run，依 SKILL 規則不得擅自終止）；鎖檔 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt`（`GF2.py:33`）的內容只有 `lock` 一詞，不記錄持有者，所以持有者一律用編輯前的行程列表（P1）判斷；起草後曾見另一款遊戲（Nikke）的 run 持有該鎖，故「鎖檔不存在」只是某一刻的快照，不能當成執行時的閘門結論。
既有慣例（做法依據）：同一個 codebase 已有「先 `hover(...)` 再 `wheel(WHEEL_DOWN, n)`」的寫法（`PokeCard.py:797-800`、`:812-813`），`GF2.py` 本身已有 `hover(` 與 `sleep(`，`from sikuli import *`（`GF2.py:14`）已匯入，不新增函式、不改 `common.py`。對話框位置來自 2026-10-16 的 `_DispatchM355.png` 實測（全螢幕 1920x1080，對話框約 x500–1420、y235–815，列表約 y320–800，中心取 (960, 560)）。
已知殘餘風險（accept，非 finding）：(a) 透過 Chrome 遠端桌面送出的滑鼠滾輪是否真的捲動遊戲內對話框，沒有證據；若沒捲動，`_DispatchScroll` 會與 `_DispatchM355` 相同，那時要另案換成拖曳方式，本 Contract 不處理；(b) 捲動 steps 數（3）是起草時的估計，可能捲過頭或不夠；(c) 第 4 列領取鈕若真在捲動後出現，本 Contract 不去點它（那是使用者選項 2，另案，尚未授權）；(d) 存證效果要等下一輪真實輪次（10-16 晚上輪起）才有畫面，不在本 Contract 的 verification 內，也不宣稱任何領取結果。
Commit 政策：`GF2.py` 在 game-automation repo 有先前累積的未 commit 修改（起草時 `git diff -U0` 為 12 個 hunk），AGENT 規則 6：commit／push `GF2.py` 要先問使用者，所以本 Contract 不 commit `GF2.py`、不 push；只 commit workflow-backup 內的 plans／專案文件（pathspec、不 push），這類文件 commit 依使用者既有的「commit 只是備份、不要問」指示直接做（不是 AGENT 規則 6 的適用範圍）。commit 順序固定為三段：(i) Contract-only commit（只含 `plans/gf2-dispatch-scroll-diagnostic-frame/gf2-dispatch-scroll-diagnostic-frame.md`，Evidence 區塊仍為「尚未執行」）→ (ii) 文件同步 commit（item／STATE／PROCESS_LOG／USER-PROMPT）→ (iii) Evidence commit（Evidence 區塊與 `evidence/` 檔案），三者用 `git log --name-status` 驗證。
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/GF2.py
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/USER-PROMPT.md
  - project/repeatable/game-automation/gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
  - plans/gf2-dispatch-scroll-diagnostic-frame/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點本次改動的影響面與規則符合性：(a) codebase 內既有 `wheel(`、`hover(` 的用法（確認「hover 再 wheel」是既有慣例、確認 `GF2.py` 目前 0 個 `wheel(`）；(g) 新行用到的名稱（`wheel`、`WHEEL_DOWN`、`hover`、`Location`、`sleep`、`time`）在 `GF2.py` 作用域內確實可用；(b) `LivingRoom()` 派遣迴圈目前的確切行數與縮排；(c) `GetRewardClick()` 與其後的 `_DispatchClaimed`／`BackTitle()` 會不會因多一次捲動而改變行為（逐項讀碼）；(d) `sikulix-maintain-checklist.md` 11 組逐組核對；(e) 前置閘門與基線；(f) `agent/AGENT.md` §3 規則 1–8 與 P1–P3 共 11 項逐項核對。
    scope: |
      所有 grep 一律在 Git Bash 下、於 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new` 執行，evidence 必須逐字貼出指令與原輸出。起草時（2026-10-16）量到的列數寫在括號內，只是預期值；執行時以實際輸出為準，不符就登記為 finding（不得改寫預期值遷就輸出）：
      (a1) `grep -rn --include=*.py -E '\bwheel\(' . | grep -v '/_archived/'` → 預期 6 列（`Nikke.py:1171`、`:1227`、`PokeCard.py:570`、`:798`、`:800`、`:813`），`GF2.py` 必須 0 列；逐列分類 accept／參考用。
      (a2) `grep -rn --include=*.py -E '\bhover\(' . | grep -v '/_archived/'` → 預期 8 列（`ClaudeAllowOnce.py:7`、`:14`；`GF2.py:374`、`:383`、`:738`；`PokeCard.py:566`、`:797`、`:812`），逐列列出。
      (g1) `grep -n -E 'from sikuli import|import os,time' GF2.sikuli/GF2.py` → 預期 2 列（`:4` import os,time、`:14` from sikuli import *）。
      (g2) `grep -n -E '\bsleep\(' GF2.sikuli/GF2.py` → 預期 22 列，逐列列出（確認 `sleep(` 在 GF2.py 已被使用）。
      (g3) `grep -n 'Location(' libs/common.py` → 預期 4 列（`:327`、`:335`、`:530`、`:536`），確認 `Location(` 是既有用法。
      (g4) `grep -rn --include=*.py 'WHEEL_DOWN' . | grep -v '/_archived/'` → 預期 5 列（`Nikke.py:1171`、`:1227`、`PokeCard.py:570`、`:800`、`:813`）。
      (b) `sed -n 229,256p GF2.sikuli/GF2.py` 全文入 evidence（4 次迭代 `dx` ＝ 31／139／247／355；迴圈體縮排 12 個空格）。
      (c) 6 項，各寫一句「捲動對話框後行為是否改變」：(c1)–(c4) `GetRewardClick()`（`GF2.py:105-109`）的 4 個 `pic_click(..., method="exist")`；(c5) 迴圈後的 `_DispatchClaimed` 存證；(c6) `BackTitle()`（`GF2.py:141-169`）——必須把其中每一個樣板圖（起草時看到 `1758791257304.png`、`1763977167769.png`、`1753837251289.png`、`1753847651417.png`、`1764217243900.png`、`1753837333869.png`、`1753947942083.png`、`1755150371864.png`、`1753837222969.png`、`1753839090102.png`、`1766018300684.png`，以及 `EnterGame`／`LoginCheck`／`GetRewardClick`／`FinishMission` 呼叫）逐一列出，判斷「對話框被捲動過」會不會造成誤配或改變流程。
      (d) 11 個群組逐組「適用／不適用＋一句理由」。
      (e) 5 項：(e1) 已 `Skill("game-sikulix-index")`；(e2) 1 次 `ListAgents` 輸出（判斷同儕 session 是否在動 `GF2.py`，用 `git status`／mtime 佐證）；(e3) 閘門快照：`Get-CimInstance Win32_Process` java／javaw 行程列表（含 CommandLine）與 `RemoteRun_lock.txt`（完整路徑 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt`）存在與否與內容；(e4) `GF2.py` 編輯前基線：整份檔案複製存為 `evidence/GF2.py.before`、`git diff -U0 -- GF2.sikuli/GF2.py` 全文存檔（預期 12 個 hunk，其中 Dispatch 區塊在既有 hunk `@@ -233,3 +233,19 @@` 內）、CR／LF／tab 數（起草時 CR=0、LF=780、TAB=0，執行時重新量）、sha256；(e5) `git status --short -- GF2.sikuli libs` 輸出。
      (f) `agent/AGENT.md` §3 規則 1–8 與 §2 P1–P3 共 11 項，逐項寫「適用／不適用＋理由」；至少要明確判斷：規則 3（禁止硬編碼 `click(Location(...))`——本案 `hover` 不是點擊，且不新增點擊）、規則 4（不遠端探測）、規則 6（commit／push `GF2.py` 先問）、規則 7（不宣稱「已修復」）。
      O1 須登記的 findings（每筆都要 disposition）：F-1 滾輪經遠端桌面是否有效沒有證據＝accept；F-2 捲動 steps 估計值＝accept；F-3 `GF2.py` 有 12 個既有未 commit hunk、本案不 commit＝accept；F-4 `hover(Location)` 用絕對座標而不是樣板圖錨點＝accept（對話框沒有樣板圖，診斷用途）；F-5 `agent/PROJECT.md` CODE INDEX 行號過時（例如 LivingRoom 標 190、實際 191）＝defer（不在本案 targets，另案）；其餘 grep／讀碼發現的問題逐筆登記，預期值與實際輸出不符也要登記。
    verification: evidence 的 `checked` 等於 (a1) 實際列數＋(a2) 實際列數＋(g1) 實際列數＋(g2) 實際列數＋(g3) 實際列數＋(g4) 實際列數＋(b)1＋(c)6＋(d)11＋(e)5＋(f)11（起草時預期 6＋8＋2＋22＋4＋5＋1＋6＋11＋5＋11＝81，以實際輸出為準），逐項列出枚舉（指令與原輸出、11 組逐組判斷、11 項 AGENT 規則判斷、`ListAgents` 輸出、基線數字與全文檔案路徑）；任一項缺漏、或 `checked` 與 scope 總量對不上即 RED；每個 finding 必須有 disposition（fix／accept／defer 之一）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `GF2.py` `LivingRoom()` 派遣迴圈內，在 `common.pic_click("1764694778770.png", sec=10, method="exist", delay=3)` 之後、`GetRewardClick()` 之前，恰好新增 1 個 `if dx == 355:` 區塊，共 5 行（縮排：`if` 行 12 個空格、其下 4 行 16 個空格，與同迴圈體一致）：(1) `if dx == 355: # plans/gf2-dispatch-scroll-diagnostic-frame（2026-10-16）：捲動後存證`；(2) `hover(Location(960, 560))`；(3) `wheel(WHEEL_DOWN, 3)`；(4) `sleep(1)`；(5) `common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchScroll")`。其餘既有行（`for` 迴圈、`break` 條件、`_DispatchM%d` 存證、確認鍵 `exist`、`GetRewardClick()`、`_DispatchClaimed`、`BackTitle()`）逐字不變。檔名 `HHMMSS_DispatchScroll` 為 21 字元，未超過 `CapturePic` 的 22 字元截斷上限（`common.py` `item[0:22]`）。
    verification: 【編輯前閘門】(P1) `Get-CimInstance Win32_Process` 篩 `java.exe`／`javaw.exe` 的 CommandLine，不得有任何含 `-r ..\GF2`（含排隊中的）的行程，輸出原文入 evidence；(P1b) 鎖檔 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` 存在與否與內容入 evidence，但因內容只有 `lock`、不記錄持有者，持有者以 P1 行程列表判斷；P1 有 GF2 在跑就不得編輯，停下記錄並等這輪結束。【編輯後核對】(1) `diff evidence/GF2.py.before GF2.sikuli/GF2.py` 輸出必須恰好是 `249a250,254`（5 行新增、0 行刪除），且新增的 5 行內容與上述逐字相同；`git diff -U0 -- GF2.sikuli/GF2.py` 的 hunk 總數仍為 12（5 行落在既有 hunk `@@ -233,3 +233,19 @@` 內，該 hunk 增大為 `+233,24`），其餘 11 個 hunk 的內容行（`+`／`-` 行）與 `evidence/` 內 `git diff -U0` 基線逐字相同；`@@` 標頭只允許一種差異：位於 233 之後的 5 個 hunk（基線 `-237`、`-297`、`-304`、`-376`、`-405` 起算）的新行號（`+` 後的起始行）各加 5，其餘標頭不變；(2) 5 個新行內容用 `sed -n 250,254p` 取出貼入 evidence，並用 `perl` 數縮排（第 1 行 12 個空格，第 2–5 行 16 個空格）；(3) 行尾與 tab：CR 0→0、LF 780→785（以編輯前重新量到的基線為準，差值必須恰好 +5）、TAB 0→0；(4) Jython 語法檢查：用 SikuliX 自帶的 Jython 編譯該檔（沿用 `plans/gf2-dispatch-click-frame-and-capturepic-path/evidence/jy_compile.py` 的做法），輸出原文入 evidence，必須 0 錯誤——注意這只驗語法，不驗名稱；(5) 名稱可用性：新行內 `wheel`、`WHEEL_DOWN`、`hover`、`Location`、`sleep`、`time` 逐一對照 O1 的 (g1)–(g4)、(a1)、(a2) 輸出，確認 `from sikuli import *`（`:14`）與 `import os,time`（`:4`）在 `GF2.py` 作用域內提供，寫出每個名稱對應的 evidence 列；(6) 編輯完成後立刻再執行一次 P1（行程列表），確認編輯期間沒有 GF2 run 啟動，輸出原文入 evidence。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 文件同步（只動 workflow-backup 內 GF2 專案文件）：(a) `items/todo-livingroom-dispatch-confirm-optional-wait.md` 追加「2026-10-16 診斷存幀部署」節：改了什麼（事實）、去哪看（`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\<HHMMSS>_DispatchScroll.png`）、判讀注意（滾輪是否有效未驗證；沒捲動時畫面會跟 `_DispatchM355` 相同；不代表領取）、`GF2.py` 仍未 commit；(b) `STATE.md` 狀態表新增 1 列，位置在「10-07 更正」列之後、「10-16 10:xx 第十二次」列之前（起草時為第 15 列之前，執行後新列成為第 15 列），比照既有列格式，事實為主、不寫肯定句的「已修復」；(c) `runtime/PROCESS_LOG.md` 追加 1 節（保持 CRLF）；(d) `USER-PROMPT.md` 追加使用者 2026-10-16 的兩則原話（見上方逐字引用），格式比照既有條目（空行、`---`、空行、`日期 — 標題`、空行、`> 原話`，多行原話每行各加 `> `）；(e) 以 pathspec 做 workflow-backup 本機 commit（三段順序見 Commit 政策，不 push），不 commit `GF2.py`。
    verification: (1) 四個文件 `git diff --numstat` 各只有新增行、0 刪除；(2) 行尾不變：`PROCESS_LOG.md` 維持 CRLF 全檔（起草時 833 行 CRLF＝833 行 LF，執行時重新量，新增後 CRLF 數＝總行數），其餘三檔 CR=0，用 `perl` 計數；(3) 肯定句用語檢查：對四個文件的**新增行**（`git diff -U0` 的 `+` 行）執行 `grep -n -E '已修復|已解決|已領取|領到了|領取成功|已驗證|修復成功|已完成領取'`，**逐一列出每個命中行**並標記是「否定／限定句」（例如「未驗證」「不是已領取」）還是肯定句，肯定句數必須為 0；(4) USER-PROMPT 的新增條目：比對標準字串為上方「使用者原話」段落中三個反引號片段（依序 `25」領取 今天看是失敗的`、`前幾天的有領去`、`先做第一個，加診斷存幀`，不含反引號，UTF-8）；USER-PROMPT.md 本次新增的條目去掉每行開頭的 `> ` 後，引用行必須依序恰為這三個字串（第一則兩行、第二則一行），以 `perl`／`cmp` 逐行 byte 比對，輸出入 evidence；(5) STATE 列位置：用 `sed -n` 取出新列前後各一列，確認新列在「10-07 更正」列之後、「10-16 10:xx 第十二次」列之前；(6) commit 的 `git show --stat`／`git log --name-status` 驗證三段順序 (i) Contract-only → (ii) 文件同步 → (iii) Evidence，每個 commit 只含上述 targets 內的路徑，不含他人 WIP、不含 `GF2.py`；(7) Contract commit 早於其他兩個 commit，且 Contract commit 不含 `evidence/` 檔案。
completion: all outcomes GREEN

## Evidence        <- 執行者填寫；Contract 區塊（上面）不得修改
執行日：2026-10-16。原始輸出都在 `evidence/` 目錄；下面每一項寫「結果＋對應檔案」，不是自述。

### O1 稽核 — checked = 81 ＝ scope 總量 81
- 明細與逐項判斷：`evidence/o1-audit.md`；grep 原文：`evidence/o1-greps.txt`；閘門與基線：`evidence/o1-gate-baseline.txt`。
- 計數：a1 6、a2 8、g1 2、g2 22、g3 4、g4 5、b 1、c 6、d 11、e 5、f 11（6+8+2+22+4+5+1+6+11+5+11 = 81）。預期值與實際輸出逐項相符，沒有因為不符而新增的 finding。
- (c6) `BackTitle()` 的 11 個樣板圖與 4 個函式呼叫逐一列出（`o1-audit.md` c6）：全是 UI 外框／標題／返回／關閉元素，不是對話框列表內容；零誤配無法在不實機下證明，登記 F-7（accept）。
- (e4) 編輯前基線：`GF2.py.before` 整檔複本、`GF2.diff-U0.before`（12 個 hunk）、CR=0／LF=780／TAB=0、sha256 `9a7c5aace6abb91f4886d1f35985f0817f2a622be5a2fa0e95800871a62c0df5`。
- Findings 與 disposition：
  - F-1 滾輪經 Chrome 遠端桌面是否有效沒有證據 → accept
  - F-2 捲動 steps=3 是估計值 → accept
  - F-3 `GF2.py` 有 12 個既有未 commit hunk、本案不 commit → accept
  - F-4 `hover(Location(960, 560))` 用絕對座標（非點擊、診斷用途）→ accept
  - F-5 `agent/PROJECT.md` CODE INDEX 行號過時 → defer（不在本案 targets）
  - F-6 GF2 `agent/PROJECT.md` 沒有「Contract 修復索引」表 → defer（不在本案 targets）
  - F-7 `BackTitle` 的「<」「X」樣板在捲動後的對話框是否可能誤配 → accept（即使匹配，效果是關閉對話框，與 BackTitle 目的一致）
- O1 結果：GREEN（checked 與 scope 對得上、每個 finding 都有 disposition）。

### O2 修復 — `GF2.py:250-254` 新增 5 行
- 編輯前閘門 P1：`evidence/o2-P1-before-edit.txt`，沒有 `-r ..\GF2` 行程（有 Nikke、Ankulua 的 run 與空白 SikuliX IDE PID 16184，未終止）；鎖檔內容只有 `lock`，持有者以 P1 判斷。
- 編輯後閘門 P1：`evidence/o2-P1-after-edit.txt`（2026-10-16 11:10:09），仍沒有 `-r ..\GF2` 行程。
- 編輯後核對（`evidence/o2-after-checks.txt`）：
  - (1) `diff` 輸出恰為 `249a250,254`（5 行新增、0 刪除，內容與 Contract 逐字相同）；hunk 總數 12；`@@ -233,3 +233,24 @@`；233 之後的 5 個 hunk 新行號各 +5；其餘內容行與基線相同（`GF2.diff-U0.after` 對照基線只差 index 行與這 5 行新增）。
  - (2) `sed -n 250,254p` 貼入證據；縮排 12／16／16／16／16。
  - (3) CR 0→0、LF 780→785（+5）、TAB 0→0；編輯後 sha256 `a072bfe9566385cab910c3ef1fa7851259f62817934cd94db7819651dcd3f5ac`（本次 commit 前再量一次，仍相同）。
  - (4) Jython 編譯：before／after 皆 `COMPILE_OK`；負向對照（縮排錯誤）如預期報錯（`evidence/o2-jython-compile.txt`）。這只驗語法，不驗名稱。
  - (5) 名稱可用性：`wheel`、`WHEEL_DOWN`、`hover`、`Location`、`sleep` 來自 `from sikuli import *`（`GF2.py:14`），`time` 來自 `import os,time`（`:4`）；對應 O1 的 g1／g2／g3／g4／a1／a2 列。
  - (6) 見上方編輯後閘門 P1。
- O2 結果：GREEN（以上為編輯結果的核對；**不等於存證效果已驗證**）。

### O3 文件同步 — 四個文件
- 檢查輸出：`evidence/o3-checks.txt`。
- (1) numstat：STATE.md 1／0、USER-PROMPT.md 13／0、item 9／0、PROCESS_LOG.md 7／0（新增／刪除）。
- (2) 行尾：PROCESS_LOG.md CR=840＝LF=840（維持 CRLF）；其餘三檔 CR=0。
- (3) 肯定句用語 grep：新增行命中 2 列，兩列皆為否定／限定句（STATE 新列「不寫『已修復』『已領取』」、item 判讀注意 (d)「出現領取鈕或『!』也不等於領取成功」）；肯定句數 0。
- (4) USER-PROMPT 的三行原話與標準字串 `cmp`：IDENTICAL（3 行、90 bytes）。
- (5) STATE 新列在檔案第 15 行，位於「10-07 更正」列（14）之後、「10-16 10:xx」列（16）之前。
- (6)(7) commit 順序：(i) `172d386` Contract-only（只含計畫 .md，不含 `evidence/`）→ (ii) `ba7428a` 文件同步（只含上述四個文件，無他人 WIP、無 `GF2.py`）→ (iii) 本 Evidence commit。`git log --name-status` 的驗證輸出附於 `evidence/o3-commit-order.txt`。
- O3 結果：GREEN（文件同步與 commit 順序）。

### 邊界與限度（照實寫）
- **存證效果未驗證**：還沒有任何真實輪次跑過這 5 行；`<HHMMSS>_DispatchScroll.png` 要等下一輪真實輪次（10-16 晚上輪起）才會出現。滾輪經 Chrome 遠端桌面是否真的捲動遊戲內對話框，沒有證據；沒捲動時這張會與 `_DispatchM355` 相同。
- 本案**沒有**點領取鈕（使用者選項 2，尚未授權、沒做）；就算畫面出現領取鈕，也不等於領取。
- `GF2.py` 仍是未 commit 的工作區內容（規則 6，要先問使用者；它還有 11 個既有 hunk）；沒有 push。
- `plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 仍 RED，本案不改它、不宣稱它。
- 未動 `common.py`、未連遠端、未終止任何行程（空白 SikuliX IDE PID 16184 未碰）。
