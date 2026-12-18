# game-wiki-scheduler-queue-claims-stale（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-wiki-scheduler-queue-claims-stale`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/game-wiki-scheduler-queue-claims-stale/`（13 個文字檔）。
- 個資已換成佔位符。

---

# game-wiki-scheduler-queue-claims-stale

## Contract        <- 執行前寫定，之後不得修改
objective: 更正 `llm-wiki/wiki/game-automation-system.md` 中被 game-scheduler v1.4.0（2026-08-30）取代的「排隊／PendingGame／Test-SemFree」設計敘述（含要求讀者照舊設計表修改的指引句），並逐行記錄每個命中行的 disposition。
inherits: root `CONTRACT.md`；`llm-wiki/SCHEMA.md`（改頁面更新 frontmatter `updated`；`log.md` 只記 ingest／lint，編輯不記）；`commands/game-shared-change-guard.md`（本次只讀取 `game-scheduler.ps1`、不修改）。
targets:
  - llm-wiki/wiki/game-automation-system.md
  - project/repeatable/game-automation/nikke/items/todo-wiki-scheduler-queue-claims-stale.md
  - project/repeatable/game-automation/nikke/items/todo-game-sikulix-index-skill-stale-f7.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - plans/game-wiki-scheduler-queue-claims-stale/**

凍結基準（執行時任一項不符 → 停下，走 `contract-amend:` 後才可繼續；不得就地放寬或併入）：
  B-wiki：`llm-wiki/wiki/game-automation-system.md` 的 `sha256sum` ＝ `dcae6f357f7d956c73376ec1ffaa316091aa4edfd3b620cfbba6de300ba727e6`；`wc -l` ＝ 691；`tr -cd '\r' | wc -c` ＝ 691（CRLF，MSYS grep 會吃 `\r`，不可用 grep 數）；frontmatter `updated: 2026-10-14`；`git status --porcelain` 對該頁為空。
  B-live：`<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1` sha256 ＝ `cdfd74b1af847c0ffebbf24c3ccbf27a881e82e5fa9186a9f5ff573083014c49`；同目錄 `CHANGELOG.md` ＝ `8de7474ec2e5a56fde52c9a96fa01ec91fe887ace0cc9548a91999900629e296`；`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\RebootV4.sikuli\RebootV4.py` ＝ `cb880e6cb49e97b9690430da473281726f20fa93f521343ef4a429afb10860ca`（mtime 2026-07-31 23:03:17）；`...\Sikulix-new\SKL\RebootV4.bat` ＝ `3fccfc08babbec1c31d176497669795a7105914141d88840329706d5c1247baf`（mtime 2026-08-04 04:32:33）。這四個檔案在「第一筆寫入前」（S1）與「全部寫入後」（S2）必須仍等於上述值。
  R_W（凍結）＝ `RebootV4|PendingGame|PendingQueuedAt|Test-SemFree|pendingTimer|排隊|[Qq]ueue|deferred|退役|常駐|resident|24hr|DropboxRealSync|每 2 分|2 分鐘|skip|持有鎖`（`grep -nE`，作用於 B-wiki 的那一頁）。N_R ＝ 39。命中行號集合（凍結）：31 39 113 115 200 236 272 314 320 322 327 440 445 447 449 452 453 454 455 461 462 463 465 467 469 484 496 528 533 539 555 559 576 602 623 647 653 655 691。

判準（凍結）：
  J1 主張類型（每個命中行逐一標記；一行含多個主張時列內逐一列出）：(i) 現況式——以現在式描述目前系統的狀態或行為，且行內與所在小節標題皆無日期；(ii) 歷史——行內或所在小節標題帶日期，描述當時的事件、決策、修法、設計表；(iii) 指引式——要求讀者之後做什麼、對照什麼；(iv) 無關——命中字詞出現在別的脈絡（程式碼片段的 `skip`、RunCMD、Dropbox 路徑更正史、其他工具的常駐說明等）。
  J1' disposition 的固定判定順序（先成立者優先，機械套用）：
    (1) 該行是 RebootV4「退役」或「重啟機制成因」類敘述（含 RebootV4 已不運作／職責已移交的宣稱）→ **defer**，不改、不產生新文字。理由寫「依使用者 2026-08-29 裁示以 wiki 為準；2026-10-14 使用者只接受 SKILL 不寫退役（D-1），未授權改 wiki 的退役敘述」；L3 的 live 結果只寫進該列的 finding 文字，註明 live 與 wiki 一致或矛盾，**不改變 disposition**。
    (2) (iii) 指引式且對 live 判「過期」→ **fix**（改寫該句）。
    (3) 該命中行本身就是一個小節標題行，且該小節的設計主張已被 live 取代、標題未標示「已被取代」→ **fix**（行尾加註取代標記）。非命中行的標題一律不在本 Contract 範圍：其小節記為**獨立** finding（編號 F-OOS-1…，類別 out-of-scope，disposition defer，不改文字），**不影響任何命中行的行級 disposition，也不套用規則 7**。
    (4) (ii) 歷史 → **accept**（保留原文；決策表列、現在式口吻但位於帶日期小節內的列，一律歸 (ii)，**不得行尾加註**——markdown 表格列尾加字會破表）。
    (5) (i) 現況式：對 live 判過期 → **fix**；判正確 → **accept**。(iv) 無關 → **accept**。
    (6) live 證據不足以判定真偽、且不屬 (1) → **defer**。
    (7) 多主張行：行級 disposition 取最嚴格者（defer > fix > accept）。規則 7 僅彙整命中行內各主張的 disposition，不含 out-of-scope finding。
  J1'' 預先登記（凍結基準；稽核結果與此不符 → 規則或 Contract 有誤，停下走 `contract-amend:`，不得自行改判；**唯一例外**：下列「其餘 14 行」依該段自己的條款處理）：
    fix：445（命中的標題行，規則 3）、469（指引式，規則 2）。
    defer：39、236、559（規則 1，RebootV4 退役／成因敘述）；655（規則 1，「RebootV4 根本沒在跑」屬不運作宣稱）；31（規則 6，「24hr 常駐在家用機桌機上運作」無 live 證據，L1–L3 不蒐集）；272（規則 6，遠端機器 CMD 視窗狀態無法從本機驗證）。
    accept(ii)：447、449、452、453、454、455、461、462、463、465、467、484、496、528、533、539、555。
    其餘 14 行（113 115 200 314 320 322 327 440 576 602 623 647 653 691）依 J1' 規則判定，預期 accept(iv)；若規則推出 fix，該行加入 fix 清單並在列內寫推導，這是允許的（`covers: all-fix-disposition`）；推出 defer 亦須寫推導。這 14 行是 J1'' 的唯一例外，不需 `contract-amend:`。
    已知的 out-of-scope finding F-OOS-1（記錄、defer、不改）：小節「### 2026-08-08：Semaphore deadlock」（第 535 行，非命中行）的 Phase 1／`RunningProcess`／「scheduler 持有鎖直到 process exit」設計（539、555）已先後被 2026-08-25（腳本端補回 wait）與 v1.4.0 取代，但標題未標示。它只是獨立 finding，539、555 的行級 disposition 仍為 accept(ii)。
  J2 live 來源（絕對路徑）：`<GS>`＝`<DROPBOX-ROOT>\Game\game-scheduler\`（`game-scheduler.ps1`、`CHANGELOG.md`）；RebootV4 檔案路徑見 B-live。改寫後的任何識別字／行為描述必須等於「寫入前一刻」從 `<GS>` 讀到的內容：`grep -nE "PendingGame|PendingQueuedAt|Test-SemFree|pendingTimer|queued|deferred"` 對 `game-scheduler.ps1` 的輸出與退出碼；`CHANGELOG.md` v1.4.0 的 `### Removed`、`### Added` 原文；`Invoke-Bat`、`Test-GameRunning`、`Invoke-Tick` 的原始碼摘錄；`$menuPokeCard.add_Click` 行。
  J3 新增文字的邊界：只可寫 live 支持的事實——「2026-08-30 game-scheduler v1.4.0 已移除 `PendingGame`／`PendingQueuedAt`／`Test-SemFree`／`pendingTimer` 與 `Invoke-Bat` 的 queued／deferred 分支（`CHANGELOG.md` v1.4.0 Removed；`game-scheduler.ps1` 以這些識別字 grep 無輸出）；現行 `Invoke-Bat` 只擋同專案重複啟動（log `skip: already running`），等鎖由各遊戲腳本自己的 `Semaphore(..., "wait")` 負責」。不得新增「退役／棄用／不再使用」字樣；不得寫超出 `CHANGELOG.md`／原始碼摘錄的行為；`Invoke-Tick` 對 Nikke／GF2／Bahamut 仍有 `Test-Path (Get-FinishSemPath …)`（今日已完成旗標，不是鎖檔判斷），若文字涉及 `Test-Path` 必須區分，不得寫成「scheduler 完全沒有 Test-Path」。fix 行改寫或加註後，該行必須仍命中 R_W（命中行號集合不得改變）。
  J4 禁用字：新增或改寫的文字不得出現「已修復」「已解決」「修好」。grep 作用範圍：wiki 為 `wiki.diff` 的 `+` 行；item 與 PROCESS_LOG 為新增段全文。（「整頁已核對」不在此清單；它由 J6 以「不得宣稱」約束，邊界聲明本身可用否定句寫出「未稽核」。）
  J5 不改（對照 W0）：`llm-wiki/**` 除 targets 的那一頁、`skills/**`（含 `game-sikulix-index` 與 `_inbox/**`）、各專案 `agent/PROJECT.md`、各專案 `STATE.md`、`Nikke.py`、`libs/common.py`、`game-scheduler.ps1`、`CHANGELOG.md`、`push-log.ps1`、`CONTRACT.md`、`TAXONOMY.md`、game repo（`<GIT-DATA-ROOT>\game-automation.git`）。
  J6 範圍邊界（誠實界定，非縮小）：本 Contract 審的是「由 R_W 命中的 39 行」，不主張 wiki 頁其餘行正確。未稽核＝R_W 未命中的行（例如用字不同的 semaphore／鎖敘述）、`Nikke.py` 行號類主張（F8 已另案處理）。最終回報、item 與 PROCESS_LOG 不得宣稱 wiki 整頁已核對；邊界聲明一律寫成「本次僅審 R_W 命中的 39 行；其餘行未稽核」。

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡稽核 wiki 頁中由 R_W 命中的每一行所含的主張，依 J1／J1' 逐行判定 disposition，並蒐集 game-scheduler 排隊層與 RebootV4 的 live 證據。
    scope: |
      總量 ＝ 39 個命中行（B-wiki 基準下的 R_W 命中；計數單位是「行」）。範圍外聲明見 J6。
      同時必須另附下列 live 證據原文（`evidence/live_checks.txt`）：
      (L1) `grep -nE "PendingGame|PendingQueuedAt|Test-SemFree|pendingTimer|queued|deferred"` 對 `game-scheduler.ps1` 的輸出與退出碼；`CHANGELOG.md` v1.4.0 全文。
      (L2) `Invoke-Bat`、`Test-GameRunning`、`Invoke-Tick` 的原始碼摘錄（含 Nikke／GF2／Bahamut／Ankulua 四者是否皆直接 `Invoke-Bat`）；PokeCard 的 `$menuPokeCard.add_Click` 行。
      (L3) RebootV4 的 live 狀態（只用於 J1' 規則 1 的 finding 文字）：(a) 執行中程序 CommandLine 搜 `RebootV4`（須排除搜尋指令本身，並說明如何排除）；(b) `Get-ScheduledTask` 全部 Actions 搜 `RebootV4`；(c) 開機啟動資料夾（使用者與全使用者）；(d) Run 機碼 HKCU／HKLM；(e) `RebootV4.py`、`RebootV4.bat` 存在、sha256、mtime。
      checked 必須回報**單一數字**＝39，且 enumeration 表列數與該數字一致。
    verification: |
      evidence 內一張表，每列＝wiki 行號／原文片段／各主張的 J1 類型＋所在小節標題與日期依據／live 核對（指向 `live_checks.txt` 區段）／依 J1' 順序推出的 disposition＋一句理由（寫出是哪一條規則）。判定：表列數＝39；每個命中行號恰出現一次且集合等於凍結清單；disposition 與 J1'' 預先登記完全一致（fix＝{445,469}∪規則推出的額外 fix、defer＝{31,39,236,272,559,655}∪額外 defer、預先登記的 accept(ii) 17 行為 accept；J1'' 的「其餘 14 行」依其條款）；defer 列寫明所依的規則（規則 1 者附 L3 結果）；accept(ii) 列說明其所在小節的標題與日期；表內不得以「略」「同上」代替判定。out-of-scope finding（F-OOS-1，第 535 行小節）以獨立段附於表後，disposition 為 defer，且不影響表內任何行的行級 disposition（與 J1' 規則 3、7 一致）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的每一行在 wiki 頁內被更正；accept／defer 的行未被改動；專案記錄同步，且不宣稱超出證據的結論。
    verification: |
      (V1) 對每個 fix 行：修改後全文貼入 evidence；內容符合 J2、J3（逐句對照 `live_checks.txt`），並附「（2026-10-14 實測」註記與來源（`game-scheduler.ps1`／`CHANGELOG.md v1.4.0`）。
      (V2) 以執行前備份（`evidence/wiki_before.md`，sha256 必須＝B-wiki 的值）與修改後全檔 `diff`（貼入 `evidence/wiki.diff`）：除 fix 行外其餘每行完全相同；`git diff --numstat` 對該頁的增、刪行數各等於 fix 行數；`wc -l` 仍為 691；`tr -cd '\r' | wc -c` 仍等於行數；frontmatter 全部行不變。
      (V3) 殘留與負向檢查：修改後對整檔重跑 R_W，命中行號集合與凍結清單完全相同；全檔不再有「先對照此表確認 queue/skip/timeout 是否符合設計意圖」這句未加限定的指引；對 `wiki.diff` 的 `+` 行 `grep -nE "退役|棄用|不再使用"` 與 J4 禁用字 grep 皆為空（兩個 fix 行的原文本身不含這些字，故 `+` 行即新增文字）；accept／defer 行（含第 535 行小節）逐行確認與 `wiki_before.md` 相同。
      (V4) 專案記錄：新建 `items/todo-wiki-scheduler-queue-claims-stale.md`（狀態、發現日期、fix／accept／defer 數、defer 行清單與待使用者裁示項、out-of-scope finding、邊界聲明，並明講 `nikke/STATE.md` 的 F7／F8 索引表未登錄此項、待使用者）；在 F7 item 的「範圍外 finding」段加一行指標指向新 item（單行 Edit，其餘行不變）；`runtime/PROCESS_LOG.md` 在檔尾追加一節（目標／做了什麼／產出／與使用者裁示的關係／未完成），不碰檔內既有內容。新增文字符合 J4。
      (V5) 邊界：evidence 記錄本次實際寫入過的路徑集合 Wset（由執行者逐次寫入動作彙整）；Wset 與 J5 路徑的交集必須為空，Wset 以 targets 為上限。W0（執行前 J5 路徑的 `git status --porcelain` 加每檔 sha256）與結束時對照：有差異的檔案必須附其 `git diff` 與 mtime（`ls -l --time-style=full-iso`），並說明該差異與本次無關（判準：mtime 不在本次 session 寫入時間窗內，或 diff 內容與本次主題無關；兩者皆不成立則視為 RED）；B-live 四檔 S1＝S2＝基準值；game repo 狀態未被本次寫入。wiki、新 item、F7 item、PROCESS_LOG 在結束時皆為未 commit。
      (V6) 誠實聲明：evidence 與最終回報含 J6 的未稽核範圍、defer 行清單、out-of-scope finding，以及需要使用者裁示的項目（RebootV4 退役敘述；第 535 行小節是否也要標註）；不使用「已修復／已解決」類字樣，且不宣稱整頁已核對（邊界聲明寫成「本次僅審 R_W 命中的 39 行；其餘行未稽核」）。
completion: all outcomes GREEN

## 執行方式（Contract 區塊外；做法可調整，驗收標準不在此）
- commit 政策與順序：Contract 一寫定且 QA 核准，先 `git add plans/game-wiki-scheduler-queue-claims-stale/`＋`git commit -- plans/game-wiki-scheduler-queue-claims-stale/`，之後才寫入任何 target（NAS hook I-1-1）。只有該 plans 目錄路徑限定地 commit（Contract 一次、Evidence 一次、QA 執行後審核紀錄一次；後兩次都改同一個 `## Evidence` 段，QA 紀錄只是該段的最後一小節、分開 commit）；commit 時不得帶入非 targets 的檔案（`CONTRACT.rules.json` I-1-6）。wiki、新 item、F7 item 指標行、PROCESS_LOG 只改工作區、不 commit，等使用者確認（先前的 commit 授權只涵蓋當時那一批）。PROCESS_LOG 當時的工作區狀態於執行時量測，不預設。
- 寫入前備份：第一筆寫入前把該 wiki 頁 `cp` 到 `evidence/wiki_before.md`，並量 B-live 四檔的 S1、記錄 W0。
- 編輯方式：只用單行精準 Edit，保留 CRLF；不新增、不刪除行；不新增章節；歷史內文保留原字，只加註或（指引式）改寫。
- 範圍內若在執行中發現 Contract 未涵蓋的新問題，記為 out-of-scope finding，不擴大。
- QA 執行後審核紀錄寫在 `plans/game-wiki-scheduler-queue-claims-stale/game-wiki-scheduler-queue-claims-stale.md` 的 Evidence 段內，不碰 Contract 區塊。

## Evidence        <- 執行後填寫（Contract 段不得改）

所有原文輸出檔在 `plans/game-wiki-scheduler-queue-claims-stale/evidence/`。日期＝2026-10-14。Contract commit：`7d8b491`（早於任何 target 寫入）。

### 執行前閘門（`evidence/gates.txt`，18:11:36）
- B-wiki：sha256 ＝ `dcae6f357f7d956c73376ec1ffaa316091aa4edfd3b620cfbba6de300ba727e6`（符合）；`wc -l` 691；`tr -cd '\r' | wc -c` 691；`updated: 2026-10-14`；該頁 `git status --porcelain` 空。
- R_W 命中 39 行，行號集合與凍結清單逐字相同。
- B-live 四檔 S1：`game-scheduler.ps1` `cdfd74b1…4c49`、`CHANGELOG.md` `8de7474e…e296`、`RebootV4.py` `cb880e6c…60ca`（mtime 2026-07-31 23:03:17）、`RebootV4.bat` `3fccfc08…baf`（mtime 2026-08-04 04:32:33），全部等於基準。
- `evidence/wiki_before.md` sha256 ＝ B-wiki 值。W0：`evidence/W0_status.txt`、`evidence/W0_sha.txt`。

### O1（audit）
- live 證據原文：`evidence/live_checks.txt`。L1：ps1 grep `PendingGame|PendingQueuedAt|Test-SemFree|pendingTimer|queued|deferred` 無輸出（rc=1）；CHANGELOG v1.4.0 全文。L2：`Test-GameRunning`、`Invoke-Bat`、`Invoke-Tick`（Nikke／GF2／Bahamut／Ankulua 皆直接 `Invoke-Bat`；Nikke／GF2／Bahamut 另有 `Test-Path (Get-FinishSemPath …)` 今日已完成旗標，不是鎖檔判斷）、`$menuPokeCard.add_Click({ Invoke-Bat "PokeCard" })`。L3：RebootV4 的執行中程序（排除自身 PID）、工作排程器 Actions、開機啟動資料夾（使用者與全使用者）、Run 機碼（HKCU／HKLM／WOW6432Node）皆 0 筆；`.py`／`.bat` 存在、sha256、mtime；ps1 內 `RebootV4` 計數 0。
- **checked: 39**（表列數 39；`evidence/audit_table.md`）。fix 2（445、469）／defer 7（31、39、236、272、559、655、691）／accept 30。
- 與 J1'' 預先登記的差異：預先登記的 fix／defer／accept(ii) 完全吻合；「其餘 14 行」中 691 依規則 6、7 判 defer（與 31 為同一個「24hr 運作」前提主張），其餘 13 行 accept。此屬 J1'' 例外條款，不需 `contract-amend:`。647 為未過期的指引句，規則未明寫此類，已於表內揭露。
- F-OOS-1（第 535 行小節標題，非命中行）：獨立 finding，defer，不影響表內行級 disposition。

### O2（fix）
- **V1**：兩個 fix 行修改後全文見 `evidence/wiki.diff`（445、469）。445 行尾加註「已被 2026-08-30 v1.4.0 取代，見本節『（2026-10-14 實測）』說明」；469 改寫為「（2026-10-14 實測）…」說明：v1.4.0 移除 `PendingGame`／`PendingQueuedAt`／`Test-SemFree`／`pendingTimer` 與 `Invoke-Bat` 的 queued／deferred 分支（來源 CHANGELOG v1.4.0 Removed；ps1 grep 無輸出）；現行 `Invoke-Bat` 只擋同專案重複啟動（`skip: already running`），等鎖由各遊戲腳本自己的 `Semaphore(..., "wait")` 負責（L1 CHANGELOG「架構決定」與 Added 原文、L2 `Invoke-Bat`）；修改前改為對照 `CHANGELOG.md` v1.4.0 與現行 `Invoke-Bat`／`Invoke-Tick`。沒有寫摘錄以外的行為，沒有寫「scheduler 沒有 Test-Path」。
- **V2**（`evidence/post_edit_checks.txt`）：`diff` hunk 只有 `445c445`、`469c469`；`git diff --numstat` ＝ `2 2`；`wc -l` 691；CR 691；frontmatter 第 1–30 行相同；去掉 445、469 後全檔與 `wiki_before.md` 相同；`wiki_before.md` sha256 ＝ B-wiki 值；修改後 sha256 `286bdc10…af4`。
- **V3**：修改後 R_W 命中 39 行、行號集合與凍結清單相同；全檔 `先對照此表確認 queue/skip/timeout` 計數 0；`wiki.diff` 的 `+` 行 grep `退役|棄用|不再使用|已修復|已解決|修好` 計數 0；accept／defer 行（含第 535 行小節）與 `wiki_before.md` 相同（上列「去掉 445、469 後相同」即涵蓋）。
- **V4**（`evidence/V4_numstat.txt`）：新建 `items/todo-wiki-scheduler-queue-claims-stale.md`（狀態、fix／accept／defer 數、defer 清單與待使用者裁示、F-OOS-1、邊界聲明「本次僅審 R_W 命中的 39 行；其餘行未稽核」、明講 `nikke/STATE.md` 索引表未登錄此項、未 commit）；F7 item 範圍外 finding 段第 1 行行尾加指標（numstat `1 1`，其餘行不變）；`runtime/PROCESS_LOG.md` 檔尾追加一節（numstat `7 0`，CRLF 1080→1087，既有內容未動）。新增文字 grep `已修復|已解決|修好` 為 0。
- **V5**（`evidence/V5_boundary.txt`、`W1_status.txt`、`W1_sha.txt`、`W0_W1_diff.txt`）：Wset ＝ plan 目錄、wiki 頁、新 item、F7 item、PROCESS_LOG；Wset ∩ J5 ＝ 空。W0 與 W1 的差異只有 Wset 路徑與另一個 plan（`dropbox-game-bridge-changelog-align`）的 3 個檔案（mtime 18:12–18:13，非 J5 路徑、非本次寫入；他人的並行工作）。B-live 四檔 S2 ＝ S1 ＝ 基準值。四個 target 在結束時皆未 commit。**缺口**：game repo 的狀態在第一筆寫入前沒有存 G0（本次漏做）；目前 262 行，F7 當天為 260 行；結論只依「Wset 不含任何 game repo 路徑」。
- **V6**：最終回報與 item 含 J6 未稽核範圍、defer 清單、F-OOS-1 與待使用者裁示項目；不使用「已修復／已解決」，不宣稱整頁已核對。

### 未 commit 與邊界聲明
- wiki、新 item、F7 item 指標行、PROCESS_LOG 只改工作區、**未 commit**；commit 與 push 等使用者。
- RebootV4 退役／成因敘述（39、236、559、655）與 31、272、691 未改；第 535 行小節未改。
- `nikke/STATE.md` 未登錄新 item（J5 禁碰）。
- 本次僅審 R_W 命中的 39 行；其餘行未稽核。

### 執行後 QA 審核
**結論：核准**（同一 QA subagent a51eae0d3bb88197f，2026-10-14，唯讀、全部自行重跑，不採信自述）。附 3 個非阻擋 nit，不需重做。

- O1：`audit_table.md` 39 列、行號集合等於凍結清單，disposition 與 J1'' 一致（fix 2／defer 7／accept 30）；691 判 defer 站得住腳（現況式主張無 live 證據，落在「其餘 14 行」例外，表內有推導，不需 `contract-amend:`）；`live_checks.txt` 重跑相符（ps1 識別字 grep rc=1 無輸出、`RebootV4` 0 次、RebootV4 四面向皆 0、四檔 sha／mtime 與基準相同）。
- O2：wiki sha `286bdc10…`、numstat 2/2、691 行／CR 691、對 `wiki_before.md` 僅 445、469 兩處差異、R_W 命中仍 39 行、新增行無禁用詞；445／469 逐句對 CHANGELOG v1.4.0 與 ps1 有來源。
- V4：新 item、F7 指標行（1/1）、PROCESS_LOG（7 行追加、CRLF 保留）與 Contract 逐項相符；`STATE.md` 未動。
- V5：Wset 與 J5 無交集；W0/W1 差異僅 Wset 路徑與並行 plan `dropbox-game-bridge-changelog-align` 的檔案。G0 缺口經 QA 補償核查（`find -newermt` 掃 game 工作樹 18:11–18:20，只有遊戲自身 runtime log；game repo 最後 commit 10/08）判**非 RED**。
- 範圍：`7d8b491`、`74df177` 皆 path-limited、Contract 先於 Evidence；Contract 區塊無刪除行；四個 target 仍未 commit。
- 專案類型：`nikke/STATE.md` 與 TAXONOMY 確認屬 repeatable，無 `(done)` 收尾義務。

**非阻擋 nit（記錄，未改 Contract）**
1. G0：以後的 plan 應把「第一筆寫入前存 G0（game repo `status -s`）」放進執行前閘門；上列補償核查可補充 V5。
2. 規則缺口：J1'' 未寫「未過期的 (iii) 指引句」（行 647）如何判；本次判 accept。下次修 Contract 時補一條。
3. `live_checks.txt` L3 補充段：CHANGELOG 第 134–170 行輸出亂碼（編碼）、兩行 `rc=` 標示混淆（檔內已註明以 count 行為準），不影響結論。
