# nikke-sikulix-index-skill-stale-f7（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-sikulix-index-skill-stale-f7`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-sikulix-index-skill-stale-f7/`（11 個文字檔）。
- 個資已換成佔位符。

---

# nikke-sikulix-index-skill-stale-f7

## Contract        <- 執行前寫定，之後不得修改
objective: 使用者下的是 `/project-run 再選一個有把握的項目處理`。我選 Nikke 專案的 F7（`items/todo-game-sikulix-index-skill-stale-f7.md`）：`skills/game-sikulix-index/SKILL.md`（與 `~/.claude/skills/game-sikulix-index/SKILL.md` 是同一份檔）內「系統架構」類主張與 live 不符（排程 tick 間隔、log 鏡像頻率與目的地、「排程器遇 semaphore 忙碌就跳過 tick」、RebootV4 是否為 24/7 常駐）。選它的理由（可自行核對、不需使用者操作）：(1) 只改一份 SKILL 文字，不碰 `Nikke.py`／`libs/common.py`／`game-scheduler.ps1`／game repo（不觸發 AGENT.md P1 與規則 6）；(2) 真相來源是 live 的 `game-scheduler.ps1`、`push-log.ps1`、工作排程器與程序清單，可逐條判定；(3) 它是剛完成的 F8 的姊妹項，F8 item 已把它列為「待使用者決定」，使用者於 2026-08-29 裁示 F7 disposition＝fix（「以 wiki 為準」）。
  **基準衝突的處理（先講清楚）**：該裁示的「以 wiki 為準」早於 `game-scheduler` v1.4.0（2026-08-30，CHANGELOG 記載移除排程器端的等待／排隊層）。wiki 的「排隊／PendingGame」敘述因此自己也過期。依「活的狀態勝過文件」，**本 Contract 的基準是 live，不是 wiki**；SKILL 的修正方向（改成與實際運作一致）與裁示 fix 同向，只換了依據。wiki 的過期敘述屬範圍外，只記為 finding（defer），不在本 Contract 修。
  **與裁示字面不同之處（逐項，不悄悄推翻）**：`agent/PROJECT.md` §7 的 D-1…D-5 是「SKILL v1.3.4 vs wiki」對照。D-3（semaphore 忙碌時跳過／排隊）：wiki 依據已被 v1.4.0 移除，**與裁示字面不同**，改依 live。D-1（RebootV4 是否退役）：wiki 與 PROJECT.md 寫「已完全退役」，本 Contract 的 J3 **刻意不寫「退役」**（live 只證明未見程序／啟動項，不證明已退役），也與裁示字面不同，改為只寫 live 事實。D-2（tick 5 分鐘）與 D-4（push-log 每 10 分鐘、`R:\CloudData`）：wiki 與 live 一致，無衝突。差異須在 F7 item 追加段與最終回報各明寫一句，請使用者確認。常設規則出處（QA 實測）：`nikke/README.md` 第 23 行、`PROJECT.md` §7、`INDEX.md`；本次偏離僅限工作區、不 commit，可逆。

inherits: root `CONTRACT.md`；memory 規則「活的狀態勝過文件」「最小幅度、尊重明確裁示」；`commands/game-shared-change-guard.md`（本次不動 common.py／game-scheduler.ps1，僅核對其內容）。

