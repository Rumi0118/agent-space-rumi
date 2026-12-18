# gf2-project-md-deploy-folder-mode（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-project-md-deploy-folder-mode`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-project-md-deploy-folder-mode/`（6 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 更正 `project/repeatable/game-automation/gf2/agent/PROJECT.md` 裡與實際部署不符的「`SKL\GF2.skl`」說法：第 20 行「觸發」列寫 `SKL\GF2.bat` → `SKL\GF2.skl`、§5 部署流程第 3、4 步寫「`Compress-Archive` 重打包覆蓋 `SKL\GF2.skl`／解壓驗證」；實際上 `SKL\GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli`（資料夾模式），工作區的 `.py` 就是部署版，`SKL\GF2.skl`（mtime 2026-07-21）已不在執行路徑上。這是「使用者 2026-10-15 要求再選一個有把握的項目」之下，我選定的項目；選它的理由是證據已齊（前一個 Contract `plans/gf2-dispatch-click-frame-and-capturepic-path` 的 F-5 已登記、`plans/gf2-market-weekfree-tier-selected-check` 第 24 行早已採同一結論）、只動文件不動程式碼、不影響任何執行中的行程、可逆。
inherits: plans/gf2-dispatch-click-frame-and-capturepic-path（F-5 的來源與證據：`evidence/` 內的 SKL bat 內容與 `GF2.skl` mtime）；plans/gf2-market-weekfree-tier-selected-check（同結論的先例）；project/repeatable/game-automation/gf2/agent/AGENT.md（§4 收工前：進度寫 STATE／PROCESS_LOG／USER-PROMPT；§3 規則 6 針對遊戲程式碼 commit）
0.5 治理桶判斷：沿用既有 `project/repeatable/game-automation/gf2/`（repeatable 桶，不新建專案目錄、不套 one-shot 完工標記）。本 Contract 只動 GF2 專案自己的文件，不動共享治理檔案（`TAXONOMY.md`／`CONTRACT.md`／`skills/**`／`llm-wiki/**`／`commands/**` 都不在 targets）。
部署事實（以活的狀態為準，起草時實測）：`SKL\GF2.bat`、`Bahamut.bat`、`Ankulua.bat`、`Nikke.bat`、`PokeCard.bat` 全部是 `runsikulix.cmd -r ..\<Name>.sikuli`；`game-scheduler.ps1` 內 `.skl` 出現 0 次；`SKL\GF2.skl` 仍存在（1451801 bytes，mtime 2026-07-21 01:17）但沒有任何 `.bat`／`.ps1` 引用它。
不做（out-of-scope，記錄不處理，各自獨立、不合併成單一因果）：(i) `PROJECT.md` 第 20 行同一格裡的「semaphore 忙時**排隊不 skip**」——這是另一個獨立的過期說法（game-scheduler v1.4.0 已移除排隊層，見 `llm-wiki` commit `6a07b1f` 對 Nikke 的同型更正），不是 `.skl` 問題，登記為 F-1 defer；(ii) `agent/AGENT.md` P1「不要重打包 `.skl`」與 P2「打包衝突」的字面（硬性規則檔，字面無害，登記為 F-2 defer；註：O1(b) 的 grep 樣式不含「打包」，AGENT.md 的 P2 行不在 14 列內，只靠 F-2 手動登記，(b) 不代表已窮盡「打包」用語）；(iii) `skills/game-sikulix-index/SKILL.md` 整檔的 `.skl` 說法，含 :150 的 `git add GF2.sikuli/GF2.py GF2.sikuli/GF2.skl`，以及 :98–100 的 `Ankulua.skl`／`Bahamut.skl`／`PokeCard.skl`（共享 skill，不在本專案管轄，登記為 F-3 defer，disposition 對整檔而非只 :150）；(iii-b) `gf2/README.md:9` 現行職責描述「`.skl` 打包部署」與資料夾模式實況衝突（GF2 專案資料夾內的現行說明，非歷史記錄；為保持本 Contract 只改 PROJECT.md 三處，登記為 F-6 defer，由後續獨立項目處理；`archive/2026-09-17-old-storage-style/INDEX.md:20` 同文是歷史副本，accept）；(iv) `llm-wiki/wiki/game-automation-system.md:605` 的歷史敘述（描述封存當時狀況，登記為 F-4 accept）；(v) `RebootV4.py:36`、`RebootGun.py:15` 的 CapturePic 路徑（前一個 Contract 的 F-1、F-2，維持 defer）；(vi) `SKL\GF2.skl` 檔案本身不刪、不動。
已知殘餘風險（accept，非 finding）：(a) PROJECT.md 頂部「所有數字以 2026-08-28 校對為準」不因本次更正而重新校對，其他數字（行數 735、151 張圖等）不在本 Contract 範圍；(b) 之後若又有人改回 `.skl` 打包流程，文件會再次與實際不符，本 Contract 在改寫處標註「2026-10-15 實測」以便日後比對。
Commit 政策：本 Contract 只動 workflow-backup 內的文件，不動 game-automation repo、不動任何 `.py`。workflow-backup 的 commit 只是備份（使用者既定規則：路徑限定、不 push、不詢問）。本 Contract 先於 Evidence 與 targets 的 commit 單獨 commit（NAS hook I-1）。
targets:
  - project/repeatable/game-automation/gf2/agent/PROJECT.md
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/USER-PROMPT.md
  - project/repeatable/game-automation/gf2/items/done-project-md-deploy-folder-mode.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
  - plans/gf2-project-md-deploy-folder-mode/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點「部署形式」的所有說法與活的實況，確認 `PROJECT.md` 這兩處確實與實況衝突、且不是我看漏了別的部署路徑。
    scope: |
      所有 grep 一律在 Git Bash（不是 PowerShell）下、於 `<LEGACY-BACKUP-REPO>` 執行，指令如下，evidence 必須逐字貼出指令與原輸出（不得改寫指令）：
      (a) `grep -rn 'GF2\.skl' project/repeatable/game-automation/gf2/` → 預期 2 列：`agent/PROJECT.md:20`、`agent/PROJECT.md:101`；分類：兩列皆 fix（O2）；
      (b) `grep -rnE '重打包|Compress-Archive|\.skl' project/repeatable/game-automation/gf2/ --include=*.md | grep -v '^project/repeatable/game-automation/gf2/runtime/evidence'` → 預期 14 列；逐列分類為 fix（O2，PROJECT.md 的 20／101 兩列，以及 PROJECT.md 的其他命中若有）／defer（AGENT.md:20＝F-2；README.md:9＝F-6，須單獨一列分類，不得併入 accept）／accept（archive/**、items/**、runtime/PROCESS_LOG.md、STATE.md 等歷史記錄或無關命中，須逐列寫理由，不得整批帶過）；實際不是 14 列要寫明差異與原因；
      (c) 活的部署實況 5 項，逐項貼原始輸出：(c1) `SKL\GF2.bat`、`Bahamut.bat`、`Ankulua.bat`、`Nikke.bat`、`PokeCard.bat` 的 `runsikulix.cmd -r` 那一行；(c2) `SKL\GF2.skl` 的 `ls -l --time-style=long-iso`（預期 1451801 bytes、2026-07-21 01:17）；(c3) `grep -c '\.skl' <DROPBOX-ROOT>/Game/game-scheduler/game-scheduler.ps1`（預期 0）；(c4) `grep -rl 'GF2\.skl' <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/SKL/*.bat <DROPBOX-ROOT>/Game/game-scheduler/*.ps1`（預期無輸出，即 0 檔）；(c5) 引用先例：`plans/gf2-market-weekfree-tier-selected-check/gf2-market-weekfree-tier-selected-check.md` 第 24 行的原文，與 `plans/gf2-dispatch-click-frame-and-capturepic-path` 的 F-5 列；
      (d) 共享層同型說法 2 處，只登記不處理：`skills/game-sikulix-index/SKILL.md:150`（F-3）、`llm-wiki/wiki/game-automation-system.md:605`（F-4）；各貼一行原文（F-3 另列 `skills/game-sikulix-index/SKILL.md` :98–100 三行原文，仍計為 (d) 的同一項）；
      (e) 基線 4 檔：`PROJECT.md`（預期 CR=139、LF=139，即全檔 CRLF）、`STATE.md`（CR=0、LF=117）、`USER-PROMPT.md`（CR=0、LF=99）、`runtime/PROCESS_LOG.md`（CR=809、LF=809）。用 perl 計數（`perl -0777 -ne 'print tr/\r//, " ", tr/\n//'`；Git Bash 的 `grep -c` 會誤報 CR=0）；`git status --short -- <檔>` 為空（4 檔皆無未 commit 修改，不是則記錄他人 WIP 並只動自己的行）；另存 `PROJECT.md` 改動前全文副本於 `evidence/PROJECT.before.md`；
      O1 須登記的 findings（每筆都要 disposition）：F-1 第 20 行「排隊不 skip」過期＝defer；F-2 AGENT.md P1／P2 字面＝defer；F-3 game-sikulix-index SKILL 整檔（:98–100、:150）＝defer；F-4 wiki:605 歷史敘述＝accept；F-5 `SKL\GF2.skl` 檔案殘留＝accept（不刪）；F-6 `gf2/README.md:9`「`.skl` 打包部署」＝defer；其餘審核中新發現者另列
    verification: evidence 的 `checked` 等於 (a)2＋(b)14＋(c)5＋(d)2＋(e)4＝27，並逐項列出枚舉（上列指令與原輸出、逐列分類與理由、基線數字）；任一項實際計數與 scope 不符要在 evidence 明寫差異與原因；(c1)–(c4) 的原始輸出必須支持「資料夾模式、`.skl` 不在執行路徑」這個結論，若不支持（例如發現某 `.bat` 或排程器仍引用 `GF2.skl`）則 O2 不得執行，停下回報；所有 finding 都有 disposition
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 只改 `agent/PROJECT.md` 三處（第 20 行的 `→ SKL\GF2.skl` 部分、§5 第 3 步、§5 第 4 步），其餘一個字元都不動；§5 的步驟編號 1–7 維持不變，不新增也不刪除步驟。改寫要點：(1) 第 20 行把「`game-scheduler.ps1` → `SKL\GF2.bat` → `SKL\GF2.skl`」改為「`game-scheduler.ps1` → `SKL\GF2.bat`（`runsikulix.cmd -r ..\GF2.sikuli`，資料夾模式；2026-10-15 實測）」，同一格後半「；每日一次，semaphore 忙時**排隊不 skip**」原樣保留（F-1 defer）；(2) §5 第 3 步改為說明「不需重打包：`SKL\GF2.bat` 直接跑 `GF2.sikuli` 資料夾，工作區 `GF2.py` 即部署版，存檔後下次啟動生效；`SKL\GF2.skl`（2026-07-21 之後未更新）不在執行路徑上，不要重打包（2026-10-15 實測）」；(3) §5 第 4 步改為「確認改動：`git diff` 只含預期行（舊的『解壓驗證 `.skl`』已隨 `.skl` 不再使用而取消）」。
    verification: 【編輯前】`PROJECT.md` 與 O1(e) 基線一致（CR=139、LF=139、`git status` 空、sha256 記錄）。【編輯後】(1) `git diff -U0 -- project/repeatable/game-automation/gf2/agent/PROJECT.md` 全文存檔；只有 2 個 hunk：`@@ -20 +20 @@` 與 `@@ -101,2 +101,2 @@`（原第 101、102 行相鄰，`-U0` 會合併為同一 hunk），合計 3 刪 3 增；另跑 `git diff --numstat -- <PROJECT.md>`，預期輸出 `3	3	<path>`；不得有其他 hunk；(2) `grep -rn 'GF2\.skl' project/repeatable/game-automation/gf2/agent/PROJECT.md` 的命中列都出現在「不在執行路徑上／不要重打包」的否定語境（預期 1 列：第 3 步），不得再有任何一列把 `GF2.skl` 當成觸發目標或部署步驟；`grep -n 'Compress-Archive' agent/PROJECT.md` 命中列必須是否定語境或 0 列；(3) 編輯後 CR 數等於 LF 數（改寫的 3 行也是 CRLF）、LF 數仍為 139（不增不減行）；(4) 全檔其餘 136 行逐行與 `evidence/PROJECT.before.md` 相同：在 Git Bash 於 `project/repeatable/game-automation/gf2/agent/` 下執行 `diff <(sed '20d;101d;102d' evidence-path/PROJECT.before.md) <(sed '20d;101d;102d' PROJECT.md)`（evidence-path 為該 Contract 的 evidence 資料夾實際路徑），預期無輸出、exit 0，附指令與輸出；(5) 新文字中「已修復／已解決」等定性完成用語計數 0；(6) 第 20 行「排隊不 skip」字樣仍在（證明 F-1 沒被順手改）
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 文件同步（AGENT.md §4 收工前）：(a) 新增 `items/done-project-md-deploy-folder-mode.md`（狀態／日期 header＋事實，記錄 O1 的活實況、改了哪三處、F-1～F-6 的 disposition）；(b) `STATE.md` 在「已完成索引」表末尾**新增一列**（不改既有列），連到上述 item；(c) `runtime/PROCESS_LOG.md` 追加一節（CRLF）；(d) `USER-PROMPT.md` 追加一個條目，格式比照既有（`YYYY-MM-DD — 標題`＋`> 原文`＋`---`，LF），原文為使用者原始訊息整句 `/project-run 再選一個有把握的項目處理`（含 `/project-run ` 前綴，比照既有 2026-10-09 條目寫法），逐字、不校正；同一句話使用者在本 session 送過多次，條目只記一次，對應最後一次（2026-10-15T05:41Z 的 enqueue），條目標題日期為 2026-10-15；(e) 以 workflow-backup 路徑限定 commit，不 push。
    verification: (1) item 檔存在、LF、內容含 F-1～F-6 各自的 disposition 與 O1 的 `checked`；(2) `git diff -U0 -- STATE.md` 只有 1 個 hunk、純新增 1 列（0 刪）、位置在「已完成索引」表內最後一列之後、「待辦索引」標題之前；(3) `PROCESS_LOG.md` 改前 CR=809／LF=809，改後 CR 等於 LF（仍為 CRLF），且 `git diff -U0` 只有檔尾追加（0 刪）；(4) `USER-PROMPT.md` 只有檔尾追加（0 刪），LF、CR=0，新條目的 `>` 引文與使用者原始訊息逐字相同：對主 session 逐字稿 `<USER-HOME>\.claude\projects\C--ClaudeCode\8f9207fe-4cbc-4a32-8223-61a6122947a7.jsonl` 執行限定 `"type":"queue-operation"` 且 `"content":"/project-run 再選一個有把握的項目處理"}` 的整句 `grep -F` 比對（不得用只含「再選一個有把握的項目處理」的寬鬆樣式，該樣式會命中指令展開／摘要／Contract 本文），預期 5 列（五次 enqueue），並附最後一列的時間戳記（預期 2026-10-15T05:41Z）；USER-PROMPT 新條目引文與該整句 `content` 值逐字相同；(5) 4 份新增行的禁用詞（「已修復」「已解決」「已領取」）計數 0；(6) commit 只含 targets 內的檔案（`git show --stat` 逐檔列出，不得有他人的檔案），先是 Contract commit（已存在於 Evidence 之前）、再是文件同步 commit、最後是 Evidence commit；(7) `git status --short -- project/repeatable/game-automation/gf2 plans/gf2-project-md-deploy-folder-mode` 在最後一個 commit 後為空，且未 push（`git status -sb` 顯示 ahead）
completion: all outcomes GREEN

## 修訂記錄
- 2026-10-15（執行前，QA 計畫審核第 1 輪後修訂，尚無 Evidence）：(1) O2 驗證改為 2 個 hunk（`-20 +20`、`-101,2 +101,2`）＋`--numstat` 3 3，並寫出 `sed '20d;101d;102d'` 的 diff 指令；(2) O3(d) 引文改為含 `/project-run ` 前綴的整句，驗證改為限定 queue-operation 整句比對；(3) 新增 F-6（`gf2/README.md:9` defer）、F-2 註明 grep 樣式不含「打包」、F-3 改為整檔 disposition。
- 2026-10-15（執行前，QA 計畫審核第 2 輪後修訂，尚無 Evidence）：O3 statement (a) 與 verification (1) 的 disposition 範圍由 F-1～F-5 改為 F-1～F-6；O1(d) 補註 F-3 另列 SKILL.md :98–100 三行原文。

## Evidence

執行日期 2026-10-15。Contract 區塊（第 1–41 行）與修訂記錄未改動。原始輸出與逐項分類在 `plans/gf2-project-md-deploy-folder-mode/evidence/`：`O1-raw.txt`（O1 指令逐字與原輸出）、`O1-audit.md`（逐列分類、findings）、`PROJECT.before.md`（改前全文，位元組相同）、`O2-diff.txt`（`git diff -U0` 全文）、`O2-verify.txt`、`O3-verify.txt`。文件同步 commit：`cd73bc2`（只含 5 個 targets 檔）。

### O1 — GREEN（checked = 27，與 Contract 預期相符，無計數差異）

(c1)–(c4) 原始輸出支持「資料夾模式、`.skl` 不在執行路徑」，故 O2 得以執行。

| # | 項目 | 結果 |
|---|---|---|
| 1 | (a) `PROJECT.md:20` | 命中，分類 fix（O2） |
| 2 | (a) `PROJECT.md:101` | 命中，分類 fix（O2）；(a) 實際 2 列，相符 |
| 3 | (b1) `AGENT.md:20` | defer（F-2） |
| 4 | (b2) `PROJECT.md:20` | fix（O2） |
| 5 | (b3) `PROJECT.md:101` | fix（O2） |
| 6 | (b4) `archive/2026-09-17-old-storage-style/INDEX.md:20` | accept（歷史副本） |
| 7 | (b5) `archive/…/RESUME.md:41` | accept（歷史記錄） |
| 8 | (b6) `archive/…/RESUME.md:54` | accept（歷史記錄） |
| 9 | (b7) `archive/2026-09-20-item-split/todo-market-weekfree-not-found-mon-thu.md:92` | accept（已寫 folder mode） |
| 10 | (b8) `items/done-f4-execution-environment-check.md:8` | accept（歷史記錄） |
| 11 | (b9) `items/done-f5-blank-sikulix-ide.md:12` | accept（歷史記錄） |
| 12 | (b10) `items/todo-f3-special-event-dates.md:38` | accept（已寫不需重打包） |
| 13 | (b11) `README.md:9` | defer（F-6，單獨一列） |
| 14 | (b12) `runtime/PROCESS_LOG.md:287` | accept（已寫不用打包） |
| 15 | (b13) `runtime/PROCESS_LOG.md:650` | accept（已寫不重打包） |
| 16 | (b14) `STATE.md:14` | accept（歷史記錄，一致）；(b) 實際 14 列＝fix 2＋defer 2＋accept 10，相符 |
| 17 | (c1) 5 支 `.bat` | 皆為 `runsikulix.cmd" -r ..\<Name>.sikuli`（見下方差異註記） |
| 18 | (c2) `GF2.skl` | 1451801 bytes、2026-07-21 01:17，相符 |
| 19 | (c3) `game-scheduler.ps1` 內 `.skl` 計數 | 0，相符（另 :68 `GF2 = Join-Path $SKLDir "GF2.bat"`） |
| 20 | (c4) 引用 `GF2.skl` 的 `.bat`／`.ps1` | 0 檔，相符 |
| 21 | (c5) 先例原文 | `plans/gf2-market-weekfree-tier-selected-check/…md` 第 24 行與 `plans/gf2-dispatch-click-frame-and-capturepic-path` F-5 列已貼 |
| 22 | (d) `skills/game-sikulix-index/SKILL.md:150`（含 :98–100） | 已貼原文，F-3 defer |
| 23 | (d) `llm-wiki/wiki/game-automation-system.md:605` | 已貼原文，F-4 accept |
| 24 | (e) `PROJECT.md` | CR=139 LF=139，`git status` 空，sha256 `b5ed32f1…e147` |
| 25 | (e) `STATE.md` | CR=0 LF=117，`git status` 空 |
| 26 | (e) `USER-PROMPT.md` | CR=0 LF=99，`git status` 空 |
| 27 | (e) `runtime/PROCESS_LOG.md` | CR=809 LF=809，`git status` 空 |

與 Contract 字面不符之處（不影響結論）：(c1) Contract 只寫「`runsikulix.cmd -r` 那一行」，未給逐字指令；第一次用字面 `grep 'runsikulix.cmd -r'` 為 0 命中，原因是 `.bat` 內 `cmd` 與 `-r` 之間有一個引號（`runsikulix.cmd" -r`），不是缺該行；改用 `'runsikulix.cmd" -r'` 後 5 支皆命中，兩次嘗試都記在 `O1-raw.txt`。

Findings disposition：F-1 defer；F-2 defer；F-3 defer；F-4 accept；F-5 accept（`GF2.skl` 不刪不動）；F-6 defer；審核中無其他新發現。

### O2 — GREEN（6 項驗證皆符合）

編輯前：`PROJECT.md` CR=139／LF=139、`git status` 空、sha256 `b5ed32f1…e147`，與 O1(e) 一致。編輯後 sha256 `e2c38e8f…ff8b`。

| # | 驗證 | 結果 |
|---|---|---|
| 1 | `git diff -U0` 2 個 hunk、`--numstat` | `@@ -20 +20 @@`、`@@ -101,2 +101,2 @@`，3 刪 3 增；`--numstat` 輸出 `3	3	<path>`；全文 `O2-diff.txt` |
| 2 | `grep -rn 'GF2\.skl'`／`grep -n 'Compress-Archive'` | 前者 1 列（第 101 行，「`SKL\GF2.skl`（…）不在執行路徑上，不要重打包」，否定語境）；後者 0 列 |
| 3 | CR／LF | 139／139（CRLF 維持、行數不增不減） |
| 4 | `diff <(sed '20d;101d;102d' PROJECT.before.md) <(sed '20d;101d;102d' PROJECT.md)` | 無輸出、exit 0，比對 136 行 |
| 5 | 新文字禁用詞計數 | 0 |
| 6 | 第 20 行「排隊不 skip」 | 仍在（計數 1） |

### O3 — GREEN（驗證 (1)–(5) 已實測；(6)(7) 見末段）

| # | 驗證 | 結果 |
|---|---|---|
| 1 | item 檔 | 存在、LF（CR=0／LF=41）；F-1～F-6 各一列 disposition；含 O1 `checked` = 27 |
| 2 | `STATE.md` | `git diff -U0` 1 個 hunk（`@@ -74,0 +75 @@`）、`--numstat` `1	0`；新列在「已完成索引」最後一列（派遣次數獎勵）之後、空行與「待辦索引」之前；CR=0／LF=118 |
| 3 | `PROCESS_LOG.md` | 改前 809／809，改後 816／816（CR 等於 LF）；`@@ -809,0 +810,7 @@`，`--numstat` `7	0`，純檔尾追加 |
| 4 | `USER-PROMPT.md` | `@@ -99,0 +100,6 @@`，`--numstat` `6	0`，純檔尾追加；CR=0／LF=105；queue-operation 整句 `grep -F` 5 列，最後一列 `2026-10-15T05:41:38.546Z`；新條目引文與 jsonl `content` 值逐字相同（IDENTICAL） |
| 5 | 4 份新增行禁用詞 | `PROJECT.md`、`STATE.md`、`PROCESS_LOG.md`、`USER-PROMPT.md` 新增行皆 0；item 全檔 0 |
| 6 | commit 範圍 | Contract commit `0ebab37`（先於 Evidence）→ 文件同步 commit `cd73bc2`（`git show --stat`：STATE.md、USER-PROMPT.md、agent/PROJECT.md、items/done-project-md-deploy-folder-mode.md、runtime/PROCESS_LOG.md，共 5 檔 58 增 3 刪，無他人檔案）→ Evidence commit（本區塊所在，hash 無法寫進自己，見回報） |
| 7 | 最後一個 commit 後 `git status --short -- project/repeatable/game-automation/gf2 plans/gf2-project-md-deploy-folder-mode` 為空、未 push | 需在 Evidence commit 之後才能執行；結果寫在給主 session 的回報，不回寫本檔（回寫會再產生未 commit 的修改） |

### 與預期或指示不一致之處（如實記錄）

1. O1(c1) 引號差異，見上。
2. `USER-PROMPT.md` 新條目標題與引文之間保留一個空行，比照既有條目（執行指示寫「下一行」，既有條目實為標題、空行、`>` 引文）。
3. 工作樹內有他人的未 commit 修改（例如 `plans/nikke-*`、`plans/pokecard-*`），未碰、未納入任何 commit；`git add`／`git commit` 皆路徑限定。
4. 執行過程中誤在 `/tmp` 建立過一個暫存檔 `null_b`（一個失誤的 shell 區塊產生），已立即刪除，不在任何 commit 內。
5. 殘餘風險（Contract 已列 accept）：F-1／F-2／F-3／F-6 仍留有過期或字面不一致的說法，待後續項目處理。
