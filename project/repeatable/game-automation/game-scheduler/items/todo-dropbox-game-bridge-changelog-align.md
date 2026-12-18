# dropbox-game-bridge-changelog-align（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/dropbox-game-bridge-changelog-align`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/dropbox-game-bridge-changelog-align/`（15 個文字檔）。
- 個資已換成佔位符。

---

# dropbox-game-bridge-changelog-align

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

使用者下達 `/project-run 再選一個有把握的項目處理`。承接上一案 `plans/dropbox-game-bridge-readme-align`（已 QA 核准並 commit `0f69b82`、`756e092`）的範圍外發現 OS-1：`work-script/dropbox-game-bridge/CHANGELOG.md` 沒記錄腳本路徑的變更。選這項的理由：事實來源全在 git 歷史、磁碟上的腳本、Task Scheduler 即時輸出與 wiki，可離線逐項核對；只動一個文件，不碰腳本、排程、遊戲畫面。

**起草時已核對的事實（O1 要重新獨立核對，不採信此處自述）**：
- `CHANGELOG.md` 共 29 行（`i/lf w/crlf`：git blob 為 LF、工作檔為 CRLF；CR=29、LF=29、bytes=2677、無 BOM、檔尾為 `\r\n`），條目 v1.3.0（2026-08-20）、v1.2.0（2026-07-31）、v1.1.0、v1.0.0。工作樹乾淨。
- git 歷史中改過 `.ps1`／`.vbs` 的 commit 只有四個：`c6237d6`（2026-07-27 初版）、`077bce7`（07-27 加 `sync-both.ps1`）、`690e8c4`（2026-08-13，`push-log.ps1` +13／-2）、`2db121a`（2026-08-23，commit 訊息標題為「session 2026-08-21」；`push-log.ps1`、`pull-scripts.ps1`、`register-tasks.ps1` 與 CHANGELOG v1.3.0 條目同一個 commit 進來）。CHANGELOG 條目標題的日期是工作 session 日期，不是 commit 日期（v1.2.0 標 07-31，卻在 08-13 的 commit 才進 git）。
- `2db121a` 對腳本的實際改動：`push-log.ps1` 的 `$dst` 由 `<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog` 改成 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`、`$logFile` 改到 `0AutoLog` 底下、步驟 1 的註解改寫並加「不可移除」警語；`pull-scripts.ps1` 的 `$src` 與 `/XD` 改成 `R:\CloudData\…`、`$logFile` 改到 `0AutoLog`；`register-tasks.ps1` 的 Push 間隔 2→10。**鏡像步驟（`robocopy $src $dst /MIR`）在 `2db121a` 前後都存在**，git 歷史看不到「移除」；v1.3.0 條目寫「移除 push-log.ps1 的 DropboxRealSync 鏡像段落」，其依據是 wiki `game-automation-system.md:322`（「對它的 robocopy 已移除（2026-08-20）」）。
- v1.3.0 條目只記到「移除舊鏡像段」與「Push 2→10 分鐘」；**沒有記** `$dst`／`$src`／`/XD` 改指 `<NAS-DROPBOX-ROOT>\Game\…`（wiki:113 標「2026-08-21 更正」），也沒記兩支腳本的 `$logFile` 搬到 `0AutoLog`（commit 訊息有寫）。
- 順帶發現、不在本 Contract 範圍：wiki:115 把「Push 2→10 分鐘」標為 2026-08-21，CHANGELOG v1.3.0 標 2026-08-20，git 無法裁決；`TODO.md` 247、255 兩條已過時。

**project/ 治理判斷（`project-run` 步驟 0.5）**：單一工具文件維護，有明確終點，但 `project/repeatable/` 沒有 dropbox-game-bridge 專案目錄、也不值得為一個 CHANGELOG 條目新建 `project/one-shot/`；沿用上一案的做法，Contract 放 `plans/dropbox-game-bridge-changelog-align/`，不新建 project/ 目錄。

**修法設計**：
1. O1：對 CHANGELOG 快照每一行、以及五支腳本在 git 歷史中的每一個 hunk，逐項對照事實來源，產出「相符／過時或缺漏／無可核對事實」清單與 finding。
2. O2：只在 `## v1.3.0` 標題之前**純插入**一個新條目 `## v1.3.1 — 2026-08-21`（版本號採 patch 級，因為只是補記路徑與 log 位置，無新功能；日期取 wiki:113 與 commit `2db121a` 標題共同標示的 session 日期）。條目沿用既有格式（標題、摘要句、`**Purpose**`、`**注意**`）。既有 v1.0.0–v1.3.0 條目逐字不動（changelog 是歷史紀錄，v1.3.0 所述「移除舊鏡像段」在 wiki 上有依據，只是之後的現況需要補記，不是改寫歷史）。新條目同時以一句話釐清「v1.3.0 移除的是指向 `D:\DropboxRealSync` 的舊段；現行 `/MIR` 鏡像步驟的目的端是 `R:\CloudData\…`」。
3. 不改任何 `.ps1`／`.vbs`／`.lnk`、README、PURPOSE、排程；不執行 push／pull／register-tasks。

