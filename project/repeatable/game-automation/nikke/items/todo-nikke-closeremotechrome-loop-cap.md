# nikke-closeremotechrome-loop-cap（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-closeremotechrome-loop-cap`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-closeremotechrome-loop-cap/`（4 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 修正 `Nikke.py` `CloseRemoteChrome()` 的 `while not exists("1780493586634.png")` 迴圈沒有任何次數上限：10-22 `InfinitePass()` 內這個迴圈連續跑約 20 分鐘（約 13:53（首筆觀察 13:53:31）→14:13:00，Detail log 約 158 輪（另含 13:49 一次正常 1 輪，共 159 行），主 log 完全無行、無任何截圖），正常情況每次呼叫只跑 1 輪。做法＝沿用同檔既有的迴圈上限慣例（`FriendSendGift` :660-667 的 `tmp=0`／`tmp=tmp+1`／`if tmp>10: savelog WhileForceBreak＋common.CapturePic＋break`）。**這不是 STATE FLOW**：`plans/nikke-flow-state-candidate-audit` 已把 `CloseRemoteChrome` 判為「遠端連線層，非遊戲頁面流程」不做 state flow；本任務不改 click 流程、不新增樣板、不改 `common.py`。
inherits: project/repeatable/game-automation/nikke/（agent/AGENT.md 硬性規則、PROJECT.md）；commands/sikulix-maintain-method.md；commands/sikulix-maintain-checklist.md（11 組）；plans/nikke-backtitle-timeout-capturepic、plans/nikke-finishbattle-cap-capturepic、plans/nikke-interceptionboss-daily-lock（同型 Contract／Jython 編譯檢查先例）；既有紀錄 items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md（本任務的事實來源 item）。
選題依據（為什麼這項「有把握」）：(a) 事實直接：原始碼 `Nikke.py:216-223` 的 `while` 內沒有計數器也沒有 break；10-22 Detail log 該迴圈約 158 輪（加 13:49 正常 1 輪＝159 行）、10-21 Detail 4 次呼叫各 1 輪、10-22 13:49 那次呼叫 1 輪；(b) 同檔同型先例（`FriendSendGift`、`FinishBattle`、`PVProokie`、`BackTitle` 等皆有 `WhileForceBreak` 上限）；(c) 只新增 7 行、不碰既有行，可用 Jython 編譯＋diff 驗證；(d) 影響面僅限這個函式，且上限 10 輪遠高於觀察到的正常值 1 輪。**誠實界定**：(i) 只有 10-22 一次異常觀察；(ii) **迴圈為何跑了 20 分鐘、為何在 14:13:00 停止、為何主 log 沒有 `check sign`，皆未判定**（不是本修法要解的因果題）；(iii) 修法只是「超過上限就脫離＋留診斷截圖」，脫離後 `InfinitePass()` 後續步驟（`InfiniteEnter()` 等）是否能自行恢復未驗證；(iv) 上限 10 輪約 75 秒（以 10-22 觀察每輪約 7.5 秒估算）是依「正常值 1 輪」與同檔慣例 `tmp>10` 取的，不是由資料推導的最佳值。
使用者指示詮釋（如實記錄）：使用者說「找一個有把握的問題修正，如果是點擊流程最好是可以修改成 STATE FLOW」。**本任務未做 STATE FLOW 化**：理由是既有 audit（`plans/nikke-flow-state-candidate-audit`，`evidence/o1-a-function-table.md:32` 將 `CloseRemoteChrome` 標為 F／遠端層、N/A）已判定它不屬於 state flow 範圍；本任務不推翻該判定。這是縮小範圍，記入 item 的 `待裁示`。
不做（out-of-scope，記錄不處理）：迴圈 20 分鐘的成因調查；`1780493586634.png`／`1780491282640.png`／`1782040338310.png` 任何樣板變更；`InfinitePass()`／`InfiniteEnter()`／`BackTitle()` 任何變更；10-22 的 PVP_Rookie DEFEAT 結算頁 BackTitle timeout item、scheduler 缺跑 item；`libs/common.py`、`game-scheduler.ps1`；`Nikke.py` 工作區既有的所有未 commit 修改（必須原樣保留，含 InterceptionBOSS 當日標記 5 行）；任何 game 倉 commit 或 push（AGENT.md 規則 6）。
已知殘餘風險（accept，非 finding）：(R1) 上限觸發後 `break` 讓呼叫者繼續往下，若畫面仍卡住，後續步驟可能走到 `BackTitle()` 的 15 分鐘 timeout 或 `InfiniteEnter()` 的 Failed 路徑——與現況（卡在迴圈直到不明原因停止）相比是行為改變，未驗證何者較好；(R2) `common.CapturePic` 只保證攔住 Python 層 `Exception` 並寫 log，Java 層例外沒有證據；(R3) 本任務不做即時驗證（AGENT.md 規則 4），Contract 完成不等於「已驗證有效」，要等下一次真實 run 的主 log 出現 `CloseRemoteChrome_WhileForceBreak` 才有執行期證據（且不出現也不代表有效，因為異常可能不再發生）。
文件 commit 政策：`workflow-backup` 內只 commit `plans/nikke-closeremotechrome-loop-cap/**`（先 Contract commit、後 Evidence commit，兩次都用路徑限定、不 push、commit 前 `git diff --cached --stat` 確認只含本 plan）；nikke 專案文件只改工作區、不 commit（理由：工作區同時含其他 session 的未 commit 修改，路徑限定 commit 只含本 plan 以避免掃入他人進行中內容；這些文件的 commit 由使用者之後統一決定，Evidence 與最終回報明寫「文件未 commit」）；game 倉不 commit。
執行順序（凍結）：(0) Contract commit；(1) O1 盤點與基線（含 before 快照）；(2) O2 改碼與檢查；(3) O3 文件同步；(4) 寫 Evidence 並做 Evidence commit。
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py
  - project/repeatable/game-automation/nikke/items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md
  - project/repeatable/game-automation/nikke/agent/PROJECT.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/nikke/USER-PROMPT.md
  - plans/nikke-closeremotechrome-loop-cap/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點：(a) `CloseRemoteChrome` 在 `Nikke.py` 的全部出現處；(b) 10-22／10-21 log 與截圖證據；(c) 同檔既有 `WhileForceBreak` 上限慣例；(d) `sikulix-maintain-checklist.md` 11 組逐組適用性；(e) `Nikke.py` 改動前基線；(f) 跨 session／共用檔案前置檢查；(g) 既有 `CloseRemoteChrome` 相關紀錄
    scope: |
      (a) `grep -n 'CloseRemoteChrome' Nikke.py` 共 3 行：1 個 `def`（約 :216）＋2 個呼叫（約 :260、:269，皆在 `InfinitePass()`）；
      (b) 9 項：(b1) 主 log `0AutoLog\Nikke_2026-10-22_Log.txt` 的 `13:52:33_InfinitePass_enter check` 一行原文；(b2) 同檔 `14:14:23_ExitAPP_Start` 一行原文；(b3) 主 log 在 b1 與 b2 之間無任何其他行（逐行核對，特別是無 `InfinitePass_check sign`、無 `Infinite Enter`、無 `BackTitle_WhileForceBreak`）；(b4) `Detail\Nikke_2026-10-22_Log.txt` 中 `1780491282640` 行的實測總數，以及 `1780491282640`／`1782040338310` 的首筆與末筆時間戳（起草時觀察：約 159 行；13:49:08 為正常 1 輪、約 13:53 起（首筆 find_all 觀察 13:53:31，以實測為準）連續到 14:12:56／14:13:00），如實記錄實測值，與起草值不同不算 RED；(b5) `Detail\Nikke_2026-10-21_Log.txt` 中 `1780491282640` 行 4 行＝4 次呼叫各 1 輪（06:25、06:29、23:33、23:37）逐行核對；(b6) 10-22 13:49 那次呼叫確為 1 輪（13:49:08 find_all、13:49:11 `1782040338310` Not Found 後離開）；(b7) 截圖 `Detail\135110_1780481669791.p.png`（Read 開圖，記錄所見：遊戲停在大廳）；(b8) `Detail\` 內檔名時間 135200～141400 之間沒有任何 `.png`（`ls` 輸出，證明該 20 分鐘無畫面證據）；(b9) 正常輪數基線涵蓋範圍：除本機 10-21／10-22 外，另查 NAS 封存 `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\Nikke_*_Log.txt` 可取得各日，統計每次 `CloseRemoteChrome` 呼叫的輪數分佈（如實記錄實測日數、呼叫次數、最大輪數）；NAS 不可達或無封存日則寫明「基線僅 5 次呼叫（10-21×4、10-22×1）」並 accept，上限 10 的取值仍屬未由資料推導；
      (c) 12 行：`grep -n 'WhileForceBreak' Nikke.py` 起草時共 12 行（:105、:157、:464、:544、:580、:664、:665、:709、:756、:848、:1041、:1316），逐行分類為「有效上限／註解中／CapturePic 行／其他」並標註所在函式；
      (d) 11 個群組（`commands/sikulix-maintain-checklist.md` 全部），逐組「適用／不適用＋一句理由」；
      (e) 1 項：`Nikke.py` 的 sha256 與 `git diff -U0 -- Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`（game 倉相對路徑，工作目錄為 game 倉根 `<DROPBOX-ROOT>\Game`）的全部 hunk 清單；sha256 以 O1 時點實測為本任務基線（起草參考值 `abc058cf9958a4170453a72d78de385dc16576ac88d62d0a251951d539673864`，實測不同只如實記錄為新基線，不 RED）；O1 之後到 O2 before 快照之間基線若變動，由 O2 verification (1) 判 RED；
      (c2) 行號位移盤點（併入 (g) 之外的 finding，不增計數）：插入 7 行後 `CloseRemoteChrome` 之後所有行號 +7；列出 PROJECT.md §3 CODE INDEX（`CloseRemoteChrome` 列記 213、實際 216，起草前即已過期）與 §9 各列（如 `:1183`、`:947-950`、`:717-718`、`:377-384`）受影響者；
      (f) 3 項：(f1) `Skill("game-sikulix-index")` 已載入的證明；(f2) `ListAgents` 一次輸出（工具不可用時改用 `list_sessions` 並明寫）；(f3) Nikke 未在執行的檢查（`Get-CimInstance Win32_Process` 的 java／javaw 命令列，必須沒有帶 `-r ...Nikke.sikuli` 者；已知的空白 IDE `javaw.exe -jar ...SKL\sikulix.jar` 不阻擋，記為既有 F5 現象）；
      (g) 6 項既有紀錄，必須開檔讀並各寫一句與本次的關係：(g1) `items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md`；(g2) `agent/PROJECT.md` 第 63 行 `CloseRemoteChrome` 列；(g3) `plans/nikke-flow-state-candidate-audit/nikke-flow-state-candidate-audit.md` 第 24 行；(g4) 同 plan `evidence/o1-a-function-table.md` 第 32 行；(g5) `items/todo-nikke-flow-state-candidates.md` 第 49 行；(g6) `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` 內提到 `CloseRemoteChrome`／`1780493586634` 的那一行（grep 定位）。
    verification: evidence 的 `checked` 必須等於 (a)3＋(b)9＋(c)12＋(d)11＋(e)1＋(f)3＋(g)6＝45；總量與各項數量固定，不得事後重算：任一項計數與 scope 不符（(b4) 的實測值與 (e) 的 sha256 依上述規則不判 RED；(c) 若不是 12 行則該項 RED）須走 `contract-amend:` 修訂後再繼續；逐項列出枚舉（指令與輸出、log 原文行、截圖所見、11 組逐組判斷）；(a) 要確認 `CloseRemoteChrome` 函式體位置（`wait(14)` 一行、`while not exists("1780493586634.png"):` 一行）作為 O2 插入錨點；(b) 若任一行與起草時敘述不符，如實記錄且不得照抄 Contract 敘述；每個 finding 都有 disposition（fix／accept／defer）；F-類 fix finding 至少包含「`CloseRemoteChrome()` 迴圈無上限」一條，其餘 accept 或 defer
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `Nikke.py` 的 `CloseRemoteChrome()` 恰好新增 7 行、刪 0 行：(1) 在 `    wait(14)` 之後、`    while not exists("1780493586634.png"):` 之前新增 1 行 `    tmp=0`（4 空格）；(2) 在 `while` 行之後、`        matches = common.pic_click(...find_all)` 之前依序新增 6 行：`        # plans/nikke-closeremotechrome-loop-cap（2026-10-22）：迴圈上限`、`        tmp=tmp+1`、`        if tmp>10:`（皆 8 空格）、`            savelog(1,'CloseRemoteChrome','WhileForceBreak')`、`            common.CapturePic(str(time.strftime('%H%M%S'))+"_CloseRemoteChromeWhileForceBreak")`、`            break`（皆 12 空格）；除此之外該檔案內容與改動前逐字相同（含使用者／他人所有未 commit 修改）；`for match in matches`、`1782040338310.png` click、`InfinitePass()` 與兩處呼叫皆不變
    verification: (0) P1 前置（AGENT.md §2 P1／PROJECT.md §5）：編輯前一刻與編輯後一刻各跑一次 `Get-CimInstance Win32_Process`（java／javaw）命令列檢查，兩次輸出都必須沒有帶 `-r ...Nikke.sikuli` 者（空白 IDE `javaw -jar ...sikulix.jar` 不阻擋），任一次有即 RED 並停手（編輯後才發現則為熱編輯警示，不能撤銷編輯：須核對該 run 載入的是舊版或新版，再決定是否重跑 Jython 編譯與重新部署）；(1) 編輯前立即複製 `Nikke.py` 到 scratchpad 作 before 並記 sha256，與 O1(e) 基線 sha256 比對，不一致即 RED 並走 `contract-amend:`（查明他人改動後再繼續）；改動後 `diff before after` 輸出恰好 7 個 `>` 新增行、0 個 `<` 刪除行，新增行文字與縮排與上述 statement 逐字相同、位置在上述錨點；(2) Jython 語法檢查：沿用 `plans/nikke-backtitle-timeout-capturepic/evidence/jy_compile.py`（複製進本 plan `evidence/` 並記 sha256 與原檔一致），指令 `java -cp D:\Tools\sikulixide-2.0.5.jar org.python.util.jython <script> <file>`；before 與 after 各跑一次皆印 `COMPILE_OK`；另對一份刻意縮排弄錯的暫存檔（after 複本，把新增的 `break` 縮成 10 空格）跑同一指令作負向對照，必須沒有 `COMPILE_OK` 且輸出含 `Error`；(3) 位元組層：改動後 CR(0x0D) 數與改動前相同（以 before 實測為準）、LF 數恰比 before 多 7、新增行不含 tab、各新增行縮排以 `awk 'match($0,/^ */){print RLENGTH}'` 量得依序為 4、8、8、8、12、12、12（diff 順序：`tmp=0`、註解、`tmp=tmp+1`、`if`、`savelog`、`CapturePic`、`break`）；(4) 語意核對（開檔讀改動後函式全文）：`tmp=0` 在 `while` 之外、`tmp=tmp+1` 與 `if tmp>10` 在 `while` 之內且在 `find_all` 之前；`break` 只能脫離 `while`（不在 `for match in matches` 內）；`savelog` 為 `Nikke.py` 既有可用名稱（同檔 :664 以裸 `savelog` 呼叫）、`common.CapturePic`／`time` 同檔 :154、:665 已有同款用法；(5) 本任務不得宣稱「已修復」「已驗證」，evidence 只能寫「已部署於工作區、Jython 可編譯、尚未被真實排程執行、效果未驗證」，直到下一次真實 run 主 log 出現 `CloseRemoteChrome_WhileForceBreak` 才有執行期證據，列為後續觀察不阻擋本 Contract
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: nikke 專案文件同步（只改工作區、不 commit、不寫 MEMORY）：(a) 在既有 `items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md` 檔尾追加一節「2026-10-22 /project-run 追加」，含 `事實`／`不能說`／`待裁示` 三段（不改該檔既有段落）；(b) `agent/PROJECT.md` §9「程式碼修復索引」表格新增恰好 1 列同時指向該 item 與本 plan 與 `Nikke.py` `CloseRemoteChrome` 位置；(c) `runtime/PROCESS_LOG.md` append 本次 `/project-run` 一節；(d) `USER-PROMPT.md` 檔尾 append 1 段使用者本次指示原文，依 AGENT.md §4；引文來源＝使用者 `/project-run` 的原始引數，逐字為兩行「找一個有把握的問題修正」「如果是點擊流程最好是可以修改成 STATE FLOW」（非轉述）；格式比照該檔既有段落；(e) 不動其他 item、不動 `STATE.md`
    verification: 編輯前先記錄 item、PROJECT.md、PROCESS_LOG、USER-PROMPT、STATE.md 各自的 sha256 與複本（這些檔案可能含其他 session 的未 commit 修改）；編輯後 diff 若含本任務新增行以外的任何差異即 RED（停手查明，不得覆寫他人改動）；行號位移處置（accept／defer）：PROJECT.md §3 CODE INDEX 已於起草前過期（`CloseRemoteChrome` 記 213、實際 216），且本改動使其後所有行號再 +7——處置為 defer 至下一次整表 CODE INDEX 重生，並在 item 追加節與 PROCESS_LOG 明寫「改動後 `CloseRemoteChrome` 之後各行號 +7，CODE INDEX 與 §9 既有列之行號未更新」；PROJECT.md §9 本次新增列的行號以改動後實際為準；`USER-PROMPT.md` 檔尾已有同一兩句引文（第 1 次 /project-run，InterceptionBOSS），本次新段須標明「第 2 次 /project-run，同引數」，PROCESS_LOG 亦同，並以 diff 確認新增段與舊段可區分；item 追加節：`事實` 段含改動 7 行的位置與內容、O1(b) 關鍵事實（158 輪異常／1 輪正常對照）、`CapturePic` 實際檔名（`common.py:208` 截 22 字元，實際為 `HHMMSS_CloseRemoteChro.png`，須開 common.py 核對並寫入）；`不能說` 段含「14:13 之後是迴圈正常結束還是被中止，未判定」「未被真實排程驗證」「迴圈 20 分鐘成因未判定」「脫離後後續步驟能否恢復未驗證」，措辭一律用「未驗證」「未確認」；`待裁示` 段至少含：(i) 是否 STATE FLOW 化（對照既有 audit 判為遠端層 N/A，以及 checklist 群組 2、8）；(ii) 上限 10 的取值（約 75 秒）是否合適；(iii) 是否調查 20 分鐘成因；禁用詞檢查（另人工核對變體「修復完成」「已修好」「已生效」亦不出現於新增行）：item 檔「本次追加節」Grep「已修復」「已解決」「已驗證」計數 0（精確子字串；以追加前後 diff 的新增行為範圍）；對 PROJECT.md／PROCESS_LOG／USER-PROMPT 只檢查本任務新增的 diff 行不含這三詞；PROJECT.md §9 表格列數編輯前後差恰好 +1，該列程式碼位置行號與改動後 `Nikke.py` 實際行號一致（開檔核對），commit 欄填「未 commit（game 倉）」；`USER-PROMPT.md` 編輯前後 `diff` 只含檔尾 1 段新增，且段內兩句與 O3(d) 所載使用者原始引數兩行逐字相同（字串比對）；PROCESS_LOG 新增段落含日期 2026-10-22 與 `plans/nikke-closeremotechrome-loop-cap` 路徑；item、PROJECT.md、PROCESS_LOG、USER-PROMPT 編輯前複本 vs 編輯後 `diff` 只含本任務新增行（逐檔列出全文 diff）；`STATE.md` 編輯前後 sha256 相同；Evidence 內載明「文件已改工作區、未 commit；game 倉 `Nikke.py` 未 commit，待使用者決定」（可 grep）
