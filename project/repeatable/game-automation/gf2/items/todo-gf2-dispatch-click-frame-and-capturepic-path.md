# gf2-dispatch-click-frame-and-capturepic-path（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-dispatch-click-frame-and-capturepic-path`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-dispatch-click-frame-and-capturepic-path/`（45 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 兩項獨立的小修改，使用者 2026-10-15 已裁示要做：(1) `GF2.py` `LivingRoom()` 派遣里程碑 4 次點擊，每次點擊成功後多存一幀 `common.CapturePic`，讓 `plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 日後有「領取當下」的畫面可看；(2) 修 `Bahamut.py` 與 `Ankulua.py` 各自本地 `CapturePic` 的路徑組裝缺分隔符號（`...\0AutoLogDetail\<檔>.png` → Errno 13）。兩項**各自獨立、不合併成單一因果**；(1) 只加診斷截圖、不改任何控制流程、不判斷里程碑是否已領；(2) 只改路徑組裝那一行
inherits: project/repeatable/game-automation/gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md（第十一次節與「2026-10-15 使用者回覆」節：項目 (1) 的事實與選題來源）；plans/gf2-livingroom-dispatch-weekly-claim（O3 的 GREEN 條件，本 Contract 不改它、不宣稱它 GREEN）；project/repeatable/game-automation/gf2/agent/AGENT.md（P1 GF2 執行中不得改檔、P2 空白 IDE、規則 3 pic_click 為唯一點擊入口、規則 6 程式碼 commit/push 先問使用者、規則 7 無遊戲畫面證據不得宣稱已修、§4 收工前 USER-PROMPT.md）；commands/sikulix-maintain-method.md（規則1 註解只留一行指標、規則5 不編因果）；commands/sikulix-maintain-checklist.md（11 組）；commands/game-shared-change-guard.md（§0 先讀 game-sikulix-index、§A 並行 session、§C 不得過早宣稱已修好、§D 診斷收斂不追旁支）；project/repeatable/game-automation/sikulix-maintain-method/sop-run-validate.md（部署＝folder mode；純截圖不需 semaphore）
0.5 治理桶判斷：(1) 屬既有 `project/repeatable/game-automation/gf2/`（沿用，不新建）；(2) `Bahamut.sikuli`／`Ankulua.sikuli` 目前沒有任何 `project/` 專案目錄（`project/repeatable/game-automation/` 只有 ankulua-gf、game-scheduler、gf2、nikke、pokecard、sikulix-maintain-method；`ankulua-gf` 是另一個 session 的 GirlsFrontline Lua 專案，與 `Ankulua.sikuli/Ankulua.py` 無關），本次是一次性的單行路徑修補、不會反覆執行，**不新建 project 目錄**，記錄只放本 plan 的 Evidence
部署事實（以活的狀態為準，與文件衝突時活的狀態勝）：`SKL\GF2.bat`／`Bahamut.bat`／`Ankulua.bat` 都是 `runsikulix.cmd -r ..\<Name>.sikuli`（folder mode），所以**工作區的 `.py` 就是部署版**，改檔即生效於下一次啟動；`gf2/agent/PROJECT.md` §5 寫的「`Compress-Archive` 重打包 `SKL\GF2.skl`」與此衝突（`GF2.skl` mtime 2026-07-21，不在部署路徑上），本次**不重打包 .skl**；此衝突在 O1 登記為 finding（見 O1 findings 清單 F-5），disposition＝defer（共享文件、與本任務無關，不改 PROJECT.md）
不做（out-of-scope，記錄不處理）：`RebootV4.sikuli/RebootV4.py:36`（相同的 `"Detail\\"` 字串串接）與 `RebootV4.sikuli/RebootGun.py:15`（`str(LogPath) + str(content)+".png"`，連 `Detail` 都沒有）——使用者只指名 Bahamut 與 Ankulua，且 RebootV4 目前無排程啟動（見 `game-sikulix-index`「RebootV4 Is Not an Obstacle」），**不改、各登記為 finding defer 給使用者**；`libs/common.py`（共用檔案，其 `CapturePic` 本來就用 `os.path.join`，是正確樣板，GF2 工作一律唯讀）；`module.sikuli`／`sample.sikuli` 的 `CapturePic` 定義（盤點分類即可）；`_archived/**`；GF2 派遣區塊其他任何邏輯（進頁重試、確認鍵 `exist`、`GetRewardClick`、`_DispatchClaimed`／`_DispatchPageIn`／`_DispatchGuardFalse` 三個既有存證）；`GF2.py` 檔尾任務切換註解區塊（AGENT 規則 2）；`gf2/agent/PROJECT.md`（§3 CODE INDEX 行號本就已偏移，+1 行不重生、不手改；§5 部署段不改）；`plans/gf2-livingroom-dispatch-weekly-claim/**`（其 Contract 已凍結且有 Evidence，本任務不改它、不判它 GREEN）；`nikke`／`pokecard`／`ankulua-gf` 等其他 session 的檔案與 workflow-backup 工作區中他人的未 commit 修改
已知殘餘風險（accept，非 finding）：(a) `CapturePic` 只保證攔住 Python 層 `Exception`，Java 層例外是否被攔住沒有證據；(b) 新增存證幀在遊戲內「點擊後那一瞬間」是否真的拍到領取畫面，要等某次含「!」里程碑的真實輪次之後看 `Detail\*_DispatchM*.png` 才知道，本 Contract 不主張；(c) 4 個里程碑每輪都存（含沒有「!」、不可領的輪次），每輪多 4 張 png，磁碟成本接受；(d) 「P1 檢查通過」到「寫檔」之間 scheduler 可能剛好啟動該腳本——編輯是瞬間動作、且 SikuliX 啟動時才讀檔，風險低，接受；(e) 把 P1（原文只約束 `GF2.py`）延伸到 `Bahamut.py`／`Ankulua.py` 是本 Contract 自己選的保守做法，不是 AGENT 規則
Commit 政策：(i) `Bahamut.py`、`Ankulua.py` 在 game-automation repo 目前無未 commit 修改（`git diff -U0` 0 hunk、路徑限定 `git status --short` 為空，起草時實測）；AGENT 規則 6 是 GF2 專案的規則，使用者 2026-10-15 的指示只對 `GF2.py` 的 commit/push 點名要依規則 6，沒有對這兩個檔案設限；這兩個檔案改完各做**各自 1 個**本機 commit（比照 `plans/nikke-backtitle-timeout-capturepic` O3：本機、不 push），並在最終回報告知使用者；(ii) `GF2.py` 在工作區有 12 個未 commit hunk（起草時實測；含使用者的限時活動日期／圖檔設定、MarketEnterFree 修改，以及整段派遣區塊本身——派遣區塊自 2026-10-09 起一直是未 commit 的工作區內容，HEAD 版沒有 `for dx`、`_DispatchPageIn`、`_DispatchClaimed`），所以「HEAD 快照＋只加該行」做不出獨立 commit。**本任務不 commit `GF2.py`**，只改工作區，明確交給使用者決定（承認這與「改動應被追蹤」有張力；理由只有「隔離不可能」這一條，另依 AGENT 規則 6 commit/push 本來就要先問使用者）；(iii) workflow-backup 的 `gf2/STATE.md`、`gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md`、`gf2/runtime/PROCESS_LOG.md`、`gf2/USER-PROMPT.md` 以路徑限定 commit、不 push（使用者常設：commit 只是備份），commit 前先 `git diff` 確認只含本任務行
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/GF2.py
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Bahamut.sikuli/Bahamut.py
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Ankulua.sikuli/Ankulua.py
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/USER-PROMPT.md
  - project/repeatable/game-automation/gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
  - plans/gf2-dispatch-click-frame-and-capturepic-path/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點兩項改動的影響面與規則符合性：(a) 字串串接組 `Detail\` 路徑的位置；(a2) 其他缺分隔符號的 `LogPath` 串接；(b) 所有非 `_archived` 的 `def CapturePic`；(c) `Bahamut.py`、`Ankulua.py` 內所有 `CapturePic(` 出現處；(d) `GF2.py` 派遣迴圈的 4 次迭代與 `pic_click`／`CapturePic` 的簽名、預設 `delay`、檔名截斷規則；(e) `sikulix-maintain-checklist.md` 11 組；(f) 共用檔案、跨 session 與既存行程檢查；(g) 3 個程式檔改動前的基線；(h) Bahamut 現有 `CapturePic Error` 的活證據
    scope: |
      所有 grep 一律在 Git Bash（不是 PowerShell）下、於 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new` 執行，指令如下，evidence 必須逐字貼出指令與原輸出（不得改寫指令）：
      (a) `grep -rnF --include=*.py -e 'Detail\\' . | grep -v '/_archived/'` → 預期 5 列：`Ankulua.py:29`、`Bahamut.py:29`、`EBFixTest.sikuli/EBFixTest.py:17`、`EBFixTest.py:18`、`RebootV4.sikuli/RebootV4.py:36`；分類：Ankulua／Bahamut＝fix（O3）；RebootV4＝defer；EBFixTest 兩列＝accept（寫死的正確絕對路徑 `...\0AutoLog\Detail\...png`，不是串接）；使用者口述 Ankulua 是 :30，實測 :29，以實測為準；
      (a2) `grep -rnE --include=*.py 'LogPath\)? *\+ *str\(content\)' . | grep -v '/_archived/'` → 預期 1 列：`RebootV4.sikuli/RebootGun.py:15`；分類：defer（連 `Detail` 都沒有，不是本次範圍）；
      (b) `grep -rn --include=*.py 'def CapturePic' . | grep -v '/_archived/'` → 預期 7 列：`Ankulua.py:24`、`Bahamut.py:24`、`libs/common.py:199`、`module.sikuli/module.py:7`、`RebootV4.sikuli/RebootGun.py:9`、`RebootV4.sikuli/RebootV4.py:29`、`sample.sikuli/sample.py:8`；逐列分類路徑組裝方式（`os.path.join`／字串串接／其他）；
      (c) `grep -n 'CapturePic(' Bahamut.sikuli/Bahamut.py Ankulua.sikuli/Ankulua.py` → 預期 4 列：`Bahamut.py:24`（def）、`:67`、`:70`（呼叫，皆 `CapturePic(str(time.strftime('%H%M%S')) + "_Bahamut")`）、`Ankulua.py:24`（def）；即 Bahamut 2 個呼叫、Ankulua 0 個呼叫（休眠）；
      (d) 4 次迭代（`dx` ＝ 31／139／247／355，對應 5／10／15／25 次里程碑）；另須讀 `libs/common.py` 的 `pic_click`（簽名 :219，`delay=None` 預設）與 `CapturePic`（:199-217）寫明：點擊成功後 `pic_click` 是否內含等待、新增存證會落在哪個時間點、檔名 `HHMMSS_DispatchM<dx>` 最長長度（dx=355 → 6＋13＝19）與 22 字元截斷上限的關係；
      (e) 11 個群組；
      (f) 4 項：(f1) evidence 載明已 `Skill("game-sikulix-index")`；(f2) 1 次 `ListAgents` 輸出（§A；判斷同儕 session 是否在動 `GF2.py`／`Bahamut.py`／`Ankulua.py`，用 `git status`／mtime 佐證，不憑猜）；(f3) 1 次 game-automation `git status --short -- libs/common.py` 的檢查（預期空，本任務不碰）；(f4) AGENT P2：記錄當下無 `-r` 的空白 SikuliX IDE 行程（起草時為 PID 8416，`javaw.exe -jar ...SKL\sikulix.jar`，建立於 2026-10-13）為既存狀態，disposition＝accept（與本任務無關，不終止、不詢問；理由寫進 evidence）；
      (g) 3 個程式檔改動前基線：`git diff -U0 -- <檔>` **全文存檔**（GF2.py 預期 12 個 hunk，Bahamut／Ankulua 預期 0）、CR／LF／tab 數、sha256；另 `git status --short -- Bahamut.sikuli Ankulua.sikuli` 輸出（預期空）；
      (h) Bahamut 現有 bug 的活證據：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Bahamut_2026-10-15_Log.txt` 內的 `CapturePic Error: [Errno 13]` 條目（起草時 2 筆：約 04:06:09 與 04:06:40，路徑形如 `...\0AutoLogDetail\<HHMMSS>_Bahamut.png`），逐筆貼出，作為 O3 後續觀察的基線
      O1 須登記的 findings（每筆都要 disposition）：F-1 RebootV4.py:36 同型 bug＝defer；F-2 RebootGun.py:15 缺分隔符號＝defer；F-3 EBFixTest 兩列＝accept；F-4 Ankulua `CapturePic` 無呼叫處（休眠）＝accept，O3 只能驗證路徑運算式；F-5 `gf2/agent/PROJECT.md` §5 重打包 `.skl` 與實際 folder mode 衝突＝defer；F-6 空白 IDE PID＝accept（f4）；其餘審核中新發現者另列
    verification: evidence 的 `checked` 等於 (a)5＋(a2)1＋(b)7＋(c)4＋(d)4＋(e)11＋(f)4＋(g)3＋(h)2＝41，並逐項列出枚舉（上列指令與原輸出、11 組逐組「適用／不適用＋一句理由」、`ListAgents` 輸出、基線數字與基線全文檔案路徑）；任一項實際計數與 scope 不符要在 evidence 明寫差異與原因（例如 (a) 多出第 6 列就要列出並分類）；(d) 必須用程式碼證明新增行只在 `if not common.pic_click(...dx,49...): break` 通過之後才執行（點擊成功後才存）、且不影響後面 `common.pic_click("1764694778770.png"...)` 與 `GetRewardClick()` 的順序；(b) 要明寫 `common.CapturePic` 才是正確樣板（`os.path.join(str(LogPath), "Detail", str(content) + ".png")`）；每個 finding 都有 disposition（fix／accept／defer），F-1、F-2、F-5 必須出現且 disposition＝defer
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 項目 (1)。`GF2.py` 的 `LivingRoom()` 派遣迴圈 `for dx in (31, 139, 247, 355):` 內，在 `if not common.pic_click(Pattern("1764309017387.png").targetOffset(dx,49), ...): break` 之後、`common.pic_click("1764694778770.png", ...)` 之前，恰好新增 1 行，縮排與同迴圈其他語句相同（12 個空格）：`            common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchM%d" % dx) # plans/gf2-dispatch-click-frame-and-capturepic-path（2026-10-15）：點擊後存證`；除此之外該檔案內容與改動前逐字相同（包含使用者既有的 12 個未 commit hunk 的內容）；控制流程、`break` 條件、確認鍵 `exist`、`GetRewardClick()`、`_DispatchPageIn`／`_DispatchClaimed`／`_DispatchGuardFalse` 三個既有存證全部不變
    verification: 【編輯前閘門】(P1) `Get-CimInstance Win32_Process` 篩 `java.exe`／`javaw.exe` 的 CommandLine，沒有任何含 `-r ..\GF2`（`GF2.sikuli`）的行程，輸出原文入 evidence；有就不得編輯、停下記錄、依「等待協定」處理；(P1b) `RemoteRun_lock.txt` 內容入 evidence（只讀，不動）；編輯前**立即**把現行 `GF2.py` 複製到 scratchpad 作 before 快照並記 sha256。【編輯後】(1) before vs after `diff`：只有上述 1 個新增行、0 個刪除行，行落在 `break` 與確認鍵 `pic_click` 之間；(2) `git diff -U0 -- GF2.py` 與 O1(g) 基線全文比對：hunk 數仍為 12；**忽略 `@@` 標頭行號**後，其餘 11 個 hunk 的內容行逐行相同；派遣 hunk（基線標頭 `@@ -233,3 +233,18 @@`）的 `+` 行由 18 變 19、`-` 行 3 行不變（標頭變 `+233,19`），多出的那一行恰為上述新增行；後面各 hunk 的新檔行號各 +1 屬預期（evidence 列出對照）；(3) Jython 語法檢查：用 `D:\Tools\sikulixide-2.0.5.jar` 的 `org.python.util.jython` 跑凍結腳本 `compile(open(f,'rb').read(), f, 'exec'); print('COMPILE_OK')`（腳本存 `plans/gf2-dispatch-click-frame-and-capturepic-path/evidence/jy_compile.py`，f 取自命令列）；before、after 各跑一次，輸出原文入 evidence 且皆為 `COMPILE_OK`；另對刻意縮排錯誤的暫存檔跑同一指令作負向對照，必須沒有 `COMPILE_OK` 且錯誤指到縮排行；(4) 位元組層：CR 仍為 0、LF 恰好 +1（779→780）、新增行無 tab、用 `awk match(/^ */)` 量得縮排為 12 個空格；(5) 檔名長度計算：dx 取 31／139／247／355 的 `HHMMSS_DispatchM<dx>` 長度分別為 18／19／19／19，皆 ≤ 22（evidence 列出計算）；(6) 本次不得宣稱「已修復」「已領取」，evidence 只能寫「診斷已部署、尚未被含『!』里程碑的真實輪次觸發、存證效果未驗證」，直到某次真實輪次在 `0AutoLog\Detail\` 看見 `<HHMMSS>_DispatchM*.png` 並已開圖看過，才可補寫觀察結果（列為後續觀察，不阻擋本 Contract 完成）；**不得**為了驗證而連遠端、啟動 GF2 或手動觸發排程（AGENT 規則 4）
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 項目 (2)。`Bahamut.py:29` 與 `Ankulua.py:29` 各自**恰好 1 行**由 `        New_spath = str(common.LogPath) + "Detail\\" + str(content) + ".png"` 改為 `        New_spath = os.path.join(str(common.LogPath), "Detail", str(content) + ".png")`（縮排 8 個空格不變；寫法對齊 `libs/common.py:212` 的 `os.path.join`）；兩個檔案其餘內容與改動前逐字相同；不新增 import（兩檔頂端 try 區塊皆已 `import os`，audit 須開檔核對）；不改 `CapturePic` 的其他行（`item[0:22]` 截斷、`capture(Screen())`、`shutil.move`、`except` 內 `savelog`）
    verification: 【等待協定（兩個檔案共用）】編輯前閘門：(P1) `Get-CimInstance Win32_Process` 篩 `java.exe`／`javaw.exe` 的 CommandLine，沒有含 `-r ..\Bahamut`（改 Bahamut.py 時）／`-r ..\Ankulua`（改 Ankulua.py 時）的行程，輸出原文入 evidence；(P1b) `RemoteRun_lock.txt` 內容入 evidence（只讀）。起草時實測 `-r ..\Ankulua.sikuli`（PID 18988、子行程 20328，建立於 2026-10-15 10:10:08）**正在執行**、鎖檔內容 `lock`。行程存在時：不得終止、不得強行編輯；每 2 分鐘重查一次，**最長等 60 分鐘**；逾時仍未結束，該檔案標記 **BLOCKED**，停止該檔案相關的後續步驟（編輯、O3 驗證、該檔案的 commit），其餘 outcome 的步驟（含另一檔案的 commit、O4(c) 文件同步、Evidence）照常進行，已完成的部分原樣保留，**回報使用者並交由使用者裁示**，該檔案項目與 O3 不得判 GREEN，也不得用「跳過」或縮小範圍換取 GREEN。每個檔案編輯前**立即**複製到 scratchpad 作 before 快照並記 sha256。【編輯後（每檔各一份證據）】(1) before vs after `diff`：恰好 1 行被取代（`1c1` 形式），新舊行逐字符合上述；(2) Jython 語法檢查同 O2(3)（before／after 皆 `COMPILE_OK`，負向對照有效）；(3) 位元組層：CR 仍為 0、LF 不變、無 tab；(4) **路徑運算式實測**：用 Jython 以真實 LogPath 字串 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（evidence 先從 `libs/common.py:41` 開檔核對 `LogPath = os.path.join(BasePath,"Ankulua","0AutoLog")`，以及 `Bahamut.py`／`Ankulua.py` 的 `BasePath` 值，證明這個字串就是實際值）分別算舊式與新式：舊式結果必須是 `...\0AutoLogDetail\x.png`（重現 bug），新式必須是 `...\0AutoLog\Detail\x.png`，且 `os.path.isdir(os.path.dirname(新式))` 為 True；輸出原文入 evidence；(5) 編輯前後各跑一次 `git status --short -- Bahamut.sikuli Ankulua.sikuli`：編輯前為空，編輯後只多對應的 `.py`；(6) 本次不得宣稱「已修復」，evidence 寫「路徑運算式已驗證、真實輪次尚未驗證」；Bahamut 的真實輪次驗證列為後續觀察：下次 `Bahamut.bat` 跑完後，以**修正時間點之後新增**的 `Bahamut_<遊戲日>_Log.txt` 條目為準（`CapturePic Error` 新增 0 筆；log 按遊戲日命名，同日舊的 2 筆 [O1(h) 基線] 會留在同一檔，所以不能用整檔計數），且 `Detail\` 出現 2 張修正後時間的 `<HHMMSS>_Bahamut.png`；`Ankulua.py` 沒有呼叫處，真實輪次**無法**驗證，evidence 要明寫此限制，只主張「路徑運算式正確」
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: game-automation repo 的 commit 與文件同步：(a) `Bahamut.py`、`Ankulua.py` 各自做成 **1 個**獨立本機 commit（每個 `git show --stat` 恰好 1 個檔案、1 insertion／1 deletion），**不 push**；各檔案在自己的 O3 驗證完成後即可 commit，不必等另一個檔案（若 Ankulua 因等待協定 BLOCKED，則只有 Bahamut 的 commit，Ankulua 的 commit 留待使用者裁示後補，且 O3／O4 不得判 GREEN）；(b) `GF2.py` **不 commit**，只改工作區，Evidence 內可 grep 到字樣「GF2.py 已改工作區、未 commit，待使用者決定」及原因（派遣區塊本身為未 commit 內容、HEAD 快照隔離做不出來、AGENT 規則 6）；(c) workflow-backup 的文件：`gf2/STATE.md`（「已完成索引」章節中、以列首文字「派遣次數獎勵進頁重試＋里程碑領取（`GF2.py` 派遣區塊）」為錨點的那一列〔起草時為 :74，不依賴行號〕，因新增存證幀是為該列的 O3 服務；追加診斷存證已部署的現況）、`gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md`（追加 2026-10-15 段：存證幀已加、檔名 `<HHMMSS>_DispatchM31／139／247／355`、去哪看、判讀注意、O3 仍 RED）、`gf2/runtime/PROCESS_LOG.md`（append 本次一節，CRLF）、`gf2/USER-PROMPT.md`（AGENT §4：verbatim append 使用者 2026-10-15 的指示原文「3 點擊後多存可以 / Bahamas 路徑幫他修 / 用 /project-run 處理」）以路徑限定 commit、不 push；(d) 本 Contract 的 Evidence 寫入 `plans/gf2-dispatch-click-frame-and-capturepic-path/`（本 `.md` 的 Evidence 段落與 `evidence/`），Contract commit 早於 Evidence commit 與任何碰 `targets` 的 commit
    verification: 【game repo 閘門，任一不過就停下記錄】(G1) `git diff --cached --name-only` 在 `git add` 之前為空；(G2) `git add` 只加該檔案後，`git diff --cached --name-only` 恰好是該檔案，`git diff --cached` 恰好 1 個 hunk、1 刪 1 增；(G3) `git add` 到 `git commit` 在同一條 shell 指令內連續執行（共用 index 競態），commit 用路徑限定；(G4) 編輯前記錄 `git status --short` 全清單與 `git status -sb` ahead 數（起草時為 ahead 3）。【commit 後】每個 commit：`git show --stat <hash>` 恰好 1 個檔案、`1 insertion(+), 1 deletion(-)`；`git status -sb` ahead 比 commit 前多恰好 1（若期間他人並行 commit 要註明）；`git status --short` 與 G4 相比只差這個檔案（其餘差異需可歸因於他人並行動作並逐條註明）；未執行任何 `git push`；`GF2.py` 在 `git status --short` 中仍為 ` M`（確認沒被誤納入），且 `git diff -U0 -- GF2.py` hunk 數仍為 12。【workflow-backup】編輯前各存複本；編輯後 `diff` 只含本任務新增／修改的行；**對編輯前後 diff 的 `>` 新增行**（不是對整檔）做 Grep，「已修復」「已解決」「已領取」計數須為 0，新增文字也不得用否定式引述這三個詞（例如「不是已修復」也算違規，要改寫成「尚未驗證」之類不含這三詞的說法）；`STATE.md` 只動一列（上述錨點那列）並在 evidence 列出該列前後全文；`PROCESS_LOG.md` 編輯前後 CR 數都等於 LF 數（起草時基線 802／802）；`USER-PROMPT.md` 新增條目含日期 2026-10-15，格式比照既有條目（`YYYY-MM-DD — 標題`＋`> 原文`＋`---`，LF），其原文必須與使用者當次原始訊息**逐字相同**，執行時與對話中的原訊息逐字比對，不得自行校正錯字（草案內抄錄的字串僅供定位，以原始訊息為準）；commit 前 `git diff --cached --name-only` 只含這 4 個文件；commit 在 Contract commit 之後。【Evidence commit】`git diff --cached --name-only` 只含 `plans/gf2-dispatch-click-frame-and-capturepic-path/` 底下路徑；Contract 區塊在 Evidence 出現後未被修改（寫入前後 Contract 區塊 sha256 一致，存 `evidence/contract-block-sha.txt`）
completion: all outcomes GREEN

## 修訂記錄
- 2026-10-15 QA 第 1 輪不核准後修訂（Evidence 尚未存在、Contract 尚未進 git）：F1 O1 scope 凍結 (a)(a2)(c) 的 grep 指令與預期列數（5／1／4）、EBFixTest 分類 accept、RebootGun.py:15 登記 defer；F2 O1(g) 改存 `-U0` 基線全文、O2(2) 改為忽略 `@@` 行號、給出可判定的 hunk 行數；F3 O3 寫入等待協定（2 分鐘輪詢、最長 60 分鐘、逾時 BLOCKED 回報使用者、不得 GREEN）、O4(a) 改成每檔各 1 個 commit、明寫 P1 延伸是本 Contract 的保守選擇與競態接受；F4 commit 政策收斂為「隔離不可能」單一理由、刪除對先例 O4 的類比、說明規則 6 屬 GF2 專案；F5 targets 與 O4(c) 補 `gf2/USER-PROMPT.md`、PROJECT.md §5 衝突登記為 F-5；F6 O3 後續觀察改為修正後新增條目、O1(h) 納入現有 2 筆 `CapturePic Error` 為基線；F7 O4(c) 指定 STATE.md :73 一列、禁用詞改對 diff 新增行 grep 且不得否定式引述；F8 O1(f4) 納入空白 IDE PID 8416 為 accept；F9 O3(5) 改路徑限定 `git status`。checked 由 33 改為 41。第 2 輪不核准後再修訂：G1 O2(2) 的 `+` 行數 15→16 更正為 18→19；G2 O4(c) STATE.md 改以「已完成索引」章節內列首文字為錨點（:74 那列）；G3 O3 BLOCKED 條款限縮為該檔案相關步驟；G4 USER-PROMPT 原文須逐字比對原始訊息；G5 O1 scope 開頭（第 23 行）grep 指令註明在 Git Bash（不是 PowerShell）執行（第 3 輪 QA H1 指出第一版 G5 未落到本文，已補）。

## Evidence        <- 執行者 2026-10-15 寫入；Contract 區塊（上面）未修改，寫入前 sha256 見 `evidence/contract-block-sha.txt`
執行環境：`/qa-execution-mode` 已載入；`Skill("game-sikulix-index")` 已載入（O1(f1)）；所有原始輸出在 `plans/gf2-dispatch-click-frame-and-capturepic-path/evidence/`（檔名見各項）。時間皆為本機 2026-10-15。

### 總狀態
| outcome | 狀態 | 一句話 |
|---|---|---|
| O1 稽核 | GREEN（checked＝41；(a) 有一項需 QA 注意的指令與預期差異，見下） | 盤點、基線、finding 全數有 disposition |
| O2 GF2.py 加 1 行 | GREEN（診斷已部署；存證效果未驗證） | 1 行、diff／hunk／Jython／位元組／檔名長度皆過 |
| O3 路徑修 | Bahamut GREEN（路徑運算式已驗證、真實輪次尚未驗證）；Ankulua GREEN（同上，且 `Ankulua.py` 沒有 `CapturePic` 呼叫處，真實輪次無法驗證） | Ankulua 依等待協定等到 11:20:37 閘門開啟（T0 起約 45 分鐘，未逾 60 分鐘），未終止任何行程 |
| O4 commit 與文件同步 | GREEN | Bahamut `27ca60c`、Ankulua `b225041`、workflow-backup 文件 `aec930e`；皆未 push；`GF2.py` 未 commit |

補充：本 Contract 不判 `plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 為 GREEN，它仍是 RED；診斷已部署、尚未被含「!」里程碑的真實輪次觸發、存證效果未驗證。

### O1 稽核（`evidence/O1_*.txt`、`O1_efh_enumeration.md`）
- checked＝41＝(a)5＋(a2)1＋(b)7＋(c)4＋(d)4＋(e)11＋(f)4＋(g)3＋(h)2，逐項枚舉見 `O1_efh_enumeration.md`（(b) 分類表、(d) 程式碼證明、(e) 11 組、(f1–f4)、(g)(h) 指向）。
- 指令逐字與原輸出：`O1_abc_grep.sh`／`O1_abc_grep.txt`（Git Bash，腳本檔執行，無工具層跳脫）。(a2)＝1 列 `RebootGun.py:15`、(b)＝7 列、(c)＝4 列，皆與預期相符。
- **(a) 計數差異（必讀）**：Contract 的 (a) 指令逐字執行**實得 3 列**（`Ankulua.py:29`、`Bahamut.py:29`、`RebootV4.py:36`），不是預期的 5 列。原因：`-F -e 'Detail\\'` 在 sh 單引號內是「Detail 加兩個反斜線」，只吻合原始碼字串 `"Detail\\"`，不吻合 EBFixTest 兩列 raw string 內的單一反斜線。預期的 5 列在單反斜線 pattern（`O1_a_variant.sh`／`O1_a_variant.txt`，-F 與 ERE 兩種寫法）下成立：多出的 2 列就是 `EBFixTest.py:17`、`:18`，分類 accept（F-3）。沒有第 6 列。本 Evidence 的 (a)＝5 是「逐字指令 3 列加變體補出 2 列」，此差異請 QA 裁量是否接受。第一次內嵌執行曾因 Bash 工具層把 `\\` 縮成 `\` 而得 5 列，該輸出不是指令逐字的結果，不作為證據。
- (d)：新增行只在 `if not common.pic_click(...dx,49...): break` 未 break（點擊成功）時執行；落在里程碑點擊後約 0.5 秒（`pic_click` 預設 `delay=0.5`，`_do_click` 內 `click` 後 `sleep(delay)`；`method="wait"` 回傳 Match）；之後的確認鍵 `pic_click` 與 `GetRewardClick()` 順序不變；`common.CapturePic`（`libs/common.py:212`）才是正確樣板 `os.path.join(str(LogPath), "Detail", str(content) + ".png")`；檔名長度 18／19／19／19 皆 ≤ 22。
- (e)：適用 3 組（1、5、6）、不適用 8 組，共 11 組，逐組理由見 `O1_efh_enumeration.md`。
- (f2)：**偏離 Contract**：執行者工具集沒有 `ListAgents`（ToolSearch 查不到），改以 `list_sessions`（11 個其他 session 皆未在跑）加檔案層佐證（mtime、`git diff -U0` 基線、路徑限定 `git status`）判斷沒有同儕 session 動這三個檔案；這不是 Contract 指定的證據形式，請 QA 裁量。
- (g)：`O1_g_baseline.txt`（CR／LF／tab、sha256、G4 ahead＝3）、`O1_baseline_diff_U0_GF2.txt`（12 hunk 全文）、`O1_baseline_diff_U0_Bahamut.txt`／`_Ankulua.txt`（0 hunk）、`O1_G4_status_before.txt`（263 行）。
- (h)：`O1_d_h_sources.txt`：`Bahamut_2026-10-15_Log.txt` 第 6、7 行兩筆 `CapturePic Error: [Errno 13]`（04:06:40、04:06:09），路徑形如 `...\0AutoLogDetail\040639_Bahamut.png`。

#### Findings 與 disposition
| id | 內容 | disposition |
|---|---|---|
| F-1 | `RebootV4.py:36` 同型 `"Detail\\"` 串接 bug | defer（使用者只指名 Bahamut／Ankulua；RebootV4 無排程啟動） |
| F-2 | `RebootGun.py:15` `str(LogPath) + str(content)+".png"`，連 `Detail` 都沒有 | defer |
| F-3 | `EBFixTest.py:17`、`:18` 寫死的正確絕對路徑，不是串接 | accept |
| F-4 | `Ankulua.py` 的 `CapturePic` 沒有任何呼叫處（休眠） | accept；O3 只能驗證路徑運算式 |
| F-5 | `gf2/agent/PROJECT.md` §5「重打包 `.skl`」與實際 folder mode 部署衝突 | defer（共享文件，不改） |
| F-6 | 空白 SikuliX IDE PID 8416（`javaw.exe -jar ...SKL\sikulix.jar`，無 `-r`，2026-10-13 11:21:13 起） | accept（`O1_f4_processes.txt`；不終止、不詢問） |
| 其他 | 無額外 finding。附記：O4 後檢查時，基線 `git status --short` 中的未追蹤檔 `Ankulua/GirlsFrontline/image/00CombatEnterFail.png` 一度不在清單（`O4_post_ankulua_checks.txt`），非本任務操作；QA 事後核對該檔在原路徑存在（mtime 2026-09-15）、`git status --short` 與基線 263 行零差異，故為暫時性狀態，與本任務無關 | accept（外部並行動作，已註明） |

### O2 `GF2.py` 加 1 行（`O2_*.txt`、`jy_compile.py`）
- 閘門：`O2_P1_gate_GF2.txt`（10:36:13：無 `-r ..\GF2` 行程；當時有 PokeCard PID 13256／13780 與 Ankulua PID 18988／20328 在跑，鎖檔內容 `lock`、mtime 10:05:39，只讀記錄）；編輯前快照 sha256 `dd224d32a30dc62f58234600a5338325a5f20523e8df2f899ab02b6cf3dd8b7e`（`O2_before_snapshot_sha.txt`）。
- (1) diff：恰好 `247a248`，1 行新增、0 刪除，落在 `break` 與確認鍵 `pic_click` 之間。(2) hunk 數仍 12；忽略 `@@` 行號後只多該新增行；派遣 hunk `+18` 變 `+19`、`-3` 不變（`O2_after_diff_U0_GF2.txt`、`O2_after_checks.txt`）。(3) Jython before／after 皆 `COMPILE_OK`，負向對照無 `COMPILE_OK`（`O2_jython_compile.txt`）。(4) CR 0、LF 779 變 780、tab 0、縮排 12 空格；編輯後 sha256 `9a7c5aace6abb91f4886d1f35985f0817f2a622be5a2fa0e95800871a62c0df5`。(5) 檔名長度 18／19／19／19 皆 ≤ 22。(6) 未連遠端、未啟動 GF2、未手動觸發排程。
- **GF2.py 已改工作區、未 commit，待使用者決定**。原因：(i) 派遣區塊本身自 2026-10-09 起就是未 commit 的工作區內容（HEAD 版沒有 `for dx`、`_DispatchPageIn`、`_DispatchClaimed`），且檔案另有 11 個其他未 commit hunk，HEAD 快照隔離做不出獨立 commit；(ii) AGENT 規則 6：程式碼 commit／push 先問使用者。O4 後檢查：`GF2.py` 在 `git status --short` 仍為 ` M`、`git diff -U0` 仍 12 hunk（`O4_post_bahamut_checks.txt`、`O4_post_ankulua_checks.txt`）。
- 結論用語：診斷已部署、尚未被含「!」里程碑的真實輪次觸發、存證效果未驗證。要看效果：下次真實輪次後查 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\` 的 `<HHMMSS>_DispatchM31／139／247／355.png` 並開圖看過。

### O3 路徑修
兩檔 line 29 皆改為 `        New_spath = os.path.join(str(common.LogPath), "Detail", str(content) + ".png")`；`import os` 兩檔頂端皆已存在；`LogPath = os.path.join(BasePath, "Ankulua", "0AutoLog")`（`libs/common.py:41`），兩檔 `BasePath = r"<DROPBOX-ROOT>\Game"`（line 16）。
- **Bahamut**（`O3_P1_gate_Bahamut.txt`、`O3_Bahamut_*`）：閘門通過（無 `-r ..\Bahamut`）；before sha256 `a89360d6…eb2350`，after `e7a8cd65…bc6b9`；diff 恰好 `29c29`；Jython before／after `COMPILE_OK`，負向對照錯誤指到 line 29（訊息為 `mismatched input '' expecting DEDENT`，不是 IndentationError，仍指向被插入的錯誤縮排行）；CR 0／LF 89／tab 0 不變；路徑運算式實測：舊式 `...\0AutoLogDetail\x.png`（重現 bug）、新式 `...\0AutoLog\Detail\x.png`、`isdir(dirname(新式))`＝True、舊式 False；編輯前 `git status --short -- Bahamut.sikuli Ankulua.sikuli` 為空，編輯後只多 `Bahamut.py`。結論：**路徑運算式已驗證、真實輪次尚未驗證**。
- **Ankulua**（等待協定，`O3_Ankulua_wait_log.txt`、`ankulua_wait.ps1`、`O3_P1_gate_Ankulua.txt`、`O3_P1_gate_Ankulua_2.txt`）：起草時 `-r ..\Ankulua`（PID 18988／20328，10:10:08 起）在執行；T0＝10:35:56、每 120 秒輪詢，11:17:56 仍 2 行程；11:19:56 輪詢為 0 行程、鎖檔不存在（腳本記為 GATE OPEN），但排程器在 11:19:58 又起一輪（PID 2756／1988，PPID 18096），11:20:18 的 P1 重查看到它們，**當下沒有編輯**（`O3_P1_gate_Ankulua.txt`），等待照原 T0／截止時間（11:35:56）繼續；11:20:37 輪詢為 0 行程、鎖檔不存在；11:21:57 完整 P1 重查 0 行程（`O3_P1_gate_Ankulua_2.txt`）；11:22:05 再驗 sha256 仍為 before 快照值且行程數 0，隨即編輯。全程未終止行程、未強行編輯。before sha256 `62DFE4041C1D8305141B1BC911D6018A9C8D39819B63E51D810ADD6524497CEC`，after `8579f109520ab1d2a83a7e009b685a9fdd0f761c052bbfff90d5e94a30f34ea8`；diff 恰好 `29c29`；Jython before／after `COMPILE_OK` 且負向對照有效；CR 0／LF 160／tab 0 不變；路徑運算式實測同 Bahamut（`O3_Ankulua_after_checks.txt`）。結論：**路徑運算式已驗證**；`Ankulua.py` 沒有 `CapturePic` 呼叫處（F-4），真實輪次**無法**驗證，只主張「路徑運算式正確」。
- 殘餘競態（Contract 殘餘風險 d 的實例）：編輯在 P1 重查約 8 秒後，而排程器曾在 11:19:58 重啟該腳本；O4 commit 前（11:23:03，`O4_Ankulua_commit.txt` 的 P1b）與 commit 後各再查 `-r ..\Ankulua` 行程數皆為 0，未見編輯期間有執行中的 Ankulua 行程。

#### Bahamut 後續觀察（不阻擋本 Contract，尚未發生）
Bahamut 編輯時間約 10:37–10:38（P1 閘門 10:37:35、編輯後檢查 10:38:07）。截至 11:25，`Bahamut_2026-10-15_Log.txt` 最後寫入 04:06:42（今日已跑完並寫 finish semaphore），**修正後尚無任何 Bahamut 真實輪次**，所以「新增 `CapturePic Error` 0 筆」與「`Detail\` 新增 `<HHMMSS>_Bahamut.png`」都還沒有觀察值（`Detail\` 目前沒有任何 `*_Bahamut.png`）。判定方式：下次 `Bahamut.bat` 跑完後，以修正時間點之後新增的 log 條目為準，`CapturePic Error` 新增 0 筆，且 `Detail\` 出現 2 張修正後時間的 `<HHMMSS>_Bahamut.png`；同日舊的 2 筆（O1(h) 基線）會留在同一檔，不能用整檔計數。

### O4 commit 與文件同步
- **Bahamut**：`27ca60c033501a66d743d86c778ed79ca2b6e586`，1 file、1 insertion(+)、1 deletion(-)（`O4_Bahamut_commit.txt`）。G1 commit 前 cached 為空；G2 add 後 cached 恰好該檔、1 hunk、1 增 1 刪；G3 add 與 commit 在同一條 shell 指令、路徑限定；ahead 3 變 4（`d274376` 為 10/8 既有 commit、本就在 ahead 3 基線內，非並行 commit；QA 更正）；`git status --short` 前後差異為空（`O4_post_bahamut_checks.txt`）。
- **Ankulua**：`b225041fa6eb29041d99c4ef3742f8753454cd0e`，1 file、1 insertion(+)、1 deletion(-)（`O4_Ankulua_commit.txt`）。G1–G3 同上；ahead 4 變 5；`git status --short` 263 變 262 行，唯一差異是上述一度消失的未追蹤檔 `00CombatEnterFail.png`（其後復現）（非本任務，`O4_post_ankulua_checks.txt`）；Ankulua／Bahamut 路徑限定 status 為空；`GF2.py` 仍 ` M`、12 hunk。兩個 game repo commit 皆**未 push**（reflog 無 push，branch 仍領先 origin）。commit 訊息皆以 `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>` 結尾。
- **workflow-backup 文件**：`aec930ee3d325eec4bff252e3ebf03015c2827a9`（4 files、23 insertions、1 deletion；`O4_docs_commit.txt`），路徑限定、未 push；commit 前 `git diff --cached --name-only` 恰為這 4 檔。
  - diff 全文：`O4_docs_diff.txt`。新增行禁用詞 grep：STATE 0、item 0、PROCESS_LOG 0、USER-PROMPT 0（`O4_docs_forbidden_and_eol.txt`）。
  - `STATE.md` 只動 1 列（錨點「派遣次數獎勵進頁重試＋里程碑領取（`GF2.py` 派遣區塊）」，:74），前後全文見 `O4_STATE_row_before_after.txt`。
  - `PROCESS_LOG.md` CR／LF：編輯前 802／802，編輯後 809／809（CRLF 保持）；其他三檔仍為 LF（CR 0）。
  - `USER-PROMPT.md` 新增 `2026-10-15 — 派遣點擊後多存一幀＋Bahamut 路徑修` 條目，原文三行引文 `> 3 點擊後多存可以`／`> Bahamas 路徑幫他修`／`> 用 /project-run 處理`，與使用者原始訊息（三行）逐字相同（含「Bahamas」，未校正；`O4_USERPROMPT_check.txt`）。QA 執行後審核 K1 指出第一版誤併成單行、已更正並以逐字稿比對重驗。
- Contract commit `fda9b44` 早於 Bahamut／Ankulua／文件 commit 與本 Evidence commit。

### 缺口與請 QA／使用者裁示
1. (a) 指令逐字實得 3 列、預期 5 列（原因與處理見 O1）。
2. (f2) 沒有 `ListAgents` 工具，改用替代證據。
3. `GF2.py` 是否 commit／push：待使用者決定。
4. `RebootV4.py:36`、`RebootGun.py:15`（F-1、F-2）與 `PROJECT.md` §5（F-5）：defer 給使用者。
5. 真實輪次驗證（`DispatchM*.png`、Bahamut 新 log）都還沒發生，`plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 維持 RED。