**範圍外、本 Contract 不處理**：v1.3.0 條目日期與 wiki:115 日期不一致（記 `defer`）；`690e8c4` 的 restructure（`work-script/` 併入 workflow-backup、加入 `archive/v1.0.0/`、三個 `.lnk` 入庫）是否要補條目；README、PURPOSE；`TODO.md` 247／255 兩條（交付完成後另案經 `todo-management` skill 處理，不納入本次交付，I-1-6）。執行中若在這些位置發現問題，記入 Evidence 範圍外清單，disposition 填 `defer`。

**執行順序與寫入範圍**：(i) 本 Contract 先**單獨 commit**（pathspec 只含本 `.md`，先看 `git diff --cached --stat` 避免撈到共用 index 內其他 session 的東西），之後才 commit 任何觸碰 `work-script/dropbox-game-bridge/**` 的內容（I-1-1(b)）；commit／push 需先問使用者；(ii) 只寫入 `work-script/dropbox-game-bridge/CHANGELOG.md` 與 `plans/dropbox-game-bridge-changelog-align/**`；(iii) 改動前 CHANGELOG 複本、`git diff`、五個腳本檔與排程輸出的前後雜湊存進 `evidence/`。

## Contract        ← 執行前寫定，之後不得修改

objective: 讓 `work-script/dropbox-game-bridge/CHANGELOG.md` 補記五支腳本在 git 歷史與現況中、尚未被任何條目涵蓋的變更（`R:\CloudData` 路徑、`$logFile` 位置），且既有條目逐字不動，並且不改動 `work-script/dropbox-game-bridge/` 目錄內 CHANGELOG 以外的任何檔案、排程或捷徑。

