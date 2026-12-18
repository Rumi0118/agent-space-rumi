# gf2-readme-deploy-folder-mode（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-readme-deploy-folder-mode`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-readme-deploy-folder-mode/`（6 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 更正 `project/repeatable/game-automation/gf2/README.md` 第 9 行現行職責描述裡過期的「`.skl` 打包部署」：該行把「`.skl` 打包部署」列為本專案的維護範圍，但實際部署是資料夾模式（`SKL\GF2.bat` = `runsikulix.cmd -r ..\GF2.sikuli`，工作區 `GF2.py` 即部署版，`SKL\GF2.skl` 停在 2026-07-21、不在執行路徑上）。這是「使用者 2026-10-15 再次要求再選一個有把握的項目」之下我選定的項目；它是前一個 Contract `plans/gf2-project-md-deploy-folder-mode` 登記為 F-6 defer 的項目，證據已齊（前一個 Contract 的 O1 活實況、`PROJECT.md:101` 已改好的現行說法）、只動 1 行文件、不動程式碼、不影響執行中的行程、可逆。
inherits: plans/gf2-project-md-deploy-folder-mode（F-6 的來源與活實況證據：`evidence/O1-raw.txt`）；plans/gf2-market-weekfree-tier-selected-check（同結論先例，第 24 行）；project/repeatable/game-automation/gf2/agent/AGENT.md（§4 收工前：進度寫 STATE／PROCESS_LOG／USER-PROMPT）
0.5 治理桶判斷：沿用既有 `project/repeatable/game-automation/gf2/`（repeatable 桶，不新建專案目錄、不套 one-shot 完工標記）。本 Contract 只動 GF2 專案自己的文件，不動共享治理檔案（`TAXONOMY.md`／`CONTRACT.md`／`skills/**`／`llm-wiki/**`／`commands/**` 都不在 targets）。
部署事實（以活的狀態為準，起草時實測）：`SKL\GF2.bat` 等 5 支 `.bat` 都是 `runsikulix.cmd -r ..\<Name>.sikuli`（`runsikulix.cmd` 與 `-r` 之間有引號，grep 時用 `'runsikulix.cmd" -r'`）；`game-scheduler.ps1` 內 `.skl` 出現 0 次；`SKL\GF2.skl` 仍存在（1451801 bytes，mtime 2026-07-21 01:17）但沒有任何 `.bat`／`.ps1` 引用它。
不做（out-of-scope，記錄不處理，各自獨立、不合併成單一因果）：(i) `agent/PROJECT.md` 第 20 行「semaphore 忙時**排隊不 skip**」——前一個 Contract 稱它「過期（排隊層已移除）」，本次盤點重新核對後認為該說法需要更精確的分類：排程器（`game-scheduler.ps1`）確實沒有排隊層，只有 `Test-GameRunning` → `skip: already running`（:93、:227–228），但 GF2 腳本自己在 `RemoteRun_lock` 等待（`common.Semaphore(..., "wait")` 無 timeout；`items/todo-livingroom-operations-room-claim-force-break-rerun.md:12` 記錄 10-02 05:03:57 觸發後在 `RemoteRun_lock` 排隊約 55 分鐘），所以「semaphore 忙時排隊」在行為上大致成立，只是機制歸屬（排程器 vs 腳本）寫得不精確；登記為 F-1 defer（描述不精確，不是行為錯誤，需要另一個 Contract 精確改寫機制歸屬）；(ii) `agent/AGENT.md` P1「不要重打包 `.skl`」與 P2「打包衝突」的字面（硬性規則檔，P1 的字面在資料夾模式下仍無害，登記為 F-2 defer）；(iii) `skills/game-sikulix-index/SKILL.md` 整檔的 `.skl` 說法，含 :98–100 的 `Ankulua.skl`／`Bahamut.skl`／`PokeCard.skl` 與 :150 的 `git add GF2.sikuli/GF2.py GF2.sikuli/GF2.skl`（共享 skill，不在本專案管轄，登記為 F-3 defer）；(iv) `llm-wiki/wiki/game-automation-system.md:605` 的歷史敘述（描述封存當時狀況，登記為 F-4 accept）；(v) `SKL\GF2.skl` 檔案本身不刪、不動（F-5 accept）；(vi) `archive/2026-09-17-old-storage-style/INDEX.md:20` 與 `RESUME.md`、`archive/2026-09-20-item-split/**` 的 `.skl` 說法是封存的歷史副本，不改（F-6 accept）；(vii) `RebootV4.py:36`、`RebootGun.py:15` 與 `GF2.py` 等所有程式碼檔。
已知殘餘風險（accept，非 finding）：(a) `README.md` 其餘行（含 frontmatter `description`）未逐行重新校對，只處理第 9 行；(b) 之後若又有人改回 `.skl` 打包流程，文件會再次與實際不符，本 Contract 在改寫處標註「2026-10-15 實測」以便日後比對。
Commit 政策：本 Contract 只動 workflow-backup 內的文件，不動 game-automation repo、不動任何 `.py`。workflow-backup 的 commit 只是備份（使用者既定規則：路徑限定、不 push、不詢問）。本 Contract 先於 Evidence 與 targets 的 commit 單獨 commit（NAS hook I-1）。工作樹內有他人的未 commit 修改（如 `plans/nikke-*`），一律不碰、不納入 commit。
targets:
  - project/repeatable/game-automation/gf2/README.md
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/USER-PROMPT.md
  - project/repeatable/game-automation/gf2/items/done-readme-deploy-folder-mode.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
  - plans/gf2-readme-deploy-folder-mode/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點「`.skl`／打包」說法與活的部署實況，確認 `README.md:9` 確實與實況衝突、且 GF2 專案內沒有我看漏的第二處現行說法。
    scope: |
      所有 grep 一律在 Git Bash（不是 PowerShell）下、於 `<LEGACY-BACKUP-REPO>` 執行，每個 shell 命令開頭先賦值 `GF2DIR=project/repeatable/game-automation/gf2`，指令中一律以 `"$GF2DIR"` 展開，含 `grep -v` 的樣式也用雙引號（`"^$GF2DIR/runtime/evidence"`，不得把 `$GF2DIR` 放在單引號內），evidence 必須逐字貼出（含賦值那一段）指令與原輸出（不得改寫指令）：
      (a) `grep -n '\.skl' "$GF2DIR/README.md"` → 預期 1 列：`:9`；分類：fix（O2）；
      (b) `grep -rnE '重打包|Compress-Archive|\.skl|打包' "$GF2DIR" --include=*.md | grep -v "^$GF2DIR/runtime/evidence"` → 預期 35 列（起草時實測，分布：agent/AGENT.md 2、agent/PROJECT.md 2、archive/** 4、items/done-f4／done-f5／todo-f11／todo-f3 各 1 共 4、items/done-project-md-deploy-folder-mode.md 13、README.md 1、runtime/PROCESS_LOG.md 7、STATE.md 2）；逐列分類為 fix（README.md:9 一列）／defer（AGENT.md:20、:21＝F-2）／accept（其餘：PROJECT.md:101、:102 是前一個 Contract 已改好的否定語境；archive/**＝F-6；items/** 與 runtime/PROCESS_LOG.md 與 STATE.md 是歷史記錄；須逐列寫理由，不得整批帶過）；實際不是 35 列要寫明差異與原因；
      (c) 活的部署實況 5 項，逐項貼原始輸出：(c1) `SKL\GF2.bat`、`Bahamut.bat`、`Ankulua.bat`、`Nikke.bat`、`PokeCard.bat` 的 `runsikulix.cmd" -r` 那一行（用 `grep -n 'runsikulix.cmd" -r'`；若同時貼出字面 `'runsikulix.cmd -r'` 為 0 命中的嘗試也要保留）；(c2) `SKL\GF2.skl` 的 `ls -l --time-style=long-iso`（預期 1451801 bytes、2026-07-21 01:17）；(c3) `grep -c '\.skl' <DROPBOX-ROOT>/Game/game-scheduler/game-scheduler.ps1`（預期 0）；(c4) `grep -rl 'GF2\.skl' <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/SKL/*.bat <DROPBOX-ROOT>/Game/game-scheduler/*.ps1`（預期無輸出）；(c5) 引用先例：`GF2DIR/agent/PROJECT.md` 第 101 行現行原文（前一個 Contract 已改為「不需重打包」），與 `plans/gf2-market-weekfree-tier-selected-check/gf2-market-weekfree-tier-selected-check.md` 第 24 行原文；
      (d) 共享層與相鄰說法 3 項，只登記不處理，各貼原文：(d1) `skills/game-sikulix-index/SKILL.md` :98–100 與 :150（F-3）；(d2) `llm-wiki/wiki/game-automation-system.md:605`（F-4）；(d3) `"$GF2DIR/agent/PROJECT.md"` :20 原文，加 `game-scheduler.ps1` :90–91 註解、:93、:227–228 原文，加 `items/todo-livingroom-operations-room-claim-force-break-rerun.md:12` 原文（F-1 的重新分類證據）；
      (e) 基線 4 檔：`README.md`（預期 CR=0、LF=24）、`STATE.md`（CR=0、LF=118）、`USER-PROMPT.md`（CR=0、LF=105）、`runtime/PROCESS_LOG.md`（CR=816、LF=816）。用 perl 計數（`perl -0777 -ne 'print "CR=", tr/\r//, " LF=", tr/\n//, "\n"'`；Git Bash 的 `grep -c` 會誤報 CR=0）；`git status --short -- <檔>` 為空（4 檔皆無未 commit 修改，不是則記錄他人 WIP 並只動自己的行）；另存 `README.md` 改動前全文副本於 `evidence/README.before.md`（用 cp，並記 sha256）；
      O1 須登記的 findings（每筆都要 disposition）：F-1 `PROJECT.md:20`「排隊不 skip」機制歸屬不精確＝defer；F-2 AGENT.md P1／P2 字面＝defer；F-3 game-sikulix-index SKILL 整檔＝defer；F-4 wiki:605 歷史敘述＝accept；F-5 `SKL\GF2.skl` 檔案殘留＝accept（不刪）；F-6 archive/** 歷史副本＝accept；其餘審核中新發現者另列
    verification: evidence 的 `checked` 等於 (a)1＋(b)35＋(c)5＋(d)3＋(e)4＝48，並逐項列出枚舉（上列指令與原輸出、逐列分類與理由、基線數字）；任一項實際計數與 scope 不符要在 evidence 明寫差異與原因；(c1)–(c4) 的原始輸出必須支持「資料夾模式、`.skl` 不在執行路徑上」這個結論，若不支持（例如發現某 `.bat` 或排程器仍引用 `GF2.skl`）則 O2 不得執行，停下回報；所有 finding 都有 disposition
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 只改 `GF2DIR/README.md` 第 9 行的一個短語，其餘一個字元都不動：把「`.skl` 打包部署」改為「資料夾模式部署（`SKL\GF2.bat` 直接跑 `GF2.sikuli`，不打包 `.skl`；2026-10-15 實測）」；該行其餘文字（「協助修改與維護 `GF2.sikuli/GF2.py` 這支 24hr 常駐 SikuliX 遊戲點擊腳本——邏輯、圖片資源、」與「、GF2 自身的 log 健康度」）原樣保留，全檔行數不增不減。
    verification: 【編輯前】`README.md` 與 O1(e) 基線一致（CR=0、LF=24、`git status --short` 為空、sha256 記錄）。【編輯後】(1) `git diff -U0 -- GF2DIR/README.md` 全文存檔（evidence/O2-diff.txt）；只有 1 個 hunk `@@ -9 +9 @@`，1 刪 1 增；`git diff --numstat -- GF2DIR/README.md` 預期 `1	1	<path>`；(2) `grep -n '\.skl' GF2DIR/README.md` 命中 1 列（:9），且為「不打包」的否定語境，不得再有任何一列把 `.skl` 打包當成維護範圍；(3) 編輯後 CR=0、LF=24（維持 LF、不增不減行）；(4) 全檔其餘 23 行逐行與 `evidence/README.before.md` 相同：在 Git Bash 下執行 `diff <(sed '9d' evidence-path/README.before.md) <(sed '9d' GF2DIR/README.md)`（evidence-path 為該 Contract 的 evidence 資料夾實際路徑），預期無輸出、exit 0，附指令與輸出；(5) 第 9 行保留的前後段文字與改前逐字相同：用 Bash 參數展開比對，`b=$(sed -n 9p evidence-path/README.before.md); a=$(sed -n 9p "$GF2DIR/README.md"); old='`.skl` 打包部署'; new='資料夾模式部署（`SKL\GF2.bat` 直接跑 `GF2.sikuli`，不打包 `.skl`；2026-10-15 實測）'; [ "${b/"$old"/}" = "${a/"$new"/}" ] && echo SAME`，預期輸出 `SAME`，附指令與輸出（新短語含反斜線與反引號，Bash 工具與 perl 都可能吞掉反斜線，必要時把指令寫成 scratchpad 內的腳本檔再執行，並在 evidence 附腳本內容）；(5b) 直接證明反斜線沒掉：`sed -n 9p "$GF2DIR/README.md" | grep -cF 'SKL\GF2.bat'`，預期輸出 `1`；(6) 新增文字中「已修復／已解決／已領取」計數 0
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 文件同步（AGENT.md §4 收工前）：(a) 新增 `items/done-readme-deploy-folder-mode.md`（狀態／日期 header＋事實，記錄 O1 的活實況、改了哪一處、F-1～F-6 的 disposition，並寫明 F-1 的重新分類：前一個 Contract `done-project-md-deploy-folder-mode.md` 稱第 20 行「排隊不 skip」過期，本次核對認為排程器無排隊層屬實、但腳本自己在 `RemoteRun_lock` 等待，說法機制歸屬不精確而非行為錯誤；前一個 item 檔不修改；並註明本 Contract 的 F-編號獨立，前一個 Contract 的 F-6 即本次 O2 的修正對象，本 Contract 的 F-6 是 archive 歷史副本）；(b) `STATE.md` 在「已完成索引」表末尾**新增一列**（不改既有列），連到上述 item；(c) `runtime/PROCESS_LOG.md` 追加一節（CRLF）；(d) `USER-PROMPT.md` 追加一個條目，格式比照既有（現有檔尾是上一個條目的引文行，其後沒有 `---`，分隔線放在條目之前）：檔尾追加 6 行 = 空行、`---`、空行、標題 `2026-10-15 — 再選一個有把握的項目處理（再一次）`、空行、`> /project-run 再選一個有把握的項目處理`，0 刪、LF、CR=0（追加後 LF=111），原文為使用者原始訊息整句（含 `/project-run ` 前綴），逐字、不校正；同一句話使用者在本 session 送過多次，本條目對應最新一次（2026-10-15T12:25:47Z 的 enqueue）；(e) 以 workflow-backup 路徑限定 commit，不 push。
    verification: (1) item 檔存在、LF、內容含 F-1～F-6 各自的 disposition、F-1 重新分類說明與 O1 的 `checked`；(2) `git diff -U0 -- STATE.md` 只有 1 個 hunk、純新增 1 列（0 刪）、位置在「已完成索引」表內最後一列（`agent/PROJECT.md` 部署形式說法更正那列）之後、「待辦索引」標題之前；(3) `PROCESS_LOG.md` 改前 CR=816／LF=816，改後 CR 等於 LF（仍為 CRLF），且 `git diff -U0` 只有檔尾追加（0 刪）；(4) `USER-PROMPT.md` 只有檔尾追加（`git diff --numstat` 預期 `6	0`，0 刪），LF、CR=0（LF 由 105 變 111），新條目的 `>` 引文與使用者原始訊息逐字相同：對主 session 逐字稿 `<USER-HOME>\.claude\projects\C--ClaudeCode\8f9207fe-4cbc-4a32-8223-61a6122947a7.jsonl` 執行限定 `"type":"queue-operation"` 且 `"content":"/project-run 再選一個有把握的項目處理"}` 的整句 `grep -F` 比對（不得用只含「再選一個有把握的項目處理」的寬鬆樣式），預期 6 列（起草時實測：2026-10-14T09:56:58Z、11:19:56Z、13:40:38Z、18:11:24Z，2026-10-15T05:41:38Z、12:25:47Z），並附最後一列時間戳記（預期 2026-10-15T12:25:47Z；若執行時已有更新的同句 enqueue，以實跑為準並寫明）；USER-PROMPT 新條目引文與該整句 `content` 值逐字相同；(5) 4 份新增行的禁用詞（「已修復」「已解決」「已領取」）計數 0；(6) commit 只含 targets 內的檔案（`git show --stat` 逐檔列出，不得有他人的檔案），先是 Contract commit（已存在於 Evidence 之前）、再是文件同步 commit、最後是 Evidence commit；(7) `git status --short -- project/repeatable/game-automation/gf2 plans/gf2-readme-deploy-folder-mode` 在最後一個 commit 後為空，且未 push（`git status -sb` 顯示 ahead）
completion: all outcomes GREEN

## 修訂記錄
- 2026-10-15（執行前，QA 計畫審核第 1 輪後修訂，尚無 Evidence）：(1) O1(b) 分布中 `done-project-md-deploy-folder-mode.md` 由 14 改為 13（總數 35 與 checked=48 不變）；(2) O3(d) USER-PROMPT 追加格式改為 6 行（空行、`---`、空行、標題、空行、引文），驗證加 numstat `6 0` 與 LF 105→111；(3) O1 指令改用 `"$GF2DIR"` 雙引號展開並要求貼出賦值；(4) O2 驗證 (5) 寫出參數展開指令與腳本檔備案，新增 (5b) 直接驗證 `SKL\GF2.bat` 反斜線；(5) O1(d3) 補 `game-scheduler.ps1` :90–91 註解；(6) O3(a) 註明 F-編號與前一個 Contract 獨立。

## Evidence

執行日期 2026-10-15。Contract 區塊（第 1–41 行）與修訂記錄未改動。原始輸出與逐項分類在 `plans/gf2-readme-deploy-folder-mode/evidence/`：`O1-raw.txt`（O1 指令逐字與原輸出，含賦值 `GF2DIR=…`）、`O1-audit.md`（35 列逐列分類、findings）、`README.before.md`（改前全文，位元組相同）、`O2-diff.txt`（`git diff -U0` 全文）、`O2-verify.txt`、`O3-verify.txt`。文件同步 commit：`b9c8d01`（只含 5 個 targets 檔：README.md、STATE.md、USER-PROMPT.md、items/done-readme-deploy-folder-mode.md、runtime/PROCESS_LOG.md）。

### O1 — GREEN（checked = 48，與 Contract 預期相符，無計數差異）

(c1)–(c4) 原始輸出支持「資料夾模式、`.skl` 不在執行路徑」，故 O2 得以執行。(b) 實際 35 列，分布與 Contract 逐項相符（AGENT.md 2、PROJECT.md 2、archive/** 4、done-f4／done-f5／todo-f11／todo-f3 各 1、done-project-md-deploy-folder-mode.md 13、README.md 1、PROCESS_LOG.md 7、STATE.md 2），逐列分類 fix 1、defer 2、accept 32，每列理由見 `O1-audit.md`。

| # | 項目 | 結果 |
|---|---|---|
| 1 | (a) `README.md:9` | 命中 1 列（預期 1），fix（O2） |
| 2–36 | (b) 35 列：b1–b2 `AGENT.md:20／:21`；b3–b4 `PROJECT.md:101／:102`；b5–b8 `archive/**` 4 列；b9–b10 `done-f4`／`done-f5`；b11–b23 `done-project-md-deploy-folder-mode.md` 13 列；b24 `todo-f11:51`；b25 `todo-f3:38`；b26 `README.md:9`；b27–b33 `PROCESS_LOG.md:102／287／650／812／813／815／816`；b34–b35 `STATE.md:14／:75` | b1–b2 defer（F-2）；b26 fix（O2）；其餘 32 列 accept（b5–b8 屬 F-6），35 列逐列理由見 `O1-audit.md`；列數 35 與預期相符 |
| 37 | (c1) 5 支 `.bat` 的 `runsikulix.cmd" -r` 行 | 皆為 `runsikulix.cmd" -r ..\<Name>.sikuli`（見下方註記） |
| 38 | (c2) `SKL\GF2.skl` | 1451801 bytes、2026-07-21 01:17，相符 |
| 39 | (c3) `game-scheduler.ps1` 內 `.skl` 計數 | 0，相符（另 :68 `GF2 = Join-Path $SKLDir "GF2.bat"`） |
| 40 | (c4) 引用 `GF2.skl` 的 `.bat`／`.ps1` | 0 檔，相符 |
| 41 | (c5) 先例原文 | `PROJECT.md:101` 現行原文與 `plans/gf2-market-weekfree-tier-selected-check/…md` 第 24 行已貼 |
| 42 | (d1) `skills/game-sikulix-index/SKILL.md` :98–100、:150 | 已貼原文，F-3 defer |
| 43 | (d2) `llm-wiki/wiki/game-automation-system.md:605` | 已貼原文，F-4 accept |
| 44 | (d3) `PROJECT.md:20`＋`game-scheduler.ps1` :90–91、:93、:227–228＋`todo-livingroom-…:12` | 已貼原文，F-1 重新分類證據；另補 `libs/common.py:608` `Semaphore(..., "wait")` 迴圈與 `GF2.py:753` 呼叫點（`O1-raw.txt` 末段） |
| 45 | (e) `README.md` | CR=0 LF=24，`git status --short` 空，sha256 `c14c5750…2483`（與 `README.before.md` 相同） |
| 46 | (e) `STATE.md` | CR=0 LF=118，`git status --short` 空 |
| 47 | (e) `USER-PROMPT.md` | CR=0 LF=105，`git status --short` 空 |
| 48 | (e) `runtime/PROCESS_LOG.md` | CR=816 LF=816，`git status --short` 空 |

與 Contract 字面不符之處（不影響結論）：(c1) Contract 指令為 `grep -n 'runsikulix.cmd" -r'`，實跑也貼了字面 `'runsikulix.cmd -r'` 的 0 命中嘗試（5 支皆 0），原因是 `cmd` 與 `-r` 之間有引號。

Findings disposition：F-1 defer（重新分類為機制歸屬不精確）；F-2 defer；F-3 defer；F-4 accept；F-5 accept（`GF2.skl` 不刪不動）；F-6 accept；審核中無其他新發現。

### O2 — GREEN（(1)–(6) 與 (5b) 皆符合）

編輯前：`README.md` CR=0／LF=24、`git status --short` 空、sha256 `c14c5750…2483`（`HEAD` 版本與改前副本相同），與 O1(e) 一致。編輯後 sha256 `4725d16d…f529`。以 Edit 工具編輯，反斜線未掉。

| # | 驗證 | 結果 |
|---|---|---|
| 1 | `git diff -U0`、`--numstat` | 1 個 hunk `@@ -9 +9 @@`，1 刪 1 增；`--numstat` 輸出 `1	1	<path>`；全文 `O2-diff.txt` |
| 2 | `grep -n '\.skl' README.md` | 1 列（:9），為「不打包 `.skl`」的否定語境，無任何一列把 `.skl` 打包當維護範圍 |
| 3 | CR／LF | CR=0／LF=24（維持 LF、行數不增不減） |
| 4 | `diff <(sed '9d' README.before.md) <(sed '9d' README.md)` | 無輸出、exit 0，比對 23 行 |
| 5 | 參數展開比對（腳本內容與輸出在 `O2-verify.txt`） | `SAME` |
| 5b | `sed -n 9p README.md \| grep -cF 'SKL\GF2.bat'` | `1` |
| 6 | 新增文字「已修復／已解決／已領取」計數 | 0 |

### O3 — GREEN（驗證 (1)–(5) 已實測；(6)(7) 見下）

| # | 驗證 | 結果 |
|---|---|---|
| 1 | item 檔 | 存在、LF（CR=0／LF=50）；F-1～F-6 各一列 disposition（計 6 列）；含 O1 `checked` = 48 與「F-1 重新分類說明」一節；註明 F-編號獨立（前一個 Contract 的 F-6 即本次 O2 修正對象） |
| 2 | `STATE.md` | `git diff -U0` 1 個 hunk（`@@ -75,0 +76 @@`）、`--numstat` `1	0`、刪除行 0；新列在第 76 行，緊接「已完成索引」最後一列（`agent/PROJECT.md` 部署形式說法更正）之後，第 77 行為空行，第 78 行為「待辦索引」標題；CR=0／LF=119 |
| 3 | `PROCESS_LOG.md` | 改前（工作樹）816／816，改後 823／823（CR 等於 LF）；`@@ -816,0 +817,7 @@`，`--numstat` `7	0`，純檔尾追加。註：`HEAD` 版本因 `core.autocrlf` 以 LF 存放（CR=0／LF=816），故「改前 CR=816」指工作樹版（見 `O1-raw.txt`） |
| 4 | `USER-PROMPT.md` | `@@ -105,0 +106,6 @@`，`--numstat` `6	0`，純檔尾追加；CR=0／LF=111（105→111）；queue-operation 整句 `grep -F` 6 列（2026-10-14T09:56:58Z、11:19:56Z、13:40:38Z、18:11:24Z，2026-10-15T05:41:38Z、12:25:47Z），最後一列時間戳記 `2026-10-15T12:25:47.627Z`（無更新的同句 enqueue）；新條目引文與 jsonl `content` 值逐字相同（IDENTICAL） |
| 5 | 新增行禁用詞（已修復／已解決／已領取） | `STATE.md`、`PROCESS_LOG.md`、`USER-PROMPT.md`、`README.md` 新增行皆 0；item 全檔 0 |
| 6 | commit 範圍 | Contract commit `7a56e39`（先於 Evidence，1 檔）→ 文件同步 commit `b9c8d01`（`git show --stat`：README.md、STATE.md、USER-PROMPT.md、items/done-readme-deploy-folder-mode.md、runtime/PROCESS_LOG.md，共 5 檔 65 增 1 刪，無他人檔案）→ Evidence commit（本區塊所在，hash 無法寫進自己，見回報） |
| 7 | 最後一個 commit 後 `git status --short -- project/repeatable/game-automation/gf2 plans/gf2-readme-deploy-folder-mode` 為空、未 push | 需在 Evidence commit 之後才能執行；結果寫在給主 session 的回報，不回寫本檔（回寫會再產生未 commit 的修改） |

### F-1～F-6 disposition（本 Contract 的 F-編號）

| ID | 內容 | disposition |
|---|---|---|
| F-1 | `PROJECT.md:20`「排隊不 skip」機制歸屬不精確（排程器無排隊層、腳本自己在 `RemoteRun_lock` 等待） | defer |
| F-2 | `AGENT.md` P1（:20）／P2（:21）字面 | defer |
| F-3 | `skills/game-sikulix-index/SKILL.md` 整檔 `.skl` 說法 | defer |
| F-4 | `llm-wiki/wiki/game-automation-system.md:605` 歷史敘述 | accept |
| F-5 | `SKL\GF2.skl` 檔案殘留 | accept（不刪、不動） |
| F-6 | `archive/**` 歷史副本 | accept |

### 與預期或指示不一致之處（如實記錄）

1. O1(c1) 字面樣式 0 命中，見上（Contract 已預告，不是差異）。
2. `HEAD` 版 `PROCESS_LOG.md` 因 `core.autocrlf` 為 CR=0／LF=816，工作樹版為 CR=816／LF=816；O3 驗證 (3) 以工作樹版為準（改前 816／816、改後 823／823）。git 對 `README.md`、`STATE.md` 等 LF 檔會輸出「LF will be replaced by CRLF」的 autocrlf 警告，不影響內容。
3. 工作樹內有他人的未 commit 修改（例如 `plans/nikke-*`），未碰、未納入任何 commit；`git add`／`git commit` 皆路徑限定。
4. 驗證腳本與暫存檔都放在 scratchpad，沒有用 `/tmp`。
5. 殘餘風險（Contract 已列 accept）：`README.md` 其餘行未逐行校對；F-1／F-2／F-3 仍留有字面不精確的說法，待後續項目處理；本次只改文件，沒有遊戲畫面可驗證。