判準（凍結）：
  J1 分類：每一個命中行拆成它含的各個「主張」，各主張分類為 (i) 現況式（以現在式描述目前系統）、(ii) 歷史／舊架構（所在欄位或標籤明示 legacy／Old architecture／Previously）、(iii) 規則／指引（告訴 agent 該怎麼做）、(iv) 路徑或識別字常數。**混合行**（同一行既有 legacy 標籤又有現在式主張，例如行 39）：只對現在式主張做 fix，legacy 敘述原樣保留。每列在 evidence 寫出所在段落標題與判斷依據。
  J1' 分類＋判定 → disposition 決定規則（凍結，機械套用）：(i) 現況式且判「過期」→ fix；(i) 判「正確」→ accept；(ii) 歷史（含 legacy／Old architecture 欄的敘述）→ accept；(iii) 規則／指引，其前提被 live 推翻 → fix，前提「無法判定」→ defer；(iv) 常數，`Test-Path` 失敗或與 live 來源不同 → fix（新值必須來自 live 來源，例如 `push-log.ps1` 的 `$dst`），常數仍成立 → accept；任何主張判「無法判定」→ defer。一行有多個主張時，該行 disposition 取最重者（fix ＞ defer ＞ accept），並在列內分別標各主張。舊／新架構對照表（行 85–92）逐格判定，不整表一判。
  J2a live 來源絕對路徑（凍結，簡稱 `<GS>`、`<SK>`）：`<GS>`＝`<DROPBOX-ROOT>\Game\game-scheduler\`，內含 `game-scheduler.ps1`、`CHANGELOG.md`；`<SK>`＝`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\`，內含 `RebootV4.sikuli\RebootV4.py`（**不是** `Sikulix-new\RebootV4.py`，該路徑不存在）、`Nikke.sikuli\Nikke.py`、`libs\common.py`、`Ankulua.sikuli\Ankulua.py`；`push-log.ps1`＝`<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1`（`<WORK-SCRIPT>` 是 junction，指向 workflow-backup\work-script）；啟動腳本 `<SK>SKL\RebootV4.bat`（即 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\RebootV4.bat`；`Game\SKL\` 不存在）。
  J2 只用 live 證據：改寫後的數值／名稱必須等於「寫入前一刻」從 live 來源讀到的值，來源限定（路徑見 J2a）：`game-scheduler.ps1`（`$IntervalMin`、`Invoke-Tick`、`Invoke-Bat`、`Test-GameRunning`、Semaphore 相關註解）、`push-log.ps1` 的 `$dst`／註解、`Get-ScheduledTask GameLogBridge_Push` 的 `Repetition.Interval`、`Get-CimInstance Win32_Process` 與 `Get-ScheduledTask` 的 RebootV4 搜尋結果、`RebootV4.py` 的 `stat` 與 `grep`。不得引用 wiki 或其他文件當證據。**不得依賴行號指標**（`game-scheduler.ps1` 在 game repo 為未 commit，無 git 基準，行號可能隨編輯漂移）：一律用函式名／變數名。
  J3 RebootV4 的文字邊界：只可寫入 live 能支持的事實，句型為「<D> 實測：在 (a) 執行中程序的 CommandLine、(b) 工作排程器 Actions、(c) 開機啟動資料夾（使用者與全使用者）、(d) Run 機碼（HKCU／HKLM）四個面向未發現 RebootV4；`SKL\RebootV4.bat` 與 `RebootV4.sikuli\RebootV4.py` 仍在（mtime <其值>），`restartNox` 定義仍在其中」。四個面向缺一不得省略，也不得簡寫成泛稱的「排程」。**不得寫入「已退役／已棄用／不再使用／restartNox 已無人呼叫」**，除非 evidence 內有對應的 live 證據（呼叫者搜尋輸出）；目前無，預設不寫。
  J4 semaphore 主張的改寫邊界：只可描述 `game-scheduler.ps1` 實際行為——`Invoke-Bat` 以 `Test-GameRunning` 擋「同一專案重複啟動」（log 為 `skip: already running` 類）、排程器不介入 semaphore 等待、等待由各遊戲腳本的 `common.Semaphore(..., "wait")` 自己做且無 timeout、排程器有 stale-lock 清理。措辭須以 evidence 內的原始碼摘錄為準，不得加入摘錄沒有的行為。
  J4b 同步／log 鏡像主張的改寫邊界：live 有**兩條**同步通道，只可各自描述其實際行為，且新文字不得讓讀者以為只有其中一條。(1) `push-log.ps1`：頻率由工作排程器 `GameLogBridge_Push` 的 `Repetition.Interval` 決定（起草時 PT10M；`GameLogBridge_Pull` 另是 `pull-scripts.ps1` 的排程，不併入 push-log 的描述），目的地為 `$dst`（起草時 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`），NAS 封存為 `/MOV /MINAGE:1`。(2) `game-scheduler.ps1` 的 `Invoke-SyncAndArchive`（自行做 NAS Pull／Archive／Push，於 `Invoke-Tick` 內呼叫，亦掛於 tray 選單）。數值與路徑一律取寫入前一刻的 live 輸出，不得沿用起草時的值。
  J5 不改：`agent/PROJECT.md`（§7 D-1…D-5 表是其他 session 的 ` M`，且 D-3 同樣依 wiki）、`llm-wiki/wiki/**`、`skills/_inbox/**`、`Nikke.py`、`libs/common.py`、`game-scheduler.ps1`、`CHANGELOG.md`、`push-log.ps1`、SKILL 目錄內的 `KNOWLEDGE.md`／`USER-PROMPT.md`／`README.md`／`archive/**`。
  J6 編輯方式：只用單行精準 Edit，保留 CRLF（SKILL.md 是 CRLF）；不得整檔改寫；不得新增章節。每處被更動的主張附「（<D> 實測）」類註記，不得只換數字。<D>＝執行當日 `date +%F` 的輸出（記入 evidence；起草日為 2026-10-14）。
  J7 範圍邊界（誠實界定，非縮小）：本 Contract 審的是「由凍結 regex R 命中的行」，不主張 SKILL 其他行正確。**明列本次未稽核**：行 103–105（Semaphore role 段，R 未命中）、行 126、129（路徑列）、行 162（Semaphore Lock Mechanism 段）、Key Paths 表其餘路徑、腳本清單與 Available Tools 表。這些行 QA 起草時未見明顯架構過期主張（僅為抽查，非稽核結論）。evidence 須明寫這點，不得在結論中說成「SKILL 整份已核對」。
  R（凍結）＝ `RebootV4|15 min|[Ee]very 15|2 min|DropboxRealSync|resident|24/7|skips the current tick|retries next tick|5-min|Task Scheduler`（`grep -nE`，作用於 `skills/game-sikulix-index/SKILL.md`）。