inherits: `llm-wiki/wiki/game-automation-system.md` 第 113 行、第 115 行與第 320–322 行（`<NAS-DROPBOX-ROOT>\Game\` 為正確路徑、`D:\DropboxRealSync` 是死路）

targets:
  - work-script/dropbox-game-bridge/CHANGELOG.md
  - plans/dropbox-game-bridge-changelog-align/**

outcomes:
  - id: O1
    kind: audit
    statement: CHANGELOG.md 的每一行，以及五支腳本在 git 歷史中的每一個變更 hunk，都已對照事實來源核對；所有「CHANGELOG 沒涵蓋的變更」與「CHANGELOG 與現況不符的敘述」都已列為 finding 並有 disposition。
    scope: 兩部分，各自獨立計數、獨立報告，缺一即 RED。**部分 A（CHANGELOG 行）**：範圍＝O1 開始時存下的快照 `evidence/CHANGELOG.before.md`（sha256 記於 `evidence/O1_snapshot_hash.txt`）的全部行（含空白行），行數以快照 `wc -l` 計（起草時為 29，以實測為準）。**部分 B（腳本 hunk）**：範圍＝命令 `git log --reverse --no-color -p -U0 --format='COMMIT %h %ad' --date=short -- work-script/dropbox-game-bridge/push-log.ps1 work-script/dropbox-game-bridge/pull-scripts.ps1 work-script/dropbox-game-bridge/sync-both.ps1 work-script/dropbox-game-bridge/_run-hidden.vbs work-script/dropbox-game-bridge/register-tasks.ps1` 輸出中的全部 hunk，個數以 `grep -c '^@@'` 計（初次新增檔案的 commit，其整檔內容為一個 hunk；hunk 個數以實測為準）。事實來源共 4 項（計數規則：git 歷史的 diff 與 commit 訊息合算 1 項；五個磁碟上的腳本檔現況合算 1 項；`Export-ScheduledTask -TaskName GameLogBridge_Push` 與 `GameLogBridge_Pull` 的 XML 合算 1 項；`llm-wiki/wiki/game-automation-system.md` 第 113、115、320–322 行合算 1 項）。
    verification: 全部成立，缺一即 RED。(0) 快照完整性（本機 `core.autocrlf=true`，工作檔為 CRLF、git blob 為 LF，**不得**拿 `git show HEAD:… | sha256sum` 與工作檔直接比 sha256）：快照必須在任何寫入 CHANGELOG 之前建立，且以下兩條**同時**成立，否則 RED，hash 比對一律在 Git Bash 做：(i) `CHANGELOG.before.md` 與 O1 開始當下 live CHANGELOG 的原始位元組 `sha256sum` 相同；(ii) 兩者的 `git hash-object` 都等於 `git rev-parse HEAD:work-script/dropbox-game-bridge/CHANGELOG.md`。命令與輸出存 `evidence/O1_snapshot_hash.txt`。另證明五支腳本現況 = HEAD：`git status --short -- work-script/dropbox-game-bridge` 無輸出，存同檔。(1) 部分 A：`evidence/O1_changelog_audit.md` 對快照每一行有一列「行號 → 相符／過時或缺漏／無可核對事實 → 對照的事實來源」，列數等於快照 `wc -l`。分類規則（先於判定寫定）：與 HEAD／現行腳本內容或 wiki 第 113、115、320–322 行**矛盾**者為「過時或缺漏」；敘述有對應事實可核對且一致者為「相符」；條目標題日期為 session 日期、設計意圖、Purpose 等 git 與現況都無法核對者為「無可核對事實」（標題日期若與 wiki 日期衝突，另列 finding）。(2) 部分 B：`evidence/O1_hunk_audit.md` 對範圍內每個 hunk 有一列「commit → 檔案 → hunk 標頭 → 一句話說明改了什麼 → 被 CHANGELOG 哪個版本的哪一行涵蓋，或『未涵蓋』」，列數等於 `grep -c '^@@'`；`evidence/O1_hunk_source.txt` 逐字存該 `git log -p` 原始輸出。「涵蓋」的判準：該 hunk 的實質改動（路徑、頻率、旗標、檔案新增）在條目文字裡找得到對應敘述；只是註解改寫或空白的 hunk，標「僅註解」並說明，不需涵蓋，但不得標為「涵蓋」。(3) 兩部分的 `enumeration` 分別是 `evidence/O1_changelog_audit.md` 與 `evidence/O1_hunk_audit.md`；evidence 的 `checked` 分開報 `lines=<快照行數>`、`hunks=<hunk 個數>`、`sources=4`，三個數都必須與實測相符。(4) 每個「過時或缺漏」與每個「未涵蓋」都有 finding id 與 disposition（fix｜accept｜defer）；disposition 為 accept 或 defer 者須附理由與依據。(5) Background 列出的三件事每一件都必須有至少一個 finding 涵蓋，或附逐字反證說明為何不成立：(5a) `$dst`／`$src`／`/XD` 改指 `R:\CloudData\…` 未被涵蓋；(5b) 兩支腳本 `$logFile` 搬到 `0AutoLog` 未被涵蓋；(5c) v1.3.0 第 4 行「移除 … 鏡像段落」與現行 `push-log.ps1` 仍有 `/MIR` 鏡像步驟之間的落差。缺任何一件即 RED。(5a)(5b) 的 disposition **必須是 fix**，除非附逐字反證證明該事實不成立（此時須在 `O1_hunk_audit.md` 貼出反證原文）；(5c) 可判 fix，或判 accept 並附理由與依據。(6) `evidence/O1_sources.txt` 逐字存 4 項事實來源在核對當下的內容（五支腳本全文與 sha256、兩份排程 XML、wiki 第 113、115、320–322 行原文），並逐字存四個 commit（`c6237d6`、`077bce7`、`690e8c4`、`2db121a`）的完整訊息（`git log --format=fuller` 的輸出，含 subject 與 body）。(7) 範圍外發現另列 `evidence/O1_out_of_scope.md`，disposition 一律 `defer`，不列入 O2。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition 為 fix 的每一處都已由新增的 `## v1.3.1 — 2026-08-21` 條目補記或釐清，且與事實來源一致；除這個新條目外，CHANGELOG.md 沒有任何內容變動，且 `work-script/dropbox-game-bridge/` 目錄內除 CHANGELOG.md 外沒有任何檔案、排程設定或捷徑被改動。
    verification: 以下 8 項全部成立，缺一即 RED。(a) 純插入：`git diff -U0 --patience -- work-script/dropbox-game-bridge/CHANGELOG.md` 恰好 1 個 hunk，舊側長度為 0（`@@ -2,0 +3,N @@` 型式：插在改前第 2 行之後、`## v1.3.0` 標題之前），刪除行數 0；另以位元組級比對證明既有內容逐字不動：改前快照去掉 CR 後，與改後檔「刪掉新增區段」後去掉 CR 的內容 `diff` 為空（命令與輸出存 `evidence/O2_unchanged.txt`，並記改前改後各自的行數，改後行數＝改前行數＋新增行數）。(b) 新條目格式：新條目必須含標題 `## v1.3.1 — 2026-08-21`（與 v1.3.0 標題相同的「`## vX.Y.Z — YYYY-MM-DD`」形式）、一段摘要句、`**Purpose**：` 段與 `**注意**：` 段，與既有條目格式一致；標題日期 `2026-08-21` 必須同時出現在 `evidence/O1_sources.txt` 的 wiki 第 113 行原文與 `O1_sources.txt` 內 commit `2db121a` 完整訊息的標題（`session 2026-08-21`）；`O2_format.md` 逐項核對。(c) 逐句對照：新條目的每一個事實敘述（每個路徑、每個檔名、每個「由 X 改為 Y」、「僅註解」類說法）都在 `evidence/O2_fix_map.md` 有一列「修改後原文 ↔ 對應事實來源（檔案與行號，或 `git show` 的 hunk）」，表以新條目的事實敘述為列單位（列數＝新條目事實敘述數，另附一欄指出該敘述對應哪個 fix finding），且 O1 的每個 fix finding 至少被一列對應到；新條目**不得**出現事實來源以外的陳述，尤其不得宣稱鏡像步驟在哪一天被「恢復」或「重新加入」（git 歷史看不出）、不得宣稱 v1.3.0 條目有誤。(d) 路徑集合檢查：新條目內的所有路徑一律以反引號包住（與既有條目風格相同），使路徑 token 以反引號結束、不會吞進後面的中文字；新增區段內所有符合正規表示式 `[A-Z]:[\\][^ "`)]*` 的路徑 token，以及所有以 `<NAS-SMB>\`（兩個反斜線開頭）起頭的 UNC 路徑 token，每一個都出現在 `evidence/O1_sources.txt` 中，或被標為明示歷史註記（同行含 `v1.3.0`，句意是「已移除／舊路徑」）；原始命令輸出**不修剪**，每個命中一列，存 `evidence/O2_paths.md`，MISS 數必須為 0 或每個 MISS 都有明示歷史註記放行。(e) O1 部分 B 在 O2 後的狀態：`evidence/O2_hunk_coverage.md` 重列 O1 中被判為 fix 的每個「未涵蓋」hunk，指出新條目的哪一句涵蓋它；O2 之後 disposition 為 fix 的「未涵蓋」hunk 數必須為 0，accept／defer 的維持原 disposition。(f) 換行檢查：因 `core.autocrlf=true`，LF-only 的新行在 `git diff` 看不出來，所以**必須用位元組級命令**（禁止用 grep 檢查 CR，Git Bash 的 grep 會先剝掉行尾 CR）：`tr -cd '\r' < CHANGELOG.md | wc -c` 必須等於 `wc -l < CHANGELOG.md`；`head -c 3 CHANGELOG.md | od -An -tx1` 不得是 `ef bb bf`；`tr -d '\r' < CHANGELOG.md | wc -c` 加上 CR 數必須等於 `wc -c < CHANGELOG.md`；檔尾仍為 `\r\n`；`git diff --numstat` 的異動行數不得等於整檔行數。每次 Edit 後立即跑一次，不等最後一起驗；輸出存 `evidence/O2_eol.txt`。(g) 執行前後各存一份：`git status --short -- work-script/dropbox-game-bridge`（改後只多出 `CHANGELOG.md` 一項）、五個腳本檔、工具資料夾內的 3 個 `.lnk`（`立即同步Game.lnk`、`立即拉回Script.lnk`、`立即推送Log.lnk`；桌面捷徑不納入）、`README.md`、`PURPOSE.md` 的 sha256、兩份 `Export-ScheduledTask` XML 的 sha256（**不含** `Get-ScheduledTaskInfo`，其 LastRunTime／NextRunTime 每 10 分鐘變動）；前後完全相同。含中文的輸出一律用 PowerShell 工具寫成 UTF-8 無 BOM 檔，不從 Bash 呼叫 powershell.exe。存 `evidence/O2_before_after.txt`。(h) 必要內容：新增區段內以 `grep -F` 逐一確認含下列固定字串，每個字串一列命中行，輸出存 `evidence/O2_required_tokens.txt`：`<NAS-DROPBOX-ROOT>\Game`、`0AutoLog`、`push-log_run.log`、`pull-scripts_run.log`；任一字串缺漏即 RED（防止只寫 (5c) 釐清句而漏掉 (5a)(5b)，除非 O1 對該項附有逐字反證）。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
執行日：2026-10-14。檔案皆在 `evidence/`。Contract 段落執行中未動。

### O1（audit）

- `checked`：`lines=29`、`hunks=15`、`sources=4`；`enumeration`：`O1_changelog_audit.md`（29 列）、`O1_hunk_audit.md`（15 列）。
- (0) 快照完整性：`O1_snapshot_hash.txt`（快照與當時 live CHANGELOG 同 sha256 `e80bd567…d251`，`git hash-object` 與 `HEAD:` blob 皆 `f0e885d3…`；五支腳本現況 = HEAD）。
- 部分 A：相符 11、過時或缺漏 1（L4）、無可核對事實 17。部分 B：涵蓋 8、僅註解 3、未涵蓋 4（#9 #10 #11 #12）。
- (5a)(5b)(5c) 皆成立：F-01 fix、F-02 fix、F-03 fix。
- 來源 4 項與四個 commit 完整訊息：`O1_sources.txt`；hunk 原文：`O1_hunk_source.txt`。

| finding | 內容 | disposition |
|---|---|---|
| F-01 | `$dst`／`$src`／`/XD` 改指 `R:\CloudData\…` 未記載 | fix（O2） |
| F-02 | `$logFile` 搬到 `0AutoLog` 未記載 | fix（O2） |
| F-03 | v1.3.0 L4「移除鏡像段落」與現行 `/MIR` 步驟的落差 | fix（O2，釐清句） |
| F-04 | 690e8c4 目錄搬遷沒有條目 | defer |
| F-05 | v1.3.0 日期（08-20）與 wiki:115（08-21）不一致 | defer |
| F-06 | 2db121a push-log 步驟 1 僅註解改寫 | accept |
| F-07 | 690e8c4 push-log 僅空白／註解 | accept |

範圍外發現 OS-1…OS-6 全部 defer：`O1_out_of_scope.md`（含 `TODO.md` 第 247、255 行已過時，另案經 `todo-management`）。

### O2（fix，`audit_ref: O1`，`covers: all-fix-disposition`）

| 項 | 結果 | 證據 |
|---|---|---|
| (a) 純插入 | PASS：1 個 hunk `@@ -2,0 +3,7 @@`，numstat `7 0`，改後 36 = 29 + 7 行；原始位元組 `cmp` IDENTICAL，去掉插入段後 sha256 等於快照 | `O2_unchanged.txt` |
| (b) 格式／日期 | PASS：標題、摘要句、`**Purpose**：`、`**注意**：`齊備；`2026-08-21` 同時見於 wiki:113 與 2db121a 標題 | `O2_format.md` |
| (c) 逐句對照 | PASS：11 個事實敘述皆有來源行號；F-01、F-02、F-03 皆被命中；無來源以外的陳述 | `O2_fix_map.md` |
| (d) 路徑集合 | PASS：10 個命中、7 個不同 token、MISS 0 | `O2_paths.md` |
| (e) hunk 涵蓋 | PASS：原 fix 的 4 個未涵蓋 hunk 皆已涵蓋，剩餘 fix 未涵蓋 = 0 | `O2_hunk_coverage.md` |
| (f) 換行 | PASS：CR = LF = 36、無 BOM、3777 + 36 = 3813、檔尾 `\r\n`、numstat 7 ≠ 36 | `O2_eol.txt` |
| (g) 前後雜湊 | PASS：13 列（5 腳本、README、PURPOSE、3 個 `.lnk`、2 份 XML 與 `lnkcount=3`）前後完全相同；`git status --short -- work-script/dropbox-game-bridge` 只有 ` M …/CHANGELOG.md` | `O2_before_after.txt` |
| (h) 必要字串 | PASS：4 個字串於第 3–9 行皆命中（2、2、1、1 行） | `O2_required_tokens.txt` |

### 最終狀態

- `git status --short -- work-script/dropbox-game-bridge plans/dropbox-game-bridge-changelog-align`：` M work-script/dropbox-game-bridge/CHANGELOG.md`、`?? plans/dropbox-game-bridge-changelog-align/`；暫存區（`git diff --cached --stat`）為空。
- 本案寫入的檔案只有 `CHANGELOG.md` 與 `plans/dropbox-game-bridge-changelog-align/**`；`evidence/` 內沒有暫存檔。
- 未 commit、未 push（需先問使用者）。工作樹內其他 session 的 plans／project／work-script 異動與本案無關，不在 targets，不納入。
- defer 項（F-04、F-05、OS-1…OS-6）未處理，不阻擋本案。

### QA 紀錄

- 計畫審核：第 1 輪未核准（D1–D4，已於 Contract 凍結前修正）；第 2 輪核准。
- 執行後審核：待送審。