completion: all outcomes GREEN

## Evidence        <- 執行中／後才填
- outcome: O1
  checked: 45  # (a)3 + (b)9 + (c)12 + (d)11 + (e)1 + (f)3 + (g)6
  enumeration: evidence/O1-enumeration.md（逐項指令輸出／log 原文行／截圖所見／11 組判斷）；evidence/O1-baseline-gitdiff-U0.txt（18 hunk）
  findings:
    - id: F1
      location: Nikke.py:218（改動前）`CloseRemoteChrome()` while 無上限；10-22 約 158 輪
      issue: 迴圈沒有計數與脫離
      disposition: fix（O2）
    - id: F2
      location: PROJECT.md §3 CODE INDEX／§9 既有列行號
      issue: 起草前已過期（CloseRemoteChrome 記 213、實際 216），改動後再 +7
      disposition: defer（下次整表 CODE INDEX 重生）
    - id: F3
      location: 10-22 13:53～14:13
      issue: 迴圈 20 分鐘成因、14:13 後停止原因、主 log 無 check sign 皆未判定
      disposition: accept
    - id: F4
      location: libs/common.py:208 `item[0:22]`
      issue: 診斷截圖實際檔名為 HHMMSS_CloseRemoteChro.png
      disposition: accept（已寫入 item 事實段）
    - id: F5
      location: CloseRemoteChrome 整體
      issue: STATE FLOW 化（既有 audit 判遠端層 N/A）
      disposition: accept（item 待裁示）
  deviations: (b4) 實測 159 行與起草值相同；(e) game 倉 diff 為 18 hunk／77 insertions，baseline 以此為準；(f1) game-sikulix-index 為本 session 先前載入、未重載。
