# dropbox-game-bridge-readme-align（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/dropbox-game-bridge-readme-align`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/dropbox-game-bridge-readme-align/`（13 個文字檔）。
- 個資已換成佔位符。

---

# dropbox-game-bridge-readme-align

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

使用者下達 `/project-run 選一個有把握的項目處理`。從 `TODO.md` 的未完成項目中選了「`[遊戲點擊][Claude] dropbox-game-bridge README.md 對齊現況`」，理由：事實來源都是磁碟上的檔案與 Task Scheduler 的即時輸出，可離線逐項核對；只動文件，不碰遊戲腳本、不連遠端、不需要遊戲畫面證據。

**起草時已核對的事實（O1 要重新獨立核對，不採信此處自述）**：
- `README.md` 共 135 行，目錄 `work-script/dropbox-game-bridge/`（`<WORK-SCRIPT>` 是指向 `workflow-backup\work-script` 的 junction）。工作樹乾淨（`git status -- work-script/dropbox-game-bridge` 無輸出）；README、CHANGELOG mtime 皆 2026-08-23 10:25，`push-log.ps1`／`pull-scripts.ps1` mtime 10:29（晚於文件）。
- `push-log.ps1` 現況：步驟 1 `robocopy $src $dst /MIR`，`$dst = <NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`；步驟 2 NAS 封存；`$logFile = D:\Dropbox\...\0AutoLog\push-log_run.log`。`pull-scripts.ps1` 現況：`$src = <NAS-DROPBOX-ROOT>\Game`、`/XD` 也是 `R:\CloudData\...`。
- Task Scheduler 即時輸出：`GameLogBridge_Push`、`GameLogBridge_Pull` 的重複間隔都是 `PT10M`，狀態 Ready。
- `llm-wiki/wiki/game-automation-system.md:113`：「dropbox-game-bridge 正確路徑 `<NAS-DROPBOX-ROOT>\Game\`（2026-08-21 更正，舊路徑 `D:\DropboxRealSync` 是 Dropbox Smart Sync placeholder，從未實際同步）」。
- 起草時目測 README 已與上述不符的位置（O1 必須獨立列出，不得只照抄此清單）：第 4、6、7 行（仍以 `D:\DropboxRealSync` 為目的地／來源）、第 13–25 行 `push-log.ps1` 程式碼區塊（缺 `/MIR` 鏡像段，`$logFile` 路徑也與磁碟檔不同；第 18–24 行 NAS 封存段與磁碟檔一致）、第 26 行散文（只解釋 NAS 封存旗標，沒提 `/MIR` 鏡像步驟）、第 28 行（寫「v1.3.0 起已移除鏡像段」，但磁碟上的 `push-log.ps1` 仍有鏡像段，只是目的地換成 `R:\CloudData`）、第 31–38 行 `pull-scripts.ps1` 區塊、第 41–47 行 `sync-both.ps1` 區塊（磁碟檔多 2 行表頭註解）、第 57–83 行 `register-tasks.ps1` 區塊（磁碟檔多表頭註解、第 69–70 行註解文字不同、缺 `Write-Output "Registered: ..."`）、第 111 行（寫 Push「每 2 分鐘」）、第 125 行（寫 `Keep` 推送到 DropboxRealSync）。第 49–55 行 `_run-hidden.vbs` 區塊與磁碟檔相同。（上述後半段來自 QA 第 1 輪實測，O1 仍要獨立重核。）
- 順帶發現、不在本 Contract 範圍：`CHANGELOG.md` 已有 v1.3.0 條目（`TODO.md` 那條「補 v1.3.0」已過時），但該條目沒寫「`$dst` 改 `R:\CloudData`」。

**project/ 治理判斷（`project-run` 步驟 0.5）**：這是 `work-script/` 底下單一工具的文件維護，`project/repeatable/` 沒有對應的 dropbox-game-bridge 專案目錄，不新建；執行用 Contract 放 `plans/dropbox-game-bridge-readme-align/`。

**修法設計**：
1. 先做 O1：README 全部行逐行對照事實來源，產出「行號 → 相符／過時／無可核對事實」清單。
2. O2 只改 O1 列為 `fix` 的位置：五個「可據此重建」的程式碼區塊（`push-log.ps1`、`pull-scripts.ps1`、`sync-both.ps1`、`_run-hidden.vbs`、`register-tasks.ps1`）改成與磁碟檔逐字相同；散文裡的路徑／頻率改成現況；第 28 行改成不誤導的歷史註記。
3. 不改任何 `.ps1`／`.vbs`／`.lnk`、不改排程、不執行 push／pull、不執行 `register-tasks.ps1`。

**範圍外、本 Contract 不處理**：`CHANGELOG.md`（缺 `R:\CloudData` 路徑變更那一項）、`PURPOSE.md`（寫的是 2026-07-27 的歷史背景）、`TODO.md` 的兩條相關待辦（交付完成後另開一次、經由 `todo-management` skill 處理，不納入本次交付範圍，I-1-6）、README 第 84 行「Priority 7＝低於預設」的說法本身可疑（QA 第 1 輪提出，Task Scheduler 預設 priority 即 7；不在事實來源內，記 out-of-scope `defer`）、禁止在 O2 順手修 `CHANGELOG.md`、`Keep` 內容是否敏感的決策本身。執行中若在這些位置發現問題，記入 Evidence 的 out-of-scope 清單，disposition 填 `defer`。

**執行順序與寫入範圍**：(i) 本 Contract 先**單獨 commit**（pathspec 只含本 `.md`，不撈共用 index 內其他 session 的東西），之後才 commit 任何觸碰 `work-script/dropbox-game-bridge/**` 的內容（I-1-1(b)）；commit／push 需先問使用者；(ii) 只寫入 `work-script/dropbox-game-bridge/README.md` 與 `plans/dropbox-game-bridge-readme-align/**`；(iii) 改動前 README 複本、`git diff`、五個腳本檔與排程輸出的前後雜湊／文字存進 `evidence/`。

## Contract        ← 執行前寫定，之後不得修改

objective: 讓 `work-script/dropbox-game-bridge/README.md` 的路徑、排程頻率與「可據此重建」的程式碼區塊與磁碟上的腳本檔、捷徑及 Task Scheduler 即時設定一致，且不改動 `work-script/dropbox-game-bridge/` 目錄內 README 以外的任何檔案、排程或捷徑。

inherits: `llm-wiki/wiki/game-automation-system.md` 第 113 行與第 320–322 行（`<NAS-DROPBOX-ROOT>\Game\` 為正確路徑、`D:\DropboxRealSync` 是死路）

targets:
  - work-script/dropbox-game-bridge/README.md
  - plans/dropbox-game-bridge-readme-align/**

outcomes:
  - id: O1
    kind: audit
    statement: README.md 的每一行都已對照事實來源核對，所有與現況不符的敘述都已列為 finding 並有 disposition。
    scope: 範圍＝**O1 開始時存下的 README 快照** `evidence/README.before.md`（同時記 sha256 於 `evidence/O1_snapshot_hash.txt`）的全部行，行數以該快照 `wc -l` 計（起草時 README 為 135 行，以快照實測為準）。事實來源共 8 項（計數規則：五個磁碟檔各算 1 項＝5；兩份排程 XML 合算 1 項；wiki 第 113 行算 1 項；四個 `.lnk` 合算 1 項）：`push-log.ps1`、`pull-scripts.ps1`、`sync-both.ps1`、`_run-hidden.vbs`、`register-tasks.ps1`（磁碟檔案）、`Export-ScheduledTask -TaskName GameLogBridge_Push` 與 `GameLogBridge_Pull` 的 XML（含 Repetition Interval）、`llm-wiki/wiki/game-automation-system.md:113`、`.lnk` 捷徑的 TargetPath／Arguments／WorkingDirectory（以唯讀 `WScript.Shell.CreateShortcut` 讀取，工具資料夾 3 個＋桌面 1 個）。
    verification: 全部成立，缺一即 RED。(0) 快照完整性（本機系統層級 `core.autocrlf=true`，工作檔為 CRLF、git blob 為 LF，所以**不得**拿 `git show HEAD:… | sha256sum` 與工作檔直接比 sha256，兩者必不同）：快照必須在任何寫入 README 之前建立，且以下兩條**同時**成立，否則 RED，hash 比對一律在 Git Bash 做（不在 PowerShell 5.1 以管線處理 git 輸出）：(i) `README.before.md` 與 O1 開始當下 live README 的原始位元組 `sha256sum` 相同；(ii) 兩者的 `git hash-object` 都等於 `git rev-parse HEAD:work-script/dropbox-game-bridge/README.md`。兩項的命令與輸出存 `evidence/O1_snapshot_hash.txt`。(1) `evidence/O1_line_audit.md` 對快照的每一行（含空白行）有一列「行號 → 相符／過時或缺漏／無可核對事實 → 對照的事實來源」（「過時或缺漏」＝敘述與現況不符，或現況有而 README 沒寫；磁碟檔有而 README 缺的行，以該區塊 fence 的起訖行為 location 記一個 finding），列數等於快照 `wc -l`；`enumeration` 是 `evidence/O1_line_audit.md`；evidence 的 `checked` 先報行數，另列 sources 計數，分開報 `lines=<快照行數>` 與 `sources=8`，兩個數都必須與實測相符。(2) 每個「過時或缺漏」都有 finding id 與 disposition（fix｜accept｜defer）。(3) 五個程式碼區塊（定位法：各 `###` 標題之後的第一個 fenced code block，對應 `push-log.ps1`／`pull-scripts.ps1`／`sync-both.ps1`／`_run-hidden.vbs`／`register-tasks.ps1`；README 另有兩個不屬此五項的 fence，不納入）與對應磁碟檔的**任何逐行差異一律不得判 accept**（兩邊皆去除 `\r` 與行尾空白、忽略磁碟檔結尾的空白行後逐行比較），差異必須判 fix。(4) 起草時 Background 列出的下列**區段**每一處都必須有至少一行被標為「過時或缺漏」且有 finding 涵蓋，或附上逐字反證說明為何相符（區段內其餘行可如實標相符）：第 4、6、7 行；第 13–25 行；第 26 行；第 28 行；第 31–38 行；第 41–47 行；第 57–83 行；第 111 行；第 125 行。缺任何一處即 RED。(5) `evidence/O1_sources.txt` 逐字存 8 項事實來源在核對當下的內容（腳本檔全文與 sha256、兩份排程 XML、wiki 第 113 行原文、四個捷徑的三個屬性）。(6) 範圍外發現（`CHANGELOG.md`、`PURPOSE.md`、`TODO.md`、第 84 行 Priority 說法等）另列 `evidence/O1_out_of_scope.md`，disposition 一律 `defer`，不列入 O2。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition 為 fix 的每一處都已改成與事實來源一致；除這些位置外，README.md 沒有其他內容變動，且 `work-script/dropbox-game-bridge/` 目錄內除 README.md 外沒有任何檔案、排程設定或捷徑被改動。
    verification: 以下 7 項全部成立，缺一即 RED。(a) 五個程式碼區塊（定位法同 O1(3)）各自的 fenced 內容與對應磁碟檔內容比對（兩邊皆去除 `\r` 與行尾空白、忽略磁碟檔結尾空白行；`sync-both.ps1`、`_run-hidden.vbs` 磁碟檔是純 LF，其餘是 CRLF，所以去除 `\r` 是必要步驟）diff 為空；比對命令與輸出存 `evidence/O2_block_diff.txt`。(b) 枚舉式 grep：`grep -nE 'DropboxRealSync|RealSync|實際同步|分鐘|PT10M|IntervalMinutes' README.md` 的每個命中行都逐行判定並列入 `evidence/O2_grep.md`，判定規則：位於五個已通過 (a) 的 fenced 區塊內者視為磁碟檔原文（含 `push-log.ps1` 註解裡的「2 分鐘」）；區塊外者，凡含 `DropboxRealSync` 或 `RealSync` 必須是明示過去式的歷史註記（同行含 `v1.3.0` 或 `2026-08` 其中任一，且句意是「已移除／舊路徑」而非現在式）；凡提到排程頻率必須與 (c) 一致；`每 2 分鐘`、`每2分鐘`、`兩分鐘` 在區塊外不得出現。(c) README 區塊外描述 Push 與 Pull 排程頻率的每一句，與 `Export-ScheduledTask` XML 的 `<Interval>PT10M</Interval>` 一致（evidence 並列兩者原文）。(d) 路徑集合檢查：README 內所有符合正規表示式 `[A-Z]:[\\][^ "`)]*` 的路徑 token，以及所有以 `<NAS-SMB>\`（兩個反斜線開頭）起頭的 UNC 路徑 token，每一個都出現在 `evidence/O1_sources.txt` 中，或被標為明示歷史註記，清單存 `evidence/O2_paths.md`。(e) 對 O1 每個 fix finding，`evidence/O2_fix_map.md` 貼出「修改後原文 ↔ 對應事實來源行」對照表，且表的列數等於 fix finding 數。(f) `git diff -U0 -- work-script/dropbox-game-bridge/README.md` 的每個 hunk，以**舊側（改前）行號範圍**對照 O1 fix finding 的位置；純插入（舊側長度 0）以錨點行落在或緊鄰某個 fix finding 範圍內判定；相鄰的連續 fix finding 範圍可合併後比對，重寫整個程式碼區塊時 hunk 以該區塊整體範圍（含前後 fence 行）判定，diff 加 `--patience`；逐 hunk 對照存 `evidence/O2_hunk_map.md`。另須通過換行檢查：改後 README 不得有不含 `\r` 的行（原檔全為 CRLF，改前快照已實測 `CRLF=行數`）、不得有 BOM；**換行與 BOM 檢查必須用位元組級命令，禁止用 grep 檢查 CR（Git Bash 的 grep 會先剝掉行尾 CR，實測 README 有 135 個 CR 但 `grep -c` 回傳 0）**：以 `tr -cd '\r' < README.md | wc -c` 必須等於 `wc -l < README.md`，且以 `head -c 3 README.md | od -An -tx1` 的結果不得是 `ef bb bf`，並加驗 `tr -d '\r' < README.md | wc -c` 加上 CR 數必須等於檔案位元組數 `wc -c < README.md`；因 `core.autocrlf=true`，LF-only 的新行在 `git diff`/`git status` 看不出來，所以這組位元組級檢查不能被 git diff 取代；每次 Edit 後立即跑一次，不等最後一起驗；`git diff --numstat` 的異動行數不得等於整檔行數（排除整檔換行改動），輸出存 `evidence/O2_eol.txt`。(g) 執行前後各存一份：`git status --short -- work-script/dropbox-game-bridge`（改後只多出 `README.md` 一項）、五個腳本檔與四個 `.lnk` 的 sha256、兩份 `Export-ScheduledTask` XML 的 sha256（**不含** `Get-ScheduledTaskInfo`，其 LastRunTime／NextRunTime 每 10 分鐘變動）；前後完全相同。存 `evidence/O2_before_after.txt`。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
執行日期 2026-10-14。所有檔案在 `plans/dropbox-game-bridge-readme-align/evidence/`。

### O1（audit）

- checked：`lines=135`，`sources=8`（兩數皆與實測相符）。
- enumeration：`evidence/O1_line_audit.md`（135 列，每行一列）。分類：相符 64、過時或缺漏 22、無可核對事實 49，合計 135。
- (0) 快照完整性：`O1_snapshot_hash.txt`。`README.before.md` 與 live README 的 sha256 相同（`861e0861…15fe`）；兩者與 `HEAD:` blob 的 `git hash-object` 都是 `8bd30751…`。快照在任何寫入 README 之前建立。
- (1)(2) 15 個 finding，各有 disposition：
  - fix（13）：F-01（L4）、F-02（L6）、F-03（L7）、F-05（push-log 區塊）、F-06（L26）、F-07（L28）、F-08（pull 區塊）、F-09（sync-both 區塊）、F-10（register-tasks 區塊起訖）、F-11（L69–70）、F-13（L111）、F-14（L125）、F-15（L130）。
  - defer（2）：F-04（L9 措辭）、F-12（L84 Priority 說法）。
- (3) 五個程式碼區塊對磁碟檔的差異：`O1_block_diff_before.txt`。`_run-hidden.vbs` 空 diff，其餘四個非空，一律判 fix，沒有 accept。
- (4) 強制涵蓋區段：`O1_line_audit.md` 第三節。L47 判相符，反證是 `sync-both.ps1` 的 `& "$toolDir\push-log.ps1"` 後接 `pull-scripts.ps1`（`O1_sources.txt` 逐字）。
- (5) 8 項事實來源逐字：`O1_sources.txt`。
- (6) 範圍外發現：`O1_out_of_scope.md`（OS-1 至 OS-6，全部 defer）。

### O2（fix，audit_ref: O1，covers: all-fix-disposition）

README 135 → 155 行。`git diff --numstat` 為 34 增、14 減，共 48 行異動，不是整檔改動。
- (a) 五個程式碼區塊對磁碟檔全部 diff 為空：`O2_block_diff.txt`。
- (b) grep 共 10 筆命中，逐筆判定，無不合格：`O2_grep.md`。`每 2 分鐘`、`每2分鐘`、`兩分鐘` 在區塊外 0 筆。L38 的 `D:\DropboxRealSync` 是明示「v1.3.0 移除」的歷史註記。
- (c) 區塊外的頻率敘述（L36、L131）與兩份 XML 的 `PT10M` 一致：`O2_grep.md`。
- (d) 路徑 token（QA 執行後審核第 1 輪 D1 之後重做）：以契約 regex（磁碟機路徑與 `<NAS-SMB>\` UNC）對 README 逐行抽取，不修剪，原始輸出貼在 `O2_paths.md`。修改後共 24 個命中（16 個相異 token），MISS 為 0；修改前 16 個命中、5 個 MISS（即 F-01／02／03／05／08／14 修掉的舊路徑）。QA 抓到的缺陷是 L38 的縮寫 `R:\CloudData\...` 不在 sources 內，已改成完整路徑 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，不靠任何放行。
- (e) 修改後原文 ↔ 事實來源對照共 13 列，等於 fix finding 數（13）：`O2_fix_map.md`。
- (f) 18 個 hunk 逐一對應 fix finding（F-01、02、03、05、06、07、08、09、10、11、13、14、15），沒有 hunk 落在舊 L9 或舊 L84：`O2_hunk_map.md`。位元組級換行檢查每個 Edit 步驟後各跑一次，全部 PASS。D1 修正後（步驟 F07b）最終為 CR=155、LF=155、bytes=10983、前 3 位元組不是 BOM、`git diff --numstat` 異動 48 行（34 增 14 減）：`O2_eol.txt`。D1 修正後重跑 (a)(b)(f)(g)：hunk 標頭與修正前完全相同（仍 18 個，只有 L38 那行內文改變）；區塊 diff 五個皆空；grep 仍 10 筆；12 行雜湊前後相同；`O2_fix_map.md`、`O2_hunk_map.md` 的 L38 原文已同步。
- (g) 執行前後的 12 行雜湊（5 腳本、4 個 `.lnk`、lnkcount、2 份 XML）完全相同。`git status` 只多出 README.md 一項：`O2_before_after.txt`。

### 範圍外（defer，未改）

- README 舊 L9（F-04）、舊 L84（F-12）：`O1_out_of_scope.md` OS-4、OS-5。
- `CHANGELOG.md` v1.3.0 缺 `R:\CloudData` 路徑變更（OS-1）、`PURPOSE.md`（OS-2）、`TODO.md:247`／`:255`（OS-3）、README 舊 L135 引用的 memory 檔（OS-6）。
- 本計畫不改 `TODO.md`；完成後另案依 `todo-management` 處理。

### 最終 git 狀態（2026-10-14）

`git status --short -- work-script/dropbox-game-bridge plans/dropbox-game-bridge-readme-align`：
- ` M work-script/dropbox-game-bridge/README.md`
- `?? plans/dropbox-game-bridge-readme-align/`

尚未 commit。依 `## 執行順序與寫入範圍`：commit 前先問使用者；Contract `.md` 單獨一次 commit（pathspec），README 與 evidence 之後再 commit。

### QA 執行後審核紀錄（2026-10-14）

- 第 1 輪：不核准。缺陷 D1＝O2(d) 的 `O2_paths.md` 只列 14 個被修剪過的 token，且 L38 的縮寫 `R:\CloudData\...` 不在來源內。其餘項目（O1 (0)–(6)、O2 (a)(b)(c)(e)(f)(g)、targets 範圍、project/ 判斷）皆獨立重驗通過。
- 重做：L38 改完整路徑；`O2_paths.md` 改貼契約 regex 原始輸出；重跑 (a)(b)(f)(g) 並同步 fix map／hunk map。
- 第 2 輪：核准。QA 獨立重跑契約 regex（24 命中、16 相異 token、MISS 0）、區塊 diff 五個全空、EOL（CR=155、LF=155、bytes=10983、無 BOM）、hunk 18 個、12 行雜湊前後相同、`git status` 只有 README.md；`## Contract` 段與 round 4 核准版逐字相同。