targets:
  - skills/game-sikulix-index/SKILL.md
  - project/repeatable/game-automation/nikke/items/todo-game-sikulix-index-skill-stale-f7.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - plans/nikke-sikulix-index-skill-stale-f7/**

文件 commit 政策：只有 `plans/nikke-sikulix-index-skill-stale-f7/` 路徑限定地 commit（Contract 一次、Evidence 一次）；SKILL、F7 item、PROCESS_LOG 只改工作區、**不 commit**（SKILL 為使用者全域 skill，PROCESS_LOG 與其他 session 的未 commit 修改混在同檔；item 與 SKILL 亦不 commit，commit 與 push 一律等使用者）。因 SKILL 不進本次 commit，Evidence 附 `evidence/SKILL_before.md`（修改前全檔副本）與 `evidence/SKILL.diff`。commit 訊息尾端附 Co-Authored-By 行。
commit 順序（凍結）：(0) Contract 一寫定且 QA 核准，**先**執行 `git add plans/nikke-sikulix-index-skill-stale-f7/`＋`git commit -- plans/nikke-sikulix-index-skill-stale-f7/`（目錄目前 untracked）；之後 `git show --stat HEAD` 須只含 `plans/nikke-sikulix-index-skill-stale-f7/nikke-sikulix-index-skill-stale-f7.md`、不含 `evidence/*`；且 `git show HEAD:<該檔> | grep -c "^#\{2\} Evidence"` 輸出 0、`grep -c "^#\{2\} Contract"` 輸出 1；(1) 才開始任何 target 寫入；(2) 全部執行與 QA 後，再一次路徑限定的 Evidence commit。

執行前閘門（凍結，全部通過才可寫入任何 target；任何一項不過→停下，只做 O1、O2 標 RED 並回報）：
  P1 `git status --porcelain -- skills/game-sikulix-index/SKILL.md` 為空；記錄 `sha256sum` 為 H0；`~/.claude/skills/game-sikulix-index/SKILL.md` 的 sha256 必須＝H0（確認兩路徑是同一份內容）。
  P2 `grep -cE "<R>" SKILL.md` ＝ N_R（起草時實測 24 行）。＝24 → 繼續；>24 → 多出的併入 scope 並說明；<24 → 先走 `contract-amend:` commit 說明原因再繼續（scope 不得悄悄縮小）。
  P3 以 J2a 的絕對路徑記錄 live 來源檔的 `sha256sum`＋`stat` mtime：`game-scheduler.ps1`、`CHANGELOG.md`、`push-log.ps1`、`RebootV4.sikuli\RebootV4.py`、`SKL\RebootV4.bat`、`Nikke.sikuli\Nikke.py`、`libs\common.py`（S0）。S0 必須在 O1 結束、O2 第一筆寫入前、全部寫入後各再量一次（S1、S2），**sha256 與 mtime** 全相同；任一不同→視為基準變動，重做受影響主張的 O1 判定。注意：`game-scheduler.ps1` 在 game repo 為未 commit（` M`），無 git 基準可對照，只能以 sha256／mtime 釘住（起草時 mtime 2026-10-01 20:20，之後未變）。
  P4 修改前把 SKILL 全檔複製到 `plans/nikke-sikulix-index-skill-stale-f7/evidence/SKILL_before.md`（`cp`，不經轉碼），其 sha256 必須＝H0。
  P5 記錄執行前 game repo `git --git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game status -s` 全文（G0）及 workflow-backup 上 J5 路徑的 `git status --porcelain`（W0）。

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡稽核 SKILL.md 中由 R 命中的每一行所含的架構主張，逐條對 live 來源判定正確／過期／歷史／無法判定，並蒐集 RebootV4 的 live 狀態證據。
    scope: |
      總量 ＝ N_R（P2 實測，起草時 24）個命中行。每行拆主張，但**計數單位是「行」**；一行含多個主張時在該列內逐一列出各主張的判定。
      同時必須另附下列 live 證據原文（`evidence/live_checks.txt`）：
      (L1) `game-scheduler.ps1` 的 `$IntervalMin`；`Invoke-SyncAndArchive` 的原始碼摘錄與其呼叫點；`Invoke-Tick`／`Invoke-Bat`／`Test-GameRunning` 與 Semaphore 相關註解之原始碼摘錄（J4 的依據）；`grep -n "PendingGame\|Test-SemFree" game-scheduler.ps1` 輸出（判定是否已無排隊層）；`CHANGELOG.md` 中 v1.4.0 條目摘錄。
      (L2) `Get-ScheduledTask -TaskName GameLogBridge_Push` 的 `State` 與 `Triggers.Repetition.Interval`；`push-log.ps1` 的 `$src`／`$dst`／robocopy 行與頻率註解；`Test-Path` 對 `$dst` 與對 SKILL 行 122 所寫 `<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog\` 的結果。
      (L3) RebootV4（四個面向缺一不可，對應 J3）：(a) `Get-CimInstance Win32_Process` 以 CommandLine 搜尋 `RebootV4`（須排除執行搜尋指令本身的程序，並在 evidence 說明如何排除）；(b) `Get-ScheduledTask` 以 Actions 搜尋 `RebootV4`；(c) 列出使用者與全使用者開機啟動資料夾內容並搜尋 `RebootV4`；(d) `HKCU`／`HKLM` 的 `...\CurrentVersion\Run` 搜尋 `RebootV4`。另附：`SKL\RebootV4.bat` 的存在、mtime 與內容；`RebootV4.sikuli\RebootV4.py` 的 `stat` mtime 與 `grep -n "^def restartNox"`；呼叫者搜尋用 `grep -rnE "\brestartNox\(" <Sikulix-new 下排除 _archived 的 .py>`，輸出須區分 `restartNox(` 與 `Ankulua.py` 自有的 `restartNox_inner`（不是 RebootV4 的函式）；`grep -n "RebootV4" game-scheduler.ps1`。SKILL 行 79、95 對「Nox restart 仍依賴 RebootV4」的判定規則：除非上列證據能直接支持，一律判「無法判定」→ defer，不改。
      checked 必須回報**單一數字**＝ N_R，且 enumeration 表列數與該數字一致。
    verification: |
      evidence 內一張表，每列＝SKILL 行號／原文片段／各主張的 J1 分類（現況式｜歷史｜規則｜常數）＋段落標題與依據／live 核對指令與當輪實際輸出的出處（指向 `live_checks.txt` 的段落，原文不得自述）／判定（正確｜過期｜歷史｜無法判定）／disposition（fix｜accept｜defer）。列數＝N_R。「RebootV4 是否 24/7 常駐」須依 L3 輸出判定；若 L3 輸出自相矛盾（例如有程序又無排程），判「無法判定」並 disposition=defer，該行不得改成肯定句。另須有一條範圍外 finding：wiki 的「排隊／PendingGame」敘述與 live 不符（附 `grep` 證據），disposition=defer，不在本次修。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的每一條在 SKILL.md 內被更正；accept／defer 的行未被改動；專案記錄（F7 item、PROCESS_LOG）同步，且不宣稱超出證據的結論。
    verification: |
      (V1) 對每個 fix finding：該行修改後全文貼入 evidence；數值等於寫入前一刻 live 輸出（J2）；附 J6 註記；RebootV4 相關新文字符合 J3、semaphore 相關新文字符合 J4（逐句對照 `live_checks.txt` 的摘錄）。
      (V2) 殘留檢查：修改後對整檔重跑 R，命中的每一行必須在 O1 表中是 accept 或 defer（歷史／無法判定），或是已改寫且符合 J2–J4b；evidence 逐行對照：修改後命中集合 ⊆（O1 非 fix 行 ∪ 已改寫行）；該聯集中修改後不再命中 R 的行（已改寫而不再含關鍵字者）在 evidence 逐行說明。另跑 `grep -nE "every 15 min|auto-ticks every 15|every 2 min|skips the current tick|retries next tick|24/7"`，輸出為空或每一命中被 O1 表判為歷史／accept／defer 並逐筆說明。
      (V3) 以 P4 的 `SKILL_before.md` 與修改後全檔做 `diff`：除了 O1 判為 fix 的行外，其餘每一行完全相同（輸出貼入 `evidence/SKILL.diff`，逐 hunk 對照 fix 清單）。寫入前再量 SKILL `sha256sum` 必須＝H0（否則停下重做）。
      (V4) `git diff --numstat -- skills/game-sikulix-index/SKILL.md` 的新增／刪除行數＝fix 行數（各 1 增 1 刪）；`file` 輸出仍含 `CRLF`，修改前後兩次輸出貼入 evidence；`~/.claude/skills/game-sikulix-index/SKILL.md` sha256 ＝ repo 內 SKILL 修改後 sha256。
      (V5) `items/todo-game-sikulix-index-skill-stale-f7.md` 追加 <D> 記錄：列出已更正的行與改法、accept／defer 的行（含 wiki 過期敘述 finding 與「裁示依據 wiki 但 wiki 自己也過期」的說明）、逐項寫出與 2026-08-29 裁示字面不同之處（D-1、D-3）與一致之處（D-2、D-4），並明寫「請使用者確認」；明寫「SKILL 更正僅在工作區、未 commit」「`agent/PROJECT.md` §7 D-1…D-5 與 wiki 未更正（他人修改中／範圍外）」；狀態行同步。追加段落與狀態行不得含「已修復／已解決／完成／修好」（引號內引用舊文不算，evidence 逐筆說明）。
      (V6) `runtime/PROCESS_LOG.md` 追加 `## <D> F7 SKILL 架構數字更正（/project-run）` 一節，含目標／做了什麼／產出／未完成。
      (V7) 未 commit 與 J5 邊界：貼 `git status --porcelain` 於三個 target（SKILL 與 item 為 ` M`、PROCESS_LOG 本就是 ` M`）及 `git log -1 --format=%h -- <各路徑>` 與執行前相同；J5 路徑的 `git status --porcelain` 與 W0 相同；P3 列出的七個 live 來源檔（J2a 絕對路徑）的 sha256 與 mtime 在 S0＝S1＝S2；G0／結束時 game repo `git status -s` 全文各貼入 evidence 作附件（其他 session 可能同時編輯，不以全文 diff 為判定準則）。
completion: all outcomes GREEN

## Evidence        <- 執行後填寫（Contract 段不得改）

<D>＝2026-10-14（`evidence/D.txt`）。所有原文輸出檔在 `plans/nikke-sikulix-index-skill-stale-f7/evidence/`。

### 執行前閘門（`evidence/gates.txt`）
- P1：SKILL 在 repo 為 git-clean；sha256 H0 ＝ `72a098664d839e3cbd960979c6af3434991ea18a31a94e8b359bc87c21feb16b`；`~/.claude/skills/game-sikulix-index/SKILL.md` 的 sha256 相同。
- P2：`grep -cE R` ＝ 24 ＝ N_R。
- P3：七個 live 來源檔 S0（起草後量）、S1（第一筆寫入前 10:57:50）、S2（全部寫入後 11:01:18）的 sha256 與 mtime **全相同**（`gates.txt`、`V7_S2_G1.txt`）。
- P4：`SKILL_before.md` sha256 ＝ H0。
- P5：G0（game repo `status -s`，260 行）、W0（J5 路徑 status，4 行）已存檔。

### O1（audit）
- live 證據原文：`evidence/live_checks.txt`（L1 排程器程式／CHANGELOG v1.4.0；L2 push-log／工作排程器／Test-Path；L3 RebootV4 四面向＋`.bat`＋`.py` mtime＋`restartNox` 呼叫者；L4 `Invoke-Tick`／`$Bats`／Semaphore 使用；L5 補充＋wiki 範圍外 finding；L6 排程器程序）。
- **checked: 24**（＝ N_R；表列數 24）。fix 15／accept 7／defer 2。
- 範圍外 finding（wiki「排隊／PendingGame」與 live 不符，附 grep）disposition＝defer，見下表 F-a。

### O1 列舉表（checked: 24 ＝ N_R；<D>＝2026-10-14）

來源簡稱：L1–L6 ＝ `evidence/live_checks.txt` 內對應段落（`##### L1 …`、`##### L2 …`、`##### L3 …`、`##### L4 supplementary`、`##### L5 supplementary`、`##### L6 …`）。分類＝J1（現況式｜歷史｜規則｜常數）。disposition 依 J1' 機械套用，多主張行取最重者（fix ＞ defer ＞ accept）。

| # | SKILL 行 | 段落 | 原文片段 | 各主張：分類／判定（live 依據） | disposition |
|---|---|---|---|---|---|
| 1 | 35 | System Architecture（表） | `SikuliX/Ankulua intersection is only via RebootV4` | (i) 現況式「唯一交集是 RebootV4」→ **過期**：L5 顯示獨立 SKL `Ankulua.py` 第 69、72、145、148 行也用同兩張圖點 Ankulua 圖示／啟動鈕，且 `Invoke-Tick` 會 `Invoke-Bat "Ankulua"`（L4） | fix |
| 2 | 36 | System Architecture（表） | `24/7 resident scheduler watchdog; NIKKE/GF2 triggers unchanged; Ankulua/Bahamut click responsibility moved to independent SKLs` | (i)「24/7 resident」→ **過期**（L3 四面向均 0 筆）；(i)「NIKKE/GF2 triggers unchanged」→ **過期**（L4：`Invoke-Tick` 以 `Invoke-Bat` 觸發 Nikke、GF2，各有 finish-semaphore 判斷）；(i)「Ankulua/Bahamut click 責任移到獨立 SKL」→ 正確（L4、L5） | fix |
| 3 | 37 | System Architecture（表） | `Replaces RebootV4's "when to trigger" logic; WinForms tray resident, auto-ticks every 15 minutes` | (i)「auto-ticks every 15 minutes」→ **過期**（L1：`$IntervalMin = 5`、`$timer.Interval = $IntervalMin * 60 * 1000`）；(i)「tray resident」→ 正確（L6：`game-scheduler.ps1` 程序存在）；(i)「Replaces … when to trigger」→ 正確（觸發邏輯在 `Invoke-Tick`，L4；L3 未見 RebootV4 執行） | fix |
| 4 | 39 | System Architecture（流程段，混合行） | `Current flow (legacy): RebootV4 5-min loop → … → push-log.ps1 mirrors to DropboxRealSync + archives to NAS every 2 min.` | 行首標籤 `(legacy)`：「RebootV4 5-min loop → 條件呼叫 → 腳本自行截圖點擊 → log 寫 Dropbox/0AutoLog」(ii) 歷史 → accept 並原樣保留；末句 `push-log.ps1 mirrors to DropboxRealSync + archives to NAS every 2 min` 是對仍存在之 live 腳本的現在式主張 (i) → **過期**：L2 目的地 `$dst = R:\CloudData\…\0AutoLog`、`D:\DropboxRealSync` Test-Path False、頻率由工作排程器 `GameLogBridge_Push` 決定為 PT10M；NAS 封存為 `/MOV /MINAGE:1` 正確 | fix（只改末句） |
| 5 | 41 | System Architecture（流程段） | `game-scheduler.ps1 tray resident → auto-tick every 15 min → … → SKLs coexist safely via semaphore.` | (i)「every 15 min」→ **過期**（L1 `$IntervalMin = 5`）；(i)「tray resident」「invoke .bat（non-blocking）」→ 正確（L6；`Invoke-Bat` 用 `Start-Process -PassThru`、無 `-Wait`，L1）；(i)「coexist via semaphore」→ 正確（L1 Semaphore 註解） | fix |
| 6 | 49 | Active Scripts（表） | `RebootV4.py | — | Active (resident) | Main control flow; periodically restarts Nox; triggers game scripts conditionally` | 狀態欄 (i)「Active (resident)」→ **過期**（L3）；備註欄 (i)「periodically restarts Nox／triggers game scripts conditionally」→ 程式碼層正確（L3 g：`restartNox(` 呼叫在 RebootV4.py 245/268/275/290；L5：293–296 行有 `check_project_need_start` 觸發）；(i)「Main control flow」→ 是否為主控流程取決於是否在跑，**無法判定**（備註欄這一項 defer，不改） | fix（只改狀態欄） |
| 7 | 69 | SikuliX / Ankulua Intersection | `The only intersection: RebootV4.py uses SikuliX to click the Ankulua app icon…` | (i)「唯一交集是 RebootV4.py」→ **過期**（同第 1 列，L5） | fix |
| 8 | 72 | 同上（程式碼區塊註解） | `# Key image matches in RebootV4.py to launch Ankulua` | (iv) 常數：兩張圖名在 `RebootV4.py` 第 81、84、276、279 行仍在（L4）→ 仍成立（L5 另顯示 `Ankulua.py` 也有，不使本列註解為假） | accept |
| 9 | 79 | 同上 | `restartNox() lives in RebootV4.py … Nox restart capability is provided by the outer layer (currently RebootV4)` | (iv)「定義在 RebootV4.py」→ 正確（L3 f：第 105 行 `def restartNox`）；(i)「GF 的 Lua 腳本不含 restartNox()」→ 正確（L5：搜尋輸出空）；(i)「目前由 RebootV4 提供 Nox 重啟能力」→ **無法判定**（L3 g：`restartNox(` 呼叫者僅在 RebootV4.py 自身；`Ankulua.py` 另有自己的 `restartNox_inner`；沒有證據能直接支持或推翻「現在是否由 RebootV4 提供」，依 O1 規則預設 defer） | defer |
| 10 | 85 | Schedule Responsibility Split | `Previously RebootV4 handled both…` | (ii) 歷史（`Previously`） | accept |
| 11 | 89 | 同上（表，逐格） | `When to trigger | RebootV4 5-min loop | game-scheduler.ps1 (tray resident, every 15 min)` | 舊架構格 (ii) 歷史 → accept；新架構格 (i)「every 15 min」→ **過期**（L1 `$IntervalMin = 5`）；「tray resident」正確（L6） | fix（只改新架構格） |
| 12 | 90 | 同上（表，逐格） | `Ankulua clicks | RebootV4 embedded SikuliX call | Ankulua.sikuli independent SKL (acquire semaphore → execute → release)` | 舊格 (ii) 歷史 accept；新格 (i) → 正確（L4：`Ankulua.py` 第 109 行 `Semaphore(…,"wait")`、111 行 `"lock"`、160 行 `"release"`） | accept |
| 13 | 91 | 同上（表，逐格） | `Bahamut clicks | RebootV4 embedded | Bahamut.sikuli independent SKL (writes finish semaphore on completion)` | 舊格 (ii) 歷史 accept；新格 (i) → 正確（L4：`Bahamut.py` 第 75–77 行 finish_path `"lock"`、`savelog "Finish semaphore written"`） | accept |
| 14 | 92 | 同上（表，逐格） | `NIKKE / GF2 scheduling | RebootV4 embedded | Short-term unchanged; maintained as-is` | 舊格 (ii) 歷史 accept；新格 (i)「Short-term unchanged; maintained as-is」→ **過期**（L4：NIKKE／GF2 現由 `game-scheduler.ps1` 的 `Invoke-Tick` → `Invoke-Bat` 觸發；`$Bats` 含 Nikke、GF2） | fix（只改新架構格） |
| 15 | 95 | Schedule Responsibility Split（Not yet migrated） | `restartNox() … currently defined in RebootV4.py, not yet moved to game-scheduler. Until migration, Nox restart still depends on RebootV4.` | (iv)「定義在 RebootV4.py」正確（L3 f）；(i)「尚未搬到 game-scheduler」→ 正確（L4：`grep -c restartNox game-scheduler.ps1` ＝ 0）；(i)「Nox restart still depends on RebootV4」→ **無法判定**（同第 9 列） | defer |
| 16 | 106 | Semaphore role in the new architecture | `game-scheduler skips the current tick if the semaphore is busy; retries next tick.` | (i) 現況式 → **過期**：L1 `Test-GameRunning` 註解「scheduler 的唯一守門職責：同一個專案不要被重複啟動。等鎖由各遊戲腳本自己的 common.Semaphore(..., "wait") 負責，scheduler 不介入」；`grep PendingGame|Test-SemFree` ＝ rc=1（空）；CHANGELOG v1.4.0 Removed 清單；`Invoke-Bat` 只有 `skip: already running` 分支 | fix |
| 17 | 122 | Key Paths（表） | `Log mirror (DropboxRealSync) | <DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog\` | (iv) 常數 → `Test-Path` False（L2）；live 來源 `push-log.ps1` `$dst = <NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，`Test-Path` True（L2）→ **與 live 不同** | fix |
| 18 | 164 | Critical Rules → Semaphore Lock Mechanism | `…coexist safely with the resident RebootV4 system.` | (iii) 規則；前提「RebootV4 常駐」被 L3 推翻（鎖的規則本身不變）→ **前提過期** | fix |
| 19 | 166 | RebootV4 Is Not an Obstacle（標題） | `### RebootV4 Is Not an Obstacle` | (iii) 規則標題：「不要把 RebootV4 當障礙」在 RebootV4 若被啟動時仍成立，前提未被推翻 | accept |
| 20 | 168 | 同上 | `RebootV4 running 24/7 is the **normal state** … Detecting RebootV4 during agent work is expected behavior.` | (i)「24/7 normal state」→ **過期**（L3）；(iii)「偵測到 RebootV4 是預期行為」前提被推翻（本日未偵測到） | fix |
| 21 | 169 | 同上 | `Scheduling tasks: wait for game-scheduler.ps1 poll window (every 15 min); do not try to stop RebootV4` | (i)「every 15 min」→ **過期**（L1 `$IntervalMin = 5`）；(iii)「do not try to stop RebootV4」→ 規則仍有效 | fix（只改間隔） |
| 22 | 171 | 同上 | `Any screen-requiring operation: use semaphore mechanism to coexist with RebootV4` | (iii) 規則；前提「螢幕可能被其他自動化佔用」仍成立（各遊戲腳本皆用 `common.Semaphore`，L4；RebootV4 若被手動啟動也會佔用） | accept |
| 23 | 185 | Must Confirm Before Terminating Process | `…even if it matches the known RebootV4 restart artifact — always confirm with the user…` | (ii)「known RebootV4 restart artifact」是歷史案例描述；(iii) 規則（終止前須確認）仍有效 | accept |
| 24 | 229 | Reference Resources（表） | `Schedule split main plan | ~/.claude/plans/glittery-hopping-forest.md | RebootV4 schedule responsibility split architecture, 5 sub-task status` | (iv) 常數 → 檔案不存在（L5：`find` 在 `~/.claude` 與 workflow-backup maxdepth 4 搜尋輸出空；起草時 `ls` 亦「No such file」）。**無 live 來源能給新路徑** → J1'(iv) 的「新值必須來自 live」無法滿足，故改法限為「加註『（2026-10-14 實測：檔案不存在）』」，不寫新路徑 | fix（僅加註） |

**統計**：fix 15 列（35、36、37、39、41、49、69、89、92、106、122、164、168、169、229）；accept 7 列（72、85、90、91、166、171、185）；defer 2 列（79、95）；合計 24 ＝ checked。

### 範圍外 findings

| # | finding | 證據 | disposition |
|---|---|---|---|
| F-a | `llm-wiki/wiki/game-automation-system.md` 仍寫「排隊等待 no timeout／PendingGame／Test-SemFree」（行 449、452–453、461–463、484、539），與 live 不符：`game-scheduler.ps1` 已無 `PendingGame`／`Test-SemFree`（L1 grep rc=1），CHANGELOG v1.4.0 已移除 | L5 wiki grep 輸出；L1 | defer（J5：不改 wiki） |
| F-b | wiki／`agent/PROJECT.md` 寫「RebootV4 完全退役」。L3 只證明四面向未見 RebootV4 執行，檔案與 `restartNox` 定義仍在，無「無人呼叫」證據，**不支持「退役」** | L3 | defer（J5：不改；SKILL 依 J3 不採用「退役」字樣） |
| F-c | SKILL 行 109（`Main plan: ~/.claude/plans/glittery-hopping-forest.md`）與行 229 是同一個不存在的路徑；行 109 不含 R 命中關鍵字，不在本次稽核範圍 | L5 | defer（J7：未稽核；僅記錄） |

### J7 範圍聲明（誠實界定，非縮小）

本次只稽核由 R 命中的 24 行。**未稽核**：行 103–105（Semaphore role 段，R 未命中）、行 109（見 F-c）、行 126、129（路徑列）、行 162（Semaphore Lock Mechanism 段）、Key Paths 表其餘路徑、腳本清單與 Available Tools 表。**不得**據此說「SKILL 整份已核對」。

### O2（fix）

**V1**：15 個 fix 行修改後全文在 `evidence/V1_post_edit_lines.txt`（逐行 `[行號] 全文`）。對照 live 與凍結判準：
- tick 間隔（行 37、41、89、169）＝5，來自 L1 `$IntervalMin = 5`（`$timer.Interval = $IntervalMin * 60 * 1000`）；每處附「2026-10-14 實測」。
- 行 39 末句：`GameLogBridge_Push` 每 10 分鐘＝L2 `Interval=PT10M`；目的地＝L2 `$dst = <NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`；`/MOV /MINAGE:1`＝L2 robocopy 行；另註明 `Invoke-SyncAndArchive`（L1 定義與 `Invoke-Tick` 呼叫點、僅描述摘錄可見的 Pull／Archive 步驟）→ 符合 J4b「兩條通道、不讓讀者以為只有一條」，且未把 `GameLogBridge_Pull` 併入。
- 行 122：`R:\CloudData\…` ＝ L2 `$dst`（`Test-Path` True）；舊路徑 `Test-Path` False 已在新文字註明。
- 行 106（J4）：「不等鎖也不排隊（v1.4.0 移除）」＝L1 `Test-GameRunning` 上方註解＋CHANGELOG v1.4.0 Removed 清單＋`grep PendingGame|Test-SemFree` rc=1；「`Invoke-Bat` 只擋同專案重複啟動、log `skip: already running`」＝L1 `Invoke-Bat` 摘錄；「各腳本自己的 `common.Semaphore(..., "wait")`、無 timeout」＝L1 註解「Semaphore("wait") 無 timeout」；「殘留鎖清理（無追蹤程序且鎖檔存在；無 `java.exe -r` 才清、否則 WARNING）」＝L1 stale-lock 摘錄。沒有加入摘錄以外的行為。
- RebootV4 文字（J3）：行 168 為完整四面向句型（(a) 程序 CommandLine、(b) 工作排程器 Actions、(c) 開機啟動資料夾含使用者與全使用者、(d) Run 機碼 HKCU／HKLM；`.bat` mtime 2026-08-04 04:32、`.py` mtime 2026-07-31 23:03、`restartNox` 定義仍在）＝L3 (a)–(f)；行 36、49、164 只放指向該段的指標，不另做執行狀態斷言；全檔未出現「已退役／已棄用／不再使用／restartNox 無人呼叫」。
- 行 35、69（交集不只 RebootV4）＝L5 `Ankulua.py` 第 69、72、145、148 行用同兩張圖；行 92（NIKKE／GF2 由 `Invoke-Tick` 觸發）＝L4 `Invoke-Tick` 與 `$Bats`；行 229 僅加註「file not found」＝L5 `find` 輸出空，未寫新路徑。

**V2**（殘留檢查）：修改後對整檔重跑 R，命中集合 ＝ {35, 36, 37, 39, 41, 49, 69, 72, 79, 85, 89, 90, 91, 92, 95, 122, 164, 166, 168, 169, 171, 185, 229}（23 行）。逐行對照 O1 表：accept 行（72、85、90、91、166、171、185）、defer 行（79、95）、已改寫行（35、36、37、39、41、49、69、89、92、122、164、168、169、229）→ 命中集合 ⊆ 非 fix 行 ∪ 已改寫行 ✓。聯集中修改後不再命中 R 的行：**行 106**（改寫後不含任何 R 關鍵字；實測 `sed -n 106p … | grep -cE R` 輸出 0）。殘留 grep `every 15 min|auto-ticks every 15|every 2 min|skips the current tick|retries next tick|24/7` 對整檔輸出為空 ✓。

**V3**：`evidence/SKILL.diff`（`diff SKILL_before.md SKILL.md`）。hunk：35,37c35,37 ／ 39c39 ／ 41c41 ／ 49c49 ／ 69c69 ／ 89c89 ／ 92c92 ／ 106c106 ／ 122c122 ／ 164c164 ／ 168,169c168,169 ／ 229c229 ＝ 恰為 fix 清單的 15 行（35、36、37、39、41、49、69、89、92、106、122、164、168、169、229），其餘行完全相同。寫入前 SKILL `sha256sum`＝H0（第一筆寫入前 10:57:50 量，見 `gates.txt` S1 段）。

**V4**：`git diff --numstat -- skills/game-sikulix-index/SKILL.md` ＝ `15	15`（15 行各 1 增 1 刪）。`file` 前後皆含 `with CRLF line terminators`（前 15912 bytes／CR＝LF＝261；後 17765 bytes／CR＝LF＝261）。修改後 sha256 ＝ `0f951a278d96973a9465f3c4affc5b5784c4616215ab94be29dde6c5ec63fefe`，`~/.claude/skills/game-sikulix-index/SKILL.md`（junction）sha256 相同。

**V5**：`items/todo-game-sikulix-index-skill-stale-f7.md` 已更新狀態行並追加「2026-10-14 更正記錄」：列出 15 個更正行與改法、accept 7 行、defer 2 行、wiki 過期敘述 finding 與「裁示依據 wiki 但 wiki 自己也過期」、D-1／D-3（與裁示字面不同）與 D-2／D-4（一致）、「請使用者確認」、「SKILL 更正僅在工作區、未 commit」、「`agent/PROJECT.md` §7 與 wiki 未更正」、未稽核範圍。`grep -nE '已修復|已解決|完成|修好'` 對整份 item 輸出為空。

**V6**：`runtime/PROCESS_LOG.md` 已追加 `## 2026-10-14 F7 SKILL 架構數字更正（/project-run）`，含目標／做了什麼／產出／與裁示不同／未完成。

**V7**：`git status --porcelain` 三個 target 皆 ` M`（SKILL、item、PROCESS_LOG）；`git log -1 --format=%h` 為 SKILL `2940597`、item／PROCESS_LOG `0a047c8`，均不是本次產生的 commit（本次對這三者沒有 commit）。J5 路徑 `git status --porcelain` 與 W0 逐行相同（wiki、`agent/PROJECT.md`、`skills/_inbox/game-scheduler/SKILL.md`、`skills/_inbox/game-scheduler/game-scheduler.ps1` 四筆 ` M`，皆為他人／前次修改；`KNOWLEDGE.md`／`USER-PROMPT.md`／`README.md`／`archive/` 無異動）。七個 live 來源檔 S0＝S1＝S2。G0 與 G1（game repo `status -s`）各 260 行且全文相同（`evidence/G0.txt`、`evidence/V7_S2_G1.txt`）。

### 未 commit 與邊界聲明
- SKILL、F7 item、PROCESS_LOG 只改工作區、**未 commit**；commit 與 push 等使用者。
- 與 2026-08-29 裁示字面不同之處（D-1、D-3）已寫入 F7 item，並須在最終回報向使用者明講、請使用者確認。
- 本次未稽核的行見 J7 聲明；不得說成「SKILL 整份已核對」。

### 執行後 QA 審核
同一 subagent（`a7a48dbe48f99bee5`，SendMessage resume）於 2026-10-14 審核，**核准**，不需重做。審核方式：重新開檔並重跑 live 指令，未採信自述。

- O1：24 列與 `SKILL_before.md` 的 `grep -nE R` 行號逐行相符；fix 15／accept 7／defer 2 符合 J1/J1' 機械規則；L1–L6 證據原文與其重跑結果一致（`$IntervalMin = 5`、`GameLogBridge_Push` PT10M、`R:\CloudData` Test-Path True、`D:\DropboxRealSync` False、RebootV4 四面向獨立重跑全為 0、`Ankulua.py` 第 69/72/145/148 行與 `RebootV4.py` 第 81/84/276/279 行同兩張圖、`Invoke-Tick` 經 `Invoke-Bat` 觸發 Nikke/GF2）。第 1/7、2、14、24 列判定無過度或不足，第 9/15 列 defer 成立。
- O2 V1–V7：numstat 15/15、hunk 行號與 fix 清單一致；CR＝LF＝261；repo 與 junction sha256 相同；V2 殘留 grep 為空；J3 禁用字整檔 0 筆、行 168 四面向句完整；item 無「已修復／已解決／完成／修好」；PROCESS_LOG 有 F7 段；J5 路徑 status ＝ W0；七個 live 來源 S0＝S2。
- 越界與 commit：Evidence commit `e46b7ce` 只含 plan 目錄；Contract 區塊與 `720056b` 逐字相同；SKILL／item／PROCESS_LOG 皆 ` M` 未 commit；game repo status ＝ G0／G1。
- D-1、D-3 與裁示字面不同處已誠實揭露並標「請使用者確認」；J7 未稽核範圍與 F-a／F-b／F-c 已記載。

QA 提出的非阻擋 nit（本次不改，留給後續）：
- N1：SKILL 行 39 描述 `Invoke-SyncAndArchive` 為「NAS pull/archive steps」，live 實為 Pull→Archive→Push 三段（Step 3 對 NAS Game 做 push 與 `/PURGE`）；句子不假，只是漏了 push。
- N2：行 171（accept）仍是無條件「coexist with RebootV4」，行 164 已改為「if it is started」；語意不衝突，後續可順手對齊。
- N3：行 79／95（defer）的「Nox restart 仍依賴 RebootV4」與其他行「未見 RebootV4 執行」並存，讀者會看到張力，待使用者裁定。
- 另：`runtime/PROCESS_LOG.md` 在 F7 之前就已被他人修改，F7 只佔第 1075 行起一段，commit 時須注意混有其他 session 的內容。