- outcome: O2
  evidence: |
    (0) P1：編輯前、後各一次 Win32_Process java 檢查，皆只有 PID 4336 空白 IDE（編輯前另有 PID 12408 BridJ 暫存清理，非 -r Nikke.sikuli），無 -r ...Nikke.sikuli。
    (1) before sha256 abc058cf…3864 與 O1(e) 基線相同；after sha256 2546ce91…628b；evidence/O2-diff.txt：7 個 `>`、0 個 `<`，位置在 217a218 與 218a220-225，文字與 statement 逐字相同。
    (2) Jython（D:\Tools\sikulixide-2.0.5.jar，jy_compile.py sha256 f3b543c7…8eb2 與原檔一致）：before COMPILE_OK、after COMPILE_OK；負向對照（break 縮 10 空格）輸出 IndentationError，無 COMPILE_OK。
    (3) 位元組：CR 0→0、LF 1378→1385（+7）、tab 0、新增行縮排依序 4 8 8 8 12 12 12。
    (4) 語意：開檔讀 :216-232，`tmp=0` 在 while 外；`tmp=tmp+1`／`if tmp>10` 在 while 內且在 find_all 之前；`break` 在 for 之外；savelog 同檔 :664 已有裸呼叫；`common.CapturePic`／`time` 同檔 :154、:665 已有同款用法。
    (5) 狀態：已部署於工作區、Jython 可編譯、尚未被真實排程執行、效果未驗證；game 倉 `Nikke.py` 未 commit，待使用者決定。
- outcome: O3
  evidence: |
    編輯前 sha256（scratchpad pre-sha.txt）：item afe7f0a8…、PROJECT.md 000e762f…、PROCESS_LOG 036d431e…、USER-PROMPT fc6b37f5…、STATE.md de12fbc9…。編輯後逐檔 diff：item +20/-0、PROJECT.md +1/-0（§9 表 +1 列，行號 :218／:220-225 與 Nikke.py 實際一致，commit 欄「未 commit（game 倉）」）、PROCESS_LOG +7/-0、USER-PROMPT +9/-0（標明「第 2 次 /project-run，同引數」，兩句引文與使用者原始引數逐字相同）；STATE.md sha256 前後同為 de12fbc9…。禁用詞（已修復／已解決／已驗證／修復完成／已修好／已生效）於四檔新增行計數 0。item 追加節含 事實／不能說（含「14:13 之後是正常結束還是被中止，未判定」「未被真實排程驗證」「成因未判定」「後續步驟未驗證」）／待裁示（STATE FLOW 化、上限取值、是否調查成因）。行號位移 +7 與 CODE INDEX defer 已寫入 item 與 PROCESS_LOG。
    文件已改工作區、未 commit；game 倉 `Nikke.py` 未 commit，待使用者決定。
