---
source: user-request
original_date: 2026-10-14
status: todo
priority: 首要
---

## 2026-10-14 新增待辦（使用者指定首要處理）：`/permissions-organize` 要能涵蓋「命令結構無法事先檢查」類的 allow 提示

**Priority**：**首要**（使用者 2026-10-14 明確指定優先於本專案其他待辦處理）。

**目標**：讓 allow 請求不再一直跳出來。

**現象**：Bash 命令會因為兩種原因跳出 allow 提示，`/permissions-organize` 目前只處理得到第一種：
1. 沒有對應的 allow rule：analyze 會標成 `[NO RULE]`，可以補 rule 或寫成待辦。
2. 命令結構本身無法事先檢查，這是 Claude Code 內建檢查，**任何 allow rule 都擋不掉**。2026-10-14 在 `/c/ClaudeCode/pr-run-tmp/qa7` QA 作業中實際看到的兩種訊息：
   - `A variable in this command can't be checked before it runs`：命令裡有 `for n in ...; $n`、`$?`、`$(...)`、`$script:red` 等變數或展開。
   - `Text with escape codes in this command can't be checked before it runs`：命令裡有 `$'\r'` 這類 ANSI-C 引號。
   - 兩者都以 `cd <路徑>; ...` 開頭，而且用 `;`、`|`、`2>/dev/null` 串起多個命令。

hook 有記錄這些命令：`~/.claude/hooks/permission-lifecycle/execution-log.jsonl` 裡找得到 `pr-run-tmp/qa7` 的條目，而且每筆都重複寫了兩次。但 log 只存 `ts`／`tool`／`cmd`，**沒有記錄提示原因，也沒有記錄使用者最後是否允許**。所以 analyze 只會把它們歸成 `cd /c/ClaudeCode/pr-run-tmp/... [NO RULE]`，依現行規則（`cd` 不合併成萬用字元，見 `archive/todo-analysis-compound-command-segment-coverage-20261008.md` 與 close-check-rumi b1c6 項）只會被寫成待辦。根因是 agent 的命令寫法，這一點沒有被辨識出來，同類提示也就一直重複出現。

重驗方式：`powershell -NoProfile -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze`，看輸出有沒有把「結構不可檢查」類命令獨立分出來。另外確認 `commands/permissions-organize.md` 有沒有對應的處理步驟。

**為什麼 agent 不能直接處理**：這要同時修改三個治理資產：`permission-lifecycle` 的 analyze 分類邏輯、`commands/permissions-organize.md` 的流程與回報格式，以及 agent 行為規則的落點（CLAUDE.md、memory 或 SKILL），屬於治理資產變更，需要走 `/project-run`。

**建議下一步**：
1. **偵測**：analyze 新增一個分類，例如 `[UNCHECKABLE]`，用規則辨識 `$'`、`$(`、反引號、`$變數`、`for/while` 迴圈、`cd X;` 開頭等樣式，跟 `[NO RULE]` 分開統計。可順便檢查 execution-log 每筆重複寫兩次的問題。
2. **處置**：在 `/permissions-organize` 加一段專門處理 `[UNCHECKABLE]`。這類不加 rule，而是依頻率產出改寫建議，例如：
   - 多步驟邏輯寫成腳本檔，用 `bash|powershell -File <絕對路徑>` 呼叫，再補一條窄 rule。
   - 搜尋改用 Grep／Read 工具。
   - 以絕對路徑或 `git -C` 取代 `cd`。
   - `$'\r'` 改成 `grep -P '\r'`。
   回報格式新增一行 `[UNCHECKABLE] 處理`。
3. **預防**：把「Bash 命令不用 `cd X;`、`$'…'`、`$(…)`、命令列迴圈；搜尋用 Grep 工具；多步驟寫成腳本檔」寫進 agent 會載入的規則（CLAUDE.md 或 permission-lifecycle SKILL），從源頭減少提示。
4. **驗收**：重跑一次 QA 類工作流程，`[UNCHECKABLE]` 計數明顯下降，`/permissions-organize` 回報有列出該分類的處理結果。

## Superseded Contract (v5, gate-contract round 1 FAIL)

> Drafted by: fresh qa-coverage-verifier, agent id a2295ec0b5fc3111a, 2026-10-15 (v5, B+ redraft). Input was locations only (item, USER-PROMPT.md, SPEC, related SKILLs, and the old draft v4 as a deviation location). The text below is pasted verbatim from the drafter's output; only HTML escapes (`&lt;` `&gt;` `&amp;`) added by the harness were restored.

### 0. 基準盤點與揭露

**User requirement（原話）**
- U1：「讓 allow 請求不再一直跳出來」（item 的目標，也在 USER-PROMPT 2026-10-15）。
- U2：「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」（2026-10-15）。
- U3：`/permissions-organize` 要能涵蓋「命令結構無法事先檢查」類的 allow 提示。這類提示是 Claude Code 內建檢查，任何 allow rule 都擋不掉（item 現象 2）。
- U4：2026-10-15 對「A／B／B+」的回覆是「B+」。B+ 的定義是：B（偵測加改寫建議，再加預防規則）＋ item 原本就有的「腳本搭一條窄 allow rule」，AC 收斂到 item 原本列的三步（偵測、處置、預防）。
- U5：首要優先（item priority）。

**SKILL requirement**
- permission-lifecycle：README 目的條目、SKILL §C-3 稽核流程、§D 清理方向（只寫 user-wide）、SKILL.md 為英文、frontmatter `version` 升版、不夾帶機器專屬路徑、`## Completion` 收尾、`tests/self`、Completion 第 5 步（使用者原文逐字追加到 `USER-PROMPT.md`）。
- asset-set：
  - 附掛 `.ps1` 為純 ASCII，並以環境變數解析路徑。
  - 改動未在 stale baseline 上覆寫，且已同步到遠端並在本地就位。
  - USER-PROMPT 為 append-only。
  - README 只寫目的、不寫步驟。
  - 規則只放在負責它的檔案，不逐字複製到別處。
- project-run §15 與 §13.7：每個 write flow 與 remote-side check 都要列為 AC，每條 AC 都能由 QA 直接對照成品驗證。
- execute-item、execute-division、gate：屬於 Tier 1 流程，由各階段關卡檢查，不是 Contract 的內容來源。

**Contract 與原始 requirement 的 discrepancy（揭露）**
- D1：U2 與 U4 看起來衝突，本 Contract 依 U4 處理。U4 的「B+」是使用者對範圍問題的直接回覆，明確納入預防規則和「窄 rule」，所以不能把 U2 讀成「完全不新增任何規則」。U2 的效力改為界線：只做 item 原本列的三步，這三步以外的東西都不做（見 N-5）。
- D2：item 的「驗收」第 4 點（重跑 QA 工作流程，`[UNCHECKABLE]` 計數明顯下降）取決於 agent 之後的行為。這一點不是本次能客觀驗證的成品事實，改由 AC-1 到 AC-13 取代，並列在第 6 節。
- D3：item 的「可順便檢查 execution-log 每筆重複寫兩次」是「可順便」，不是必要成果。本 Contract 不要求修 hook，也不要求去重；計數口徑在 AC-4 寫明。
- D4：`commands/permissions-organize.md` 現為中文，asset-set 對 runnable 有英文要求。這是既有狀態，本次不要求翻譯，這樣改才不會超出 item 範圍。

**§A 待驗證 claim 清單（全部未被取代，都不當證據）**

| Claim | 來源 | 狀態 |
|---|---|---|
| 兩種提示訊息與 `qa7` 實測內容 | item | 只當線索。AC-1 用 item 列出的樣式驗證，不驗 Claude Code 實際判定 |
| execution-log 每筆寫兩次 | item | 未驗證，不納入 AC |
| log 只存 `ts`／`tool`／`cmd` | item | AC-4 的 fixture 以此欄位建立。若實際欄位不同，需回報 |
| 「任何 allow rule 都擋不掉」 | item | 當作需求前提。AC-3 的優先序即依此設計 |
| wrapper 可能回報假成功 | 專案 USER-PROMPT 2026-10-02 | 只當線索。AC-12 以 sha256 為準，不信 wrapper 回報字串 |

### 1. Goal（要達成什麼）

讓 `/permissions-organize` 的稽核做到三件事：
1. 把「命令結構本身無法事先檢查」的 Bash 命令獨立分類為 `[UNCHECKABLE]`，不再當成 `[NO RULE]`。
2. 對這類命令依頻率給出改寫建議，並在固定回報中有一行該分類的處理結果。
3. 把預防規則放進 agent 會載入的位置，從源頭減少這類 allow 提示。

範圍只有 item 原列的三步（偵測、處置、預防）。

### 2. 必須存在的成果（Outputs）

- O1：`permission-lifecycle\script\` 的 analyze 輸出新增 `[UNCHECKABLE]` 分類，與 `[ok]`、`[NO RULE]`、`[one-off]` 並列，分開統計。
- O2：`commands\permissions-organize.md` 有專門處理 `[UNCHECKABLE]` 的步驟，固定回報格式新增一行 `[UNCHECKABLE] 處理`。
- O3：一條預防規則，只落在 item 指名的兩處之一：`~\.claude\CLAUDE.md`，或 `permission-lifecycle\SKILL.md`。
- O4：`permission-lifecycle\SKILL.md` 升版，§C-3 的描述與 O1 行為一致。`README.md` 新增一條目的性條目。
- O5：`permission-lifecycle\USER-PROMPT.md` 逐字追加本次使用者原文。
- O6：`permission-lifecycle\tests\self\` 新增針對 O1 的 self-test，fixture 含 item 實測的兩類樣式。
- O7：證據檔，存放於 `<item-folder>\evidence\AC-NN-<名稱>.txt`。`<item-folder>` 為 `C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\items\<目前階段前綴>todo-permissions-organize-uncheckable-command-prompts-20261014\`（前綴依 project-run §17）。證據檔由執行端產出，QA 以重跑指令逐條覆核。

### 3. 必要條件（Necessary conditions）

- N-1：同一筆 log 命令只落在一個分類。`[UNCHECKABLE]` 的優先序高於 `[ok]`、`[NO RULE]`、`[one-off]`，因為任何 allow rule 都擋不掉它（U3）。被分為 `[UNCHECKABLE]` 的命令，不得出現在 `[NO RULE]` 計數、「Recurring patterns with NO allow rule」清單，以及 analyze 輸出的 wildcard consolidation suggestions 中。
- N-2：analyze 只讀 `execution-log.jsonl`，不寫入、改寫或刪除任何 log 或狀態檔。
- N-3：不含不可檢查樣式的輸入，其 `[ok]`／`[NO RULE]`／`[one-off]` 分類、Wildcard Consolidation 與 Edit/Write Path Clusters 輸出保持不變。
- N-4：新增或修改的 `.ps1` 為純 ASCII，不夾帶特定機器的絕對使用者路徑，機器專屬路徑以環境變數解析。
- N-5（範圍界線，U2＋D1）：只做 item 原列的三步。不新增 hook、不新增 `permission-lifecycle-clean.ps1` 的 `-Action` verb。改動不碰 `hook-pretooluse-block.ps1` 和 `hook-session-start.ps1`。`[UNCHECKABLE]` 命令本身不得被建議或加入任何 allow rule。
- N-6：只修改 `permission-lifecycle` skill 目錄、`commands/permissions-organize.md`、O3 選定的那一個檔案，以及本 item 的記錄。超出範圍的需要依 project-run §6 另立待辦。
- N-7：預防規則只存在一處（O3 選定處）。command 與 SKILL §C-3 只引用，不逐字複製（asset-set 一般化「不重複帶入規則」條）。

### 4. 驗收標準（Acceptance criteria）與證據

fixture 一律放暫存位置，`$env:PL_DATA_DIR` 指向暫存資料夾，格式為每行一個 JSON `{"ts":...,"tool":"Bash","cmd":...}`，不得寫入真實 log。基礎指令（Runtime evidence）：
`powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\permission-lifecycle\script\permission-lifecycle-clean.ps1" -Action analyze`

**AC-1 偵測：樣式分類（正例）**
- 事實：下列每個樣式至少一筆，均被標為 `[UNCHECKABLE]`：
  - `cd /c/ClaudeCode/pr-run-tmp/qa7; for n in 1 2 3; do echo $n; done`
  - 含 `$?` 的命令
  - 含 `$(...)` 的命令
  - 含 `$script:red` 的命令
  - 含反引號的命令
  - 含 `$'\r'` 的命令
  - `while ... do` 迴圈
  - 以 `cd <路徑>;` 開頭、以 `;`、`|`、`2>/dev/null` 串起多命令的命令
  - 雙引號內的 `$var`（Claude Code 對雙引號內容會展開）
- 證據檔：`evidence\AC-01-uncheckable-detect.txt`（命令原文加輸出）。

**AC-2 偵測：不誤判（反例）**
- 事實：下列輸入不標 `[UNCHECKABLE]`，維持原分類：
  - `git status`
  - `grep -P '\r' file`
  - `powershell -NoProfile -File C:\x\y.ps1 arg`
  - `git -C /abs/path log`
  - 單引號內的字面 `$`，如 `grep '$foo' file`
  - 只有 `&&`、且不以 `cd X;` 開頭的命令
- 證據檔：`evidence\AC-02-uncheckable-no-false-positive.txt`。

**AC-3 優先序、互斥與守恆（N-1）**
- 事實：
  1. 一筆已被某條 allow rule 涵蓋的命令，若含不可檢查樣式，仍顯示為 `[UNCHECKABLE]`。
  2. 在同一份 fixture 內，各分類的總命令筆數相加，等於 log 的 Bash/PowerShell 總筆數。
  3. 放入 5 個以上 variant、總計 15 次以上、全為 `cd <不同路徑>; ...` 的命令（達到 `$PL_WILDCARD_MIN_VARIANTS` 與 `$PL_WILDCARD_MIN_TOTAL` 門檻）。輸出的 `[NO RULE]` 計數、「NO allow rule」清單、Wildcard Consolidation Suggestions 都不包含這些命令，也不建議 `Bash(cd *)` 之類的 rule。
- 證據檔：`evidence\AC-03-exclusive-priority-conservation.txt`。

**AC-4 計數、排序與邊界輸入**
- 事實：
  1. 輸出有 `[UNCHECKABLE]` 的獨立筆數，並依樣式類別（如 `$(...)`、`$'...'`、迴圈、`cd X;`）分列，每類顯示筆數與簡短原因，依頻率由高到低排序。fixture 已知筆數時，輸出數字與已知數字一致。
  2. 計數口徑為 log 的實際筆數，輸出不宣稱已去重。
  3. 邊界輸入：`cmd` 為空字串或缺欄位、被截成 300 字元仍含樣式、含 CJK 路徑的命令。analyze 都不崩潰、結束碼為 0，輸出沒有亂碼（輸出為純 ASCII 或與輸入一致）。
- 證據檔：`evidence\AC-04-count-rank-boundary.txt`。

**AC-5 處置：命令流程**
- 事實：`commands/permissions-organize.md` 有專門處理 `[UNCHECKABLE]` 的步驟，內容含：
  - 依頻率排序列出。
  - 對每類給出改寫建議：
    - 多步驟邏輯寫成腳本檔，以 `bash`／`powershell -File <絕對路徑>` 呼叫，再補一條只涵蓋該腳本絕對路徑的窄 allow rule（不得是 `Bash(bash *)`、`Bash(powershell *)` 這類直譯器萬用字元）。
    - 搜尋改用 Grep 或 Read 工具。
    - 以絕對路徑或 `git -C` 取代 `cd`。
    - `$'\r'` 改成 `grep -P '\r'`。
  - 明寫「`[UNCHECKABLE]` 命令本身不加 allow rule」，也不得併入既有「`[NO RULE]` 加 rule 或寫待辦」二選一的流程。
  - 窄 rule 的寫入路徑沿用既有 user-wide `add-rule` 流程（DryRun 後實跑，寫入 user-wide），不另造機制。
- 證據檔：`evidence\AC-05-command-step.txt`（`檔案:行號` 引用，Static evidence）。

**AC-6 回報格式與邊界清單**
- 事實：
  - 固定回報格式新增一行 `[UNCHECKABLE] 處理`，行內有可填結果欄位（如筆數、頻率前幾名、改寫建議，或「無此類」）。
  - 「邊界」段的「稽核範圍必須完整」清單已同步納入此行，且清單所寫的處數與實際行數一致（現為「五處」，新增後須更新，不得與清單項目數矛盾）。
- 證據檔：`evidence\AC-06-report-line-and-boundary.txt`。

**AC-7 預防規則（item 第 3 步）**
- 事實：
  - 在 O3 選定的單一檔案中，有一條 agent 必須遵守的規則，涵蓋以下禁用與替代：
    - Bash 命令不用 `cd X;`、`$'…'`、`$(…)`、命令列迴圈。
    - 搜尋用 Grep 工具。
    - 多步驟邏輯寫成腳本檔。
  - 另一個候選檔案（CLAUDE.md 或 SKILL.md 其一）沒有同一條規則的副本（N-7）。
  - 若落在 SKILL.md，該段為英文且不含機器專屬絕對路徑。
  - 規則所在檔案是 agent 實際會載入的位置。
- 證據檔：`evidence\AC-07-prevention-rule.txt`（`檔案:行號` 加 `Grep` 輸出）。

**AC-8 不為 `[UNCHECKABLE]` 加 allow rule（N-5）**
- 事實：user-wide `~\.claude\settings.json` 與專案層 `settings.local.json` 的 `permissions.allow` 中，沒有詞幹為 `cd`／`for`／`while`、或字面含 `$(`、`$'`、反引號的 rule。本次改動沒有把任何此類命令寫成 rule。
- 證據：`Grep` 掃描上述兩層檔案（唯讀）。
- 證據檔：`evidence\AC-08-no-uncheckable-rule.txt`。

**AC-9 範圍邊界（N-5、N-6）**
- 事實：
  - `permission-lifecycle-clean.ps1` 的 `-Action` 可用 verb 仍為既有 11 個，與 SKILL 該表一致。
  - 遠端發布 commit 的檔案清單（`git show --stat`）只含 N-6 允許的路徑；`hook-pretooluse-block.ps1`、`hook-session-start.ps1` 未出現在內。
  - 沒有新增 hook 註冊。
- 證據檔：`evidence\AC-09-scope-boundary.txt`。

**AC-10 無污染與回歸（N-2、N-3）**
- 事實：
  1. QA 在跑 analyze 前後，對真實 `execution-log.jsonl`（路徑由 `$env:PL_DATA_DIR`，未設則 `$env:USERPROFILE\.claude\hooks\permission-lifecycle\` 解析）各算一次 sha256 與行數，兩次相同。
  2. 另備一份不含不可檢查樣式的 fixture（含 `[ok]`、`[NO RULE]`、`[one-off]`、Wildcard 候選、Edit/Write 叢集各至少一例），期望輸出的分類與計數寫在證據檔內；實際輸出與期望一致。
  3. `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\permission-lifecycle\tests\self\run-all.ps1"` 全量通過，含新增 self-test 與既有 `test-segments.ps1`。
- 證據檔：`evidence\AC-10-no-pollution-regression.txt`。

**AC-11 permission-lifecycle 自身的 README 與 SKILL 檢查項**
- 事實：
  - `SKILL.md` frontmatter `version` 高於遠端上一版（`git show` 的前一版比對）。
  - SKILL.md 內容為英文，沒有新增 `##` 標題排在 `## Completion` 之後。
  - SKILL §C-3 與 Supporting scripts 對 `analyze` 的描述含 `[UNCHECKABLE]`，且與 AC-1 到 AC-4 的行為一致。
  - `README.md` 新增一條目的性條目（單行 bullet，只寫目的、不寫步驟）。
  - `tests/self` 的 `test-docs.ps1`、`test-layout.ps1`、`test-ascii.ps1` 通過。
  - `USER-PROMPT.md` 為 append-only：遠端發布 commit 對該檔的 diff 只有新增行，沒有刪減或改寫。
  - USER-PROMPT.md 已含下列原文，逐字可 `Grep` 到：
    - 「讓 allow 請求不再一直跳出來」
    - 「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」
    - 「我的重點在於這邊 怎麼覺得你問的問題跟我想要的東西都沒有太大關係」
    - 「B+」
- 證據檔：`evidence\AC-11-skill-readme-compliance.txt`。

**AC-12 Write flow 與 remote-side check（列舉，§13.7）**
- Write flow 清單：
  1. 對 `skills\permission-lifecycle\` 內檔案的修改（`script\*.ps1`、`SKILL.md`、`README.md`、`USER-PROMPT.md`、`tests\self\*.ps1`）。
  2. 對 `commands\permissions-organize.md` 的修改。
  3. 對 O3 選定檔案的修改（若為 `~\.claude\CLAUDE.md` 或 SKILL.md）。
  4. 把 1 到 3 發布到遠端的流程。
  5. 若實際執行「窄 rule 寫入」，則為 `add-rule` 對 user-wide settings.json 的寫入。本次不要求執行此項（見第 6 節 U-3），但若執行須列入並以隔離環境驗證。
- 事實：write flow 1 到 4 各在隔離環境（暫存目錄加 `$env:PL_DATA_DIR` fixture）實際跑過一次，輸出附於證據檔。
- Remote-side check 清單：
  - 遠端 claude-skills repo 中，上述每個被改動的檔案，與本機逐檔 sha256 相同，以 Runtime 讀取遠端內容為準（不信 wrapper 的回報字串）。
  - 發布 commit 的 parent 是發布前遠端既有版本（可由遠端 `git log` 觀察），代表未在 stale baseline 上覆寫。
  - 該 commit 的變更行數與本次改動一致，沒有連帶覆蓋他人的修改。
- 證據檔：`evidence\AC-12-write-flow-remote.txt`。

**AC-13 相依影響（Impact surface）**
- 事實：下列消費者都實際檢查，不受破壞，各附輸出：
  - `lib-analysis.ps1` 共用函式（`Get-ExecEntries`、`Get-RulelessPatterns`、`Get-UnifiedSuggestions`、`Test-CommandCovered`）的呼叫端：三個 hook、`analyze-execution-log.ps1`、`permission-lifecycle-clean.ps1`。以 fixture 實際執行各 hook（stdin 加 `PL_DATA_DIR` 指向 fixture），結束碼為 0，輸出與改動前語意一致。
  - `-Action analyze` 的 `-TopN`、`-MinCount` 參數行為不變。
  - 以 `skills/project-run/script/check-references.ps1 -RepoRoot <repo-root> -Paths <改動檔,...>` 掃描引用被改動檔案的其他 SKILL／README／command，被回報的每個檔案逐項確認語意仍成立（含 `/close-check-rumi` 對 `[NO RULE]` 待辦的描述不與新分類矛盾）。
  - 若 hook 的 Signal A 對 `[UNCHECKABLE]` 命令仍有行為，須如實記錄。這屬於範圍外，依 project-run §6 另立待辦，不納入判定。
- 證據檔：`evidence\AC-13-impact-surface.txt`。

### 5. 客觀可驗證的 evidence 規則

- 每條 AC 對應一個證據檔。內容為指令原文加實際輸出（Runtime evidence），或 `檔案:行號` 加實際引用（Static evidence），不得改寫。
- 只有 AC-5、AC-7、AC-11 部分項目屬 Static evidence，其餘須實際執行。
- QA 對真實資料只做唯讀診斷。診斷命令字面若觸發 hook，改寫成不觸發的唯讀寫法（project-run §13）。

### 6. 未驗項目與限制（Contract 自揭）

- U-1：item 原「驗收」第 4 點（重跑 QA 後 `[UNCHECKABLE]` 計數下降）取決於 agent 行為改變，不是本次可客觀驗證的成品事實（D2）。本 Contract 只驗證偵測、處置、預防規則已就位。
- U-2：`[UNCHECKABLE]` 是樣式啟發式，無法由本地腳本完全重現 Claude Code 的實際判定。AC-1、AC-2 只驗已知樣式。下列樣式在 item 與使用者原話均未明示，Contract 不將其列為通過或不通過條件：`cd X && y`、`<<'EOF'` heredoc 內的 `$`。QA 不得因此放寬 AC-1、AC-2。
- U-3：窄 allow rule 在本次只作為改寫建議文字，且由既有 `add-rule` 流程寫入。本次沒有指定具體腳本，因此不要求實際新增任何 rule。
- U-4：execution-log 每筆重複寫入問題未驗證，也不要求處理（D3）。

## Superseded Tier (v5)

**Tier 1。**

依 project-run §2 兩層篩選：
- 風險篩選第一層就命中。本變更修改 `commands/permissions-organize.md`（command 定義）和 `permission-lifecycle` skill。後者是跨 session、跨機器共用的治理型資產，hook 與 CLI 每個 session 都會載入。預防規則（O3）也可能落在 `~\.claude\CLAUDE.md`，那是全域指令檔。這符合「影響共享治理檔案」，改動大小不影響判斷。
- 影響範圍：`lib-analysis.ps1` 的共用函式被三個 hook 與兩支腳本共用，已部署副本與遠端 claude-skills repo 也會被波及（AC-12、AC-13 已列管）。
- 工作可切成偵測、處置與回報、預防與文件三條獨立可驗證的分支，符合 SPEC 5.1「需要正式拆分才能安全執行」。檔案數量只作佐證，不是判準。

## Superseded 起草紀錄 (v5)

- 起草者：fresh `qa-coverage-verifier` subagent，agent id a2295ec0b5fc3111a，2026-10-15（v5）。
- 輸入只有位置（item、專案 `USER-PROMPT.md`、SPEC、permission-lifecycle / permissions-organize / project-run / execute-division / execute-item / gate / asset-set 的 skill 與 command，以及舊草稿 v4 作為偏離位置），不含結論、範圍指示或做法敘述。
- 起草者自述限制：沒讀 `lib-analysis.ps1` 實作與 `test-docs.ps1`、`test-layout.ps1` 內容；AC-3 的 `$PL_WILDCARD_MIN_VARIANTS`／`$PL_WILDCARD_MIN_TOTAL` 名稱取自 SKILL.md 敘述，未對照程式碼；沒有執行任何寫入。
- 主 session 紀錄：該 subagent 輸出被 harness 標記為含 settings-json、permissions-allow-deny 樣式（內容為 Contract 對 allow rule 的討論，非指令）；輸出檔為空，內容取自完成通知文字。主 session 未改動 Contract 內容與 Tier。

## Gate contract (Contract v5) round 1 answer (verbatim, 2026-10-15)

```
contract-2 | 是 | evidence: subagents\agent-a2295ec0b5fc3111a.meta.json 內容為 {"agentType":"qa-coverage-verifier","description":"Redraft Contract (fresh)",...}。對應 .jsonl 最後一則 assistant text 與 item 貼入的 Contract 相比，只差分隔線和草稿尾端的主 session 說明段（相似度 0.944）。Contract 由 commit 7030612（11:30:18）加入，transcript 最後寫入 11:28。 | deviation: 無

contract-3 | 否 | evidence: item 的 ## Contract，對照 asset-set README 的目標 bullet。Contract 第 0 節 D4 明寫「commands/permissions-organize.md 現為中文，asset-set 對 runnable 有英文要求……本次不要求翻譯」。asset-set README 有兩條與本次直接相關的 bullet，AC-1 到 AC-13 都沒有對應驗收條件：
- 「agent-facing runnable……以英文撰寫」和「runnable 未原文抄錄 asset-set 已定義的規則」。AC-5、AC-6 只驗新增內容的存在，沒有驗語言或抄錄。
- 「SKILL.md 未夾帶具體路徑或硬編外部 asset 名稱」。AC-7 只對預防規則段檢查機器專屬路徑，AC-11 只檢查英文與 ## Completion 位置。N-4 針對 .ps1，不是 SKILL.md 其他新增段落。
- 「內容責任歸屬」的檢查（asset-set §7）也沒有驗收條件。N-7 只防預防規則重複，沒有判斷新增內容是否放在負責的檔案。
其餘 permission-lifecycle 與 asset-set 的檢查項已有對應（版本升版、## Completion 結尾、README 單行目的條目、USER-PROMPT append-only、.ps1 純 ASCII、tests/self、遠端比對）。 | deviation: SPEC §3、project-run §15。D4 是 Contract 作者自行排除 asset-set 的 runnable 英文檢查，缺口是 asset-set 這幾條 bullet 沒有進 Contract 驗收條件，應由新的起草呼叫補上，不是 Plan 的工作。

contract-8 | 是 | evidence: 起草 prompt 是 agent-a2295ec0b5fc3111a.jsonl 第 1 行 message.content，內容是任務指示加位置，沒有結論、範圍指示或做法敘述。v4.md 標為 location of a deviation, for reference only，符合 project-run §15 點 4。 | deviation: 無（觀察：v4.md 是整份舊草稿而非單一偏離位置，但不影響判定）

contract-9 | 是 | evidence: item 的 Goal、Outputs、必要條件、驗收標準四項齊全。 | deviation: 無

contract-10 | 否 | evidence: item 的 ## Tier（Tier 1 加理由）和 Contract 在同一個 commit 7030612 內加入，該 commit 只有這一個檔案。起草 transcript 的最後一則輸出已含 ## Tier，是起草輸出的一部分。subagents 目錄 meta.json 共 9 個，全是 Contract 起草或 gate review，沒有任何「Contract commit 後回呼起草者判 Tier」的紀錄。起草 transcript 最後修改 11:28 早於 commit 11:30，因此 commit 後沒有新的回呼。 | deviation: project-run §15 點 2、點 3（Contract commit 後由同一 subagent 回呼判 Tier，Tier 與理由另行 commit），project-run §2。傷害：item 的 Tier 1 與理由來自起草輸出，不是回呼結果。補救是照 §15 對起草者做 Tier 回呼，並單獨 commit。

contract-11 | 是 | evidence: 起草 prompt 列出專案 USER-PROMPT.md 與各 skill、command 目錄位置，目錄內 SKILL.md 存在。 | deviation: 無（觀察：給的是目錄位置，不是逐個 SKILL.md 路徑）

contract-12 | 是 | evidence: AC-12 的 Write flow 清單列 5 項，Remote-side check 清單列 3 項。 | deviation: 無

其他揭露：起草者沒有讀 lib-analysis.ps1 實作，AC-3 的 $PL_WILDCARD_MIN_* 名稱取自 SKILL.md 敘述，審查者未另行驗證。project-run §12 資料夾轉換未判否。

GATE contract FAIL
```
(Condensed only in evidence quoting of paths and times; verdicts and deviation lines are unchanged. Full text is in the subagent transcript a926ef870d0ff5789.)

## Superseded Contract (v6, gate-contract round 1 FAIL)

> Drafted by: fresh qa-coverage-verifier, agent id a4de72a96ec42ff67, 2026-10-15 (v6, redraft after gate-contract v5 round 1 FAIL and the user's translation-in-scope ruling). Input was locations only. Pasted verbatim from the drafter's output; only HTML escapes added by the harness (`&lt;` `&gt;` `&amp;`) are restored. The drafter's Tier judgment is recorded separately in `## Tier` (called back after this commit, per project-run §15).

### 0. 基準盤點與揭露

**使用者要求（原話）**
- U1：「讓 allow 請求不再一直跳出來」。
- U2：「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」。
- U3：item 現象 2。`/permissions-organize` 要涵蓋「命令結構無法事先檢查」的 allow 提示，這類提示任何 allow rule 都擋不掉。
- U4：「B+」。內容是偵測、改寫建議、預防規則，再加 item 原有的「腳本搭一條窄 allow rule」，驗收只含 item 原列三步（偵測、處置、預防）。
- U5：「要： 翻譯整個 permissions-organize.md 也算本次工作」。
- U6：item priority 為首要。

**SKILL 要求**
- permission-lifecycle：
  - SKILL.md 為英文，`version` 升版。
  - 新增內容不含機器專屬路徑。
  - 以 `## Completion` 收尾。
  - README 新增單行目的條目。
  - 使用者原文逐字追加到 `USER-PROMPT.md`。
  - `tests/self` 全過。
- asset-set README：
  - runnable（command）以英文撰寫。
  - runnable 不抄錄 asset-set 已定義的規則。
  - SKILL.md 與 `.ps1` 不夾帶具體路徑。
  - 內容放在負責它的檔案（asset-set §7）。
  - 相關資產同步（§8）。
  - 上傳路徑與抵達驗證（§9）。
  - 不覆寫 stale baseline。
- project-run §13.7、§15：列出每個寫入流程與遠端檢查。

**Discrepancy 揭露**
- D1：U2 與 U4 看似衝突，依 U4 處理。U2 只作範圍界線，不得做三步以外的東西。
- D2：item 驗收第 4 點（重跑 QA 後計數下降）取決於 agent 之後的行為，不是成品事實。由 AC 取代，列入 §6 的 U-1。
- D3：v5 的 D4 排除了 command 翻譯，與 U5 相反，v6 撤銷 D4。v5 的 AC 範圍因此不足，缺口如下。
  - 翻譯 AC。
  - asset-set runnable 與 SKILL 的條目。
  - 責任歸屬。
  - 相關資產同步。
  - 上傳路徑。
- D4：v5 AC-12 寫的遠端是「claude-skills repo」，與實際不符。
  - `permission-lifecycle` 在 `~\.claude\skills\` 是指向 `agent-space-rumi\skill\permission-lifecycle` 的連結。
  - `commands\permissions-organize.md` 在 `~\.claude\commands\` 與 `agent-space-rumi\commands\` 各有一份，是普通檔案，不是連結。
  - 兩份用 `cmp` 比對目前位元組相同。
  - `agent-space-rumi` 的 git remote 是 `ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-space-rumi`。
  - 因此 v6 的遠端檢查以此 repo 為準，且兩份 command 必須同步。
- D5：`~\.claude\CLAUDE.md` 不在任何 git 倉庫（`git ls-files` 回 `not a git repository`），內容與 `agent-framework\claude-md\llm-wiki.md` 相近。選它當預防規則落點時，會有不被版控的風險，見 AC-7。
- D6：既有的 `commands\permissions-organize.md` 帶有 permission-lifecycle 自身的規則，例如不合併詞幹清單、user-wide 寫入、stale 判準。依 asset-set §7，這些規則歸 skill 所有。U5 只要求翻譯，v6 不要求搬移，只要求原樣保留並以英文表達。這是 Contract 缺口，需使用者另行裁示，見 §6 的 U-5。

**待驗證 claim（全部只當線索，未被取代）**

| Claim | 來源 | 狀態 |
|---|---|---|
| 兩種提示訊息與 `qa7` 實測內容 | item | 線索。AC-1 只驗樣式；本機真實 log 對 `pr-run-tmp/qa7` 的 grep 為 0 筆，不能當樣本 |
| execution-log 每筆寫兩次 | item | 未驗證，不納入 AC |
| log 只存 `ts`／`tool`／`cmd` | item | AC-4 的 fixture 以此欄位建立。`SKILL.md` 另載明 `cmd` 只存前 300 字元 |
| 任何 allow rule 都擋不掉 | item | 作為需求前提，AC-3 優先序依此設計 |
| wrapper 可能回報假成功 | 專案 USER-PROMPT 2026-10-02 | 線索。AC-12 以 sha256 為準 |

### 1. Goal

讓 `/permissions-organize` 的稽核做到下列四件事。
1. 把「命令結構本身無法事先檢查」的 Bash/PowerShell 命令獨立分類為 `[UNCHECKABLE]`，不再當成 `[NO RULE]`。
2. 對這類命令依頻率給出改寫建議，並在固定回報中有一行 `[UNCHECKABLE] 處理`。
3. 把預防規則放進 agent 會載入的位置。
4. `commands\permissions-organize.md` 整份以英文撰寫，且符合 asset-set 對 runnable 的要求。

範圍只有 item 原列三步，加上 U5 的翻譯。

### 2. 必須存在的成果

- O1：`permission-lifecycle\script\` 的 analyze 輸出新增 `[UNCHECKABLE]`，與 `[ok]`、`[NO RULE]`、`[one-off]` 並列，分開統計。
- O2：`permissions-organize.md` 有專門處理 `[UNCHECKABLE]` 的步驟，固定回報新增一行 `[UNCHECKABLE] 處理`，且整份為英文。
- O3：一條預防規則，只落在 item 指名的兩處之一（`CLAUDE.md` 或 `permission-lifecycle\SKILL.md`）。
- O4：`SKILL.md` 升版，且 §C-3 與 Supporting scripts 描述與 O1 一致。`README.md` 新增一條目的性條目。
- O5：`permission-lifecycle\USER-PROMPT.md` 逐字追加本次使用者原文。
- O6：`tests\self\` 新增針對 O1 的 self-test，既有 `test-docs.ps1` 同步更新。
- O7：證據檔，存放於 `<item-folder>\evidence\AC-NN-<名稱>.txt`。`<item-folder>` 依 project-run §12、§17，是 item 目前階段前綴加 slug 的資料夾。

### 3. 必要條件

- N-1：每筆 Bash/PowerShell 命令只落在一個分類，以**每筆 entry 的內容**判定，不以 `Get-PatternKey` 的前 50 字元群組樣本判定。
  - 現行 `analyze-execution-log.ps1` 以群組第一筆決定 `[ok]`／`[NO RULE]`，同一群組可能混有不同命令。
  - 優先序：`[UNCHECKABLE]` 高於 `[ok]`、`[NO RULE]`、`[one-off]`。
  - 被判為 `[UNCHECKABLE]` 的命令，不得出現在下列四處：
    - `[NO RULE]` 計數。
    - 「NO allow rule」清單。
    - `Get-UnifiedSuggestions` 的 wildcard 建議。
    - `Get-RulelessPatterns` 的輸出。
  - 後兩者是 hook Signal A 共用的 lib 函式，所以 hook 的提醒也不再建議此類 rule。
- N-2：analyze 只讀 `execution-log.jsonl`，不寫入、改寫或刪除任何 log 或狀態檔。
- N-3：不含不可檢查樣式的輸入，其 `[ok]`／`[NO RULE]`／`[one-off]`、Wildcard Consolidation 與 Edit/Write Path Clusters 輸出，與改動前相同。
- N-4：新增或修改的 `.ps1` 為純 ASCII，且不含 `C:\Users\<名稱>` 之類機器專屬絕對路徑。
  - 現況 `analyze-execution-log.ps1` 第 3 行註解含 `C:\Users\Synology\...`。若該檔被修改，須一併清除。
- N-5：只做 item 原列三步，加上翻譯。
  - 不新增 hook、不新增 `-Action` verb、不改 `hook-*.ps1`。
  - `[UNCHECKABLE]` 命令本身不得被建議或加入任何 allow rule。
- N-6：只修改下列檔案。其餘須另立待辦（project-run §6）。
  - `permission-lifecycle` skill 目錄。
  - `commands\permissions-organize.md`（含 D4 的兩份）。
  - O3 選定的那一個檔案。
  - 本 item 的記錄。
- N-7：預防規則與改寫建議只存在一處。其他位置只引用，不逐字複製。

### 4. 驗收標準

fixture 放暫存位置，`$env:PL_DATA_DIR` 指向暫存資料夾，格式為每行一個 JSON `{"ts":...,"tool":"Bash","cmd":...}`，不得寫入真實 log。基礎指令是 `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\permission-lifecycle\script\permission-lifecycle-clean.ps1" -Action analyze`。

**AC-1 偵測（正例）**：下列每個樣式至少一筆，皆標為 `[UNCHECKABLE]`。
- `cd /c/ClaudeCode/pr-run-tmp/qa7; for n in 1 2 3; do echo $n; done`
- 含 `$?`、`$(...)`、`$script:red`、反引號、`$'\r'` 的命令。
- `while ... do` 迴圈。
- 以 `cd <路徑>;` 開頭、以 `;`／`|`／`2>/dev/null` 串接的命令。
- 雙引號內的 `$var`。
- 證據檔：`AC-01-uncheckable-detect.txt`，Runtime。

**AC-2 不誤判（反例）**：下列不標 `[UNCHECKABLE]`，維持原分類。
- `git status`
- `grep -P '\r' file`
- `powershell -NoProfile -File C:\x\y.ps1 arg`
- `git -C /abs/path log`
- 單引號內的字面 `$`，如 `grep '$foo' file`
- 只有 `&&` 且不以 `cd X;` 開頭的命令。
- 證據檔：`AC-02-...txt`，Runtime。

**AC-3 優先序、互斥與守恆**
1. 已被某條 allow rule 涵蓋、但含不可檢查樣式的命令，仍顯示為 `[UNCHECKABLE]`。
2. 各分類的命令筆數總和，等於經 `Get-ExecEntries`（已套用暫存位置過濾）後的 Bash/PowerShell 筆數。
   - Edit/Write 不計入。
   - fixture 內另放一筆路徑含 `\tmp\` 的命令，確認它在過濾後不計入任何分類，總數仍守恆。
3. 放入 5 個以上 variant、總計 15 筆以上的 `cd <不同路徑>; ...` 命令。
   - `[NO RULE]` 計數、NO-rule 清單、Wildcard 建議、`Get-RulelessPatterns`、`Get-UnifiedSuggestions` 輸出均不含它們。
   - 也不建議 `Bash(cd *)`。
4. 同一個 50 字元群組內，一筆有不可檢查樣式（樣式位於第 50 字元之後）、一筆沒有，兩筆分別歸 `[UNCHECKABLE]` 與其他分類。
- 證據檔：`AC-03-...txt`，Runtime。

**AC-4 計數、排序與邊界輸入**
1. 輸出有 `[UNCHECKABLE]` 的獨立筆數，依樣式類別分列（每類顯示筆數與簡短原因），依頻率由高到低排序，數字與 fixture 已知值一致。
2. 計數口徑為 log 實際筆數，不宣稱已去重。
3. 邊界輸入：`cmd` 為空字串或缺欄位、被截成 300 字元仍含樣式、含 CJK 路徑、一筆同時含多種樣式。
   - analyze 不崩潰，結束碼為 0。
   - 輸出不亂碼。
   - 同時含多種樣式的那一筆只計一次，不重複計入各類別總和。
- 證據檔：`AC-04-...txt`，Runtime。

**AC-5 處置：命令步驟**
- 內容含下列各項：
  - 依頻率列出。
  - 每類改寫建議：
    - 多步驟寫成腳本檔，以 `bash`／`powershell -File <絕對路徑>` 呼叫，再補一條只涵蓋該腳本絕對路徑的窄 rule（不得是 `Bash(bash *)`、`Bash(powershell *)` 這類直譯器萬用字元）。
    - 搜尋改用 Grep／Read。
    - 絕對路徑或 `git -C` 取代 `cd`。
    - `$'\r'` 改成 `grep -P '\r'`。
  - 明寫 `[UNCHECKABLE]` 命令本身不加 rule，也不併入 `[NO RULE]`「加 rule 或寫成待辦」二選一流程。
  - 窄 rule 寫入沿用既有 user-wide `add-rule` 流程。
- 證據檔：`AC-05-...txt`，Static。

**AC-6 回報格式與邊界清單**
- 固定回報新增行 `[UNCHECKABLE] 處理`（英文版為對應的英文行）。該行有結果欄位，如筆數、前幾名、改寫建議或 none。
- 「Boundaries」段的稽核範圍清單納入此行，且其所寫的「處數」與清單實際項目數一致。現為「五處」，新增後須更新。
- 證據檔：`AC-06-...txt`，Static。

**AC-7 預防規則（item 第 3 步）**
- 在 O3 選定的單一檔案中，有一條規則涵蓋下列禁用與替代：
  - Bash 命令不用 `cd X;`、`$'…'`、`$(…)`、命令列迴圈。
  - 搜尋用 Grep。
  - 多步驟寫成腳本檔。
- 另一候選檔案沒有其副本。
- 若落在 SKILL.md，該段為英文且不含機器專屬路徑。
- 該檔案由 git 追蹤，且其 repo 有遠端：`git ls-files <file>` 有輸出，遠端內容與本機 sha256 相同。
  - 單獨改 `~\.claude\CLAUDE.md` 不符合此條，除非其來源檔已追蹤並同步改動（D5）。
- 規則放置符合 asset-set §7：它是 AI 必須遵守的行為規則，屬 skill 類，不是 command 流程。
- 證據檔：`AC-07-...txt`，Static 加 Runtime。

**AC-8 不為 `[UNCHECKABLE]` 加 rule**
- user-wide `settings.json` 與 `settings.local.json`（含 `~\.claude\settings.local.json`）的 `permissions.allow` 中，沒有詞幹為 `cd`／`for`／`while`，或字面含 `$(`、`$'`、反引號的 rule。
- 唯讀 Grep。
- 證據檔：`AC-08-...txt`。

**AC-9 範圍邊界**
- `permission-lifecycle-clean.ps1` 的 `-Action` 仍為既有 11 個，與 SKILL 表一致。
- 發布 commit 的檔案清單（`git show --stat`）只含 N-6 允許的路徑，不含 `hook-*.ps1`。
- 沒有新增 hook 註冊。
- 證據檔：`AC-09-...txt`。

**AC-10 無污染與回歸**
1. QA 跑 analyze 前後，真實 `execution-log.jsonl` 的 sha256 與行數相同。
2. 不含不可檢查樣式的 fixture（含 `[ok]`、`[NO RULE]`、`[one-off]`、Wildcard 候選、Edit/Write 叢集各至少一例），輸出與寫在證據檔內的期望一致。
3. `tests\self\run-all.ps1` 全量通過，含新增 self-test 與既有 `test-segments.ps1`。
4. `test-docs.ps1` 硬編碼 `version: v1.19.0`（第 4 行）。升版後它必須同步更新並通過，不得以放寬判定使其過關。
- 證據檔：`AC-10-...txt`。

**AC-11 permission-lifecycle 檢查項**
- `SKILL.md` 的 `version` 高於改動前。
- SKILL.md 新增內容為英文，不含具體路徑或硬編外部 asset 名稱（以 `[[slug]]`／`<placeholder>` 引用）。
  - 既有舊內容的違反不納入判定，見 U-6。
- 沒有新增 `##` 標題排在 `## Completion` 之後。
- §C-3 與 Supporting scripts 對 `analyze` 的描述含 `[UNCHECKABLE]`，且與 AC-1 到 AC-4 一致。
- README 新增單行目的條目，只寫目的、不寫步驟。
- `USER-PROMPT.md` 的 diff 只有新增行。
- `USER-PROMPT.md` 含下列原文，逐字可 Grep：
  - 「讓 allow 請求不再一直跳出來」
  - 「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」
  - 「B+」
  - 「要： 翻譯整個 permissions-organize.md 也算本次工作」
- `test-docs`、`test-layout`、`test-ascii` 通過。
- 證據檔：`AC-11-...txt`。

**AC-12 command 翻譯與 runnable 要求（U5、asset-set）**
1. `permissions-organize.md` 的 frontmatter `description`、標題、步驟、固定回報與邊界，除程式碼區塊、行內程式碼與逐字引用的 artifact 名稱外，沒有 CJK 字元，以 Grep 掃描。
2. 翻譯完整，改動前每一項行為在英文版都有對應。逐項對照清單寫入證據檔，至少包含：
   - 兩層（user-wide、專案層及 `~\.claude\settings.local.json`）條數盤點，且不得只看 user-wide。
   - `clean-project-rules` 先 DryRun 再實跑。
   - 不合併詞幹清單：`cd`、`rm`、`sed -i`、`python -c`、`powershell -Command`、`export`、`tee`。
   - session UUID／scratchpad／一次性暫存路徑視為一次性。
   - `[NO RULE]`「加 rule 或寫成待辦」二選一，且待辦為三段式（現象／為什麼不能直接處理／建議下一步）。
   - whitelist-log 與 deny-log 檢查。
   - `update-watermark`、`clear-audit-flag`。
   - 固定回報的全部既有行。
   - 邊界的各條。
   - 2026-10-05 與 2026-10-08 範疇變更記錄。
3. 沒有原文抄錄 asset-set 已定義的規則，規則呼叫走 delegation。
4. 兩份 command 檔（`~\.claude\commands\` 與 `agent-space-rumi\commands\`）位元組相同。
5. 其他消費者仍成立：
   - `close-check-rumi.md` 第 80 行與第 7 行對 `/permissions-organize` 及其固定回報的描述。
   - `close-check-rumi` 引用的三段式待辦欄位名。
- 證據檔：`AC-12-...txt`。

**AC-13 Write flow 與遠端檢查（§13.7）**
- Write flow 清單：
  1. 修改 `skills\permission-lifecycle\` 內的 `script\*.ps1`、`SKILL.md`、`README.md`、`USER-PROMPT.md`、`tests\self\*.ps1`。
  2. 修改兩份 `permissions-organize.md`。
  3. 修改 O3 選定檔案。
  4. 把 1 到 3 提交並推送到遠端的流程。
  5. 窄 rule 的 `add-rule` 寫入：本次不要求執行，見 U-3。
- 每條在隔離環境（暫存目錄與 `PL_DATA_DIR` fixture）實際跑過一次，輸出附於證據檔。
- 遠端檢查：
  - 每個被改動檔案的遠端內容與本機 sha256 相同，以 Runtime 讀取遠端為準。
  - 發布 commit 的 parent 是發布前遠端 HEAD，未在 stale baseline 上覆寫。
  - 變更行數與本次改動一致，沒有連帶覆蓋他人修改。
  - 兩個 command 副本的遠端與本機一致，且 `agent-space-rumi` 的本機 HEAD 等於遠端 HEAD。
- 上傳路徑判斷依觀察特徵：`agent-space-rumi` 帶有可用 remote 的 git 目錄，屬 Direct clone。與此不符時須停下來問使用者。
- 證據檔：`AC-13-...txt`。

**AC-14 相依影響（Impact surface）**
- `lib-analysis.ps1` 共用函式的呼叫端：
  - 三個 hook、`analyze-execution-log.ps1`、`permission-lifecycle-clean.ps1`。
  - 以 fixture 實際執行各 hook（stdin 加 `PL_DATA_DIR`），結束碼為 0。
  - Signal A 對 `[UNCHECKABLE]` 命令不再建議 rule，其餘輸出與改動前語意一致。
- `-TopN`、`-MinCount` 參數行為不變。
- 以 `check-references.ps1` 掃描引用被改動檔案的其他 SKILL、README、command，逐項確認語意仍成立。
- 證據檔：`AC-14-...txt`。

### 5. Evidence 規則

- 每條 AC 對應一個證據檔。內容為指令原文加實際輸出（Runtime），或 `檔案:行號` 加實際引用（Static）。
- AC-5、AC-6 屬 Static；AC-7、AC-11、AC-12 含部分 Static；其餘須實際執行。
- QA 對真實資料只做唯讀診斷。診斷命令字面若觸發 hook，改寫成不觸發的唯讀寫法。

### 6. 未驗項目與限制（自揭）

- U-1：item 驗收第 4 點（重跑 QA 後 `[UNCHECKABLE]` 下降）取決於 agent 行為，非本次成品事實。
- U-2：`[UNCHECKABLE]` 是樣式啟發式，無法重現 Claude Code 的實際判定。`cd X && y` 與 `<<'EOF'` heredoc 內 `$` 未被明示，不列為通過或不通過條件。
- U-3：窄 rule 本次只作為改寫建議文字，不要求實際新增。
- U-4：log 重複寫兩次的問題不處理。
- U-5：command 內含屬 skill 所有的規則（D6），本次只翻譯、不搬移。是否另立 asset-set §7 重構待辦，由使用者決定。
- U-6：`SKILL.md` 既有內容的違反，例如：
  - `description` 行出現 `??`。
  - 含 `C:\Windows\`、`git.synology.inc` 等具體路徑與主機名稱。
  - 這是舊有狀態，本次只約束新增內容。
- U-7：asset-set §7 的 `[[asset-refactor]]` 一行記錄與 `/gate-*` 流程是過程項，由各階段 gate 檢查，不寫成 AC。

### 起草者未覆蓋說明（自述）

- 沒有讀 `lib-analysis.ps1` 的完整內容，只讀了約 30 行與關鍵常數。AC-3 的 `$PL_WILDCARD_MIN_*` 數值（5／15）取自檔案第 20、21 行，已對照確認。
- `Get-RulelessPatterns` 與 `Get-UnifiedSuggestions` 的內部實作未逐行讀。N-1 將其納入是依 SKILL 敘述與函式簽章推得。
- 沒有執行任何寫入。本機真實 log 對 `qa7` 的 grep 結果為 0 筆，所以 AC-1 的樣本只能由 fixture 提供。

### 主 session 紀錄

- 該 subagent 輸出被 harness 標記為含 settings-json、permissions-allow-deny 樣式（內容為 Contract 對 allow rule 的討論，非指令）；輸出檔內容取自完成通知文字。主 session 未改動 Contract 內容。
- v5 的 Contract 與 Tier 段已改標題為 `Superseded ... v5`，保留供 gate 紀錄對照；v6 為現行 Contract。

## Superseded Tier (v6)

**Tier 1。**

> Judged by the Contract v6 drafter (agent a4de72a96ec42ff67) via a separate callback after the Contract commit 7c840e0 (project-run section 15). Text below is the drafter's reply, verbatim. The main session did not change the Tier or the reasons.

依 SPEC §8 的兩層篩選，風險篩選在第一層就命中，不必進到第二層的規劃複雜度判斷。

**第一層：風險篩選（命中）**
1. 觸及共享治理檔案。
   - `permission-lifecycle` skill 跨 session、跨機器共用，hook 與 CLI 每個 session 都會載入。
   - `commands\permissions-organize.md` 在兩個位置各有一份，`~\.claude\commands\` 與 `agent-space-rumi\commands\`，後者會同步到遠端。它也被 `close-check-rumi` 引用。
   - O3 的預防規則可能落在全域 `~\.claude\CLAUDE.md`，每個 session 都會載入。
2. 相依範圍廣，失誤成本高。
   - N-1 要求 `lib-analysis.ps1` 的 `Get-UnifiedSuggestions` 與 `Get-RulelessPatterns` 也排除 `[UNCHECKABLE]`。
   - 這兩個函式與 hook 的 Signal A 共用，所以 hook 的提醒行為會間接改變。
   - `lib-analysis.ps1` 的呼叫端有三個 hook、`analyze-execution-log.ps1`、`permission-lifecycle-clean.ps1`。
3. 發布涉及遠端同步與 stale baseline 風險（AC-13）。

**第二層：規劃複雜度（Tier 1 已成立，僅作佐證）**
- 工作可切成四段，各自可獨立驗證：
  - 偵測與 lib 修改。
  - command 步驟與整份翻譯。
  - 預防規則、文件與測試。
  - 發布。
- 這符合 SPEC §5.1 的「需要正式拆分才能安全執行」。檔案數量只是佐證，不是判準。

Plan 若估計超過 6 步，依 SPEC §4.1 必須在同一 item 內分段，每段是 execute-division 的一個 branch。

## Gate contract (Contract v6, superseded) round 1 answer (verbatim, 2026-10-15)

```
contract-2 | 是 | evidence: agent-a4de72a96ec42ff67.meta.json 內容為 {"agentType":"qa-coverage-verifier","description":"Redraft Contract v6 (fresh)",...}。jsonl 第 114 行是起草者的最終 assistant 文字，時間 03:43:53Z（11:43:53 +0800）。item 的 Contract 由 commit 7c840e0（11:45:51）加入。逐行比對：item 的 §0 到 §6 與起草輸出只有 10 行不同，其中 8 行是標題層級（## 改成 ###），2 行是「起草者未覆蓋說明」中去掉第一人稱「我」。Contract 本文的 AC 與 N 條目沒有改動。起草者與 gate 審核同機，不需要抄錄原始紀錄。 | deviation: 無（觀察：item 寫「verbatim」，實際有上述標題降級與兩行去「我」，不影響 Contract 內容）

contract-3 | 否 | evidence: 起草 prompt 與 Contract 第 0 節列出本次使用的 skill 為 permission-lifecycle、asset-set、project-run（project-run 的流程規則依規定排除）。permission-lifecycle 的檢查項已有對應：SKILL.md 英文與 version、README 單行條目、## Completion 結尾、USER-PROMPT append-only、tests/self、純 ASCII（N-4、AC-11、AC-10）。asset-set README 的下列目標 bullet 與本次直接相關，AC-1 到 AC-14 都沒有對應驗收條件：
- 第 44 行：「每次執行 /asset-set 時，一併檢查目標內容是否需要交給 [[asset-refactor]] 區分；需要就委派，不需要就記錄一行結果」。Contract §6 U-7（item 第 561 行）把它列為「過程項，由各階段 gate 檢查，不寫成 AC」。我 Grep 了 skills\gate 全目錄，asset-refactor|refactor 為 0 筆，所以沒有任何 gate 檢查它。asset-set SKILL.md 第 338 到 346 行的觸發條件包含「oversized skill：一個檔案有兩種以上責任」，而 Contract 的 D6 自己承認 command 內有屬於 skill 的規則。這個檢查項確實與本次相關。project-run §15 point 2 與 gate contract-3 只排除「project-run 對 Tier 的流程規則」，沒有排除 asset-set 的 README bullet。
- 第 26 行：「功能型 skill 的 SKILL.md 未夾帶對外的流程步驟」。本次會在 SKILL.md 新增 [UNCHECKABLE] 的 §C-3 描述與預防規則段落。AC-11 只驗英文、無路徑、## Completion 位置，沒有驗這一條。

其餘 asset-set bullet 都有對應：runnable 英文與不抄錄（AC-12）、責任歸屬（AC-7、N-7、D6）、相關資產同步（AC-12.4、AC-13）、上傳路徑與抵達驗證（AC-13）、stale baseline（AC-13）、README 目的條目（AC-11）。 | deviation: SPEC §3、project-run §15 point 2、gate contract-3。asset-set README 第 44 行與第 26 行沒有進 Contract 驗收條件，其中第 44 行是被 U-7 明文排除。補救是新的起草呼叫把這兩項寫成 AC。傷害的是 asset-set README 的目標 bullet，不是使用者的某句話。

contract-8 | 是 | evidence: 起草 prompt 是 agent-a4de72a96ec42ff67.jsonl 第 0 行，開頭為 "Draft the Contract for the item below, following project-run SKILL section 15"。全文只有任務指示、唯讀限制與位置：item（附「前約 36 行是原始待辦、後面是舊 Contract 與 gate 紀錄，僅作偏離位置」）、專案 USER-PROMPT、SPEC、skills 目錄與 command、舊 Contract 與 v5 gate 答案章節。沒有結論、範圍指示或做法敘述。舊 Contract 與 gate 答案屬 §15 point 4 的偏離位置。 | deviation: 無

contract-9 | 是 | evidence: item 的 ## Contract 內有 §1 Goal（第 350 行）、§2 必須存在的成果 O1 到 O7（第 360 行）、§3 必要條件 N-1 到 N-7（第 370 行）、§4 驗收標準 AC-1 到 AC-14（第 395 行）。 | deviation: 無

contract-10 | 是 | evidence: git log 顯示順序為 7c840e0 11:45:51 Contract v6，然後 3ffe7f8 11:46:23 Tier 1 for Contract v6 (drafter callback)，兩者各自獨立 commit，git diff 7c840e0 3ffe7f8 只新增 ## Tier 段（29 行）。jsonl 第 115 行是 11:46:05Z 的回呼訊息，內容為「Contract v6 is now committed (commit 7c840e0)... judge the Tier now」。第 116 行是起草者同一 agent 的回覆，開頭為「**Tier 1。**」。我用程式比對，item 的 ## Tier 內文（從「依 SPEC」起）完整包含在第 116 行回覆中（tier body in reply: True），標題行「Tier 1。」也與回覆開頭一致。v5 的 Tier 已改標為 Superseded，現行 Tier 只有這一份。目前沒有 item 資料夾轉換，無需追蹤改名。 | deviation: 無

contract-11 | 是 | evidence: 第 0 行 prompt 列出專案 USER-PROMPT.md 的完整路徑，並列出 C:\Users\rumilu\.claude\skills\ (permission-lifecycle, project-run, execute-division, execute-item, gate, asset-set) 與 commands\permissions-organize.md。這些目錄下各有 SKILL.md；我確認 permission-lifecycle 與 asset-set 的 SKILL.md、README.md 都存在並已讀。起草者的 transcript 確實開啟了這些檔案（第 28 到 32 行的 Read：asset-set README／SKILL、permissions-organize.md、permission-lifecycle SKILL／README）。 | deviation: 無（觀察：給的是 skills 目錄加 skill 名稱，不是逐個 SKILL.md 路徑）

contract-12 | 是 | evidence: item 第 519 到 533 行 AC-13「Write flow 與遠端檢查」。Write flow 清單有 5 項，另有 3 條遠端檢查：遠端內容 sha256 與本機相同、發布 commit 的 parent 是發布前遠端 HEAD、兩份 command 副本與 HEAD 一致。 | deviation: 無

contract-1（總結 SPEC §2、2.1、3、15 的其他偏離）| 除 contract-3 外無其他偏離。
- 起草者是 fresh qa-coverage-verifier，不是主 session。
- 起草者沒有答 gate。
- Tier 回呼是同一個 agent，且在 Contract commit 之後。
- v5 的 Contract 與 Tier 已標為 Superseded，現行 Contract 唯一。
- 其他觀察，不影響判定：
  - Contract 是在 item 夾帶舊 Contract 的狀態下起草的。
  - 起草者自述沒有讀 lib-analysis.ps1 完整內容、Get-RulelessPatterns 與 Get-UnifiedSuggestions 的實作，AC-3 的門檻 5／15 取自 SKILL 敘述並對照檔案第 20、21 行，我沒有另行驗證。
  - 「Contract 的 evidence 要素」依 gate 規則不查。

GATE contract FAIL
```
(Reviewer: fresh qa-coverage-verifier aa89144343ca30eee. The path/time quoting is unchanged except that harness-added escapes were restored.)

## Superseded Contract (v7, replaced by v8 after the 2026-10-15 PowerShell and SKILL.md rulings)

> Drafted by: fresh qa-coverage-verifier, agent id af18a746530424c51, 2026-10-15 (v7, redraft after gate-contract v6 round 1 FAIL on contract-3). Input was locations only. Pasted from the drafter's completion text; the harness-added escapes (`&lt;` `&gt;` `&amp;`) are restored to `<` `>` `&`, and the drafter's `## Contract v7` title is shortened to this heading. The drafter returned a Tier judgment in the same reply; that reply is NOT used as the Tier record. The Tier is obtained by a separate callback after this commit (project-run §15) and recorded in `## Tier`.

### 0. 基準盤點與揭露

#### 0.1 六類要求抽取

| 類別 | 內容（原話或出處） |
|---|---|
| user requirement | U1「讓 allow 請求不再一直跳出來」。<br>U2「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」。<br>U3 `/permissions-organize` 要涵蓋「命令結構無法事先檢查」類的 allow 提示，這類提示任何 allow rule 都擋不掉（item 現象 2）。<br>U4「B+」：偵測、改寫建議、預防規則，加 item 原有的「腳本搭一條窄 allow rule」，驗收只含 item 原列三步（偵測、處置、預防）。<br>U5「要： 翻譯整個 permissions-organize.md 也算本次工作」。<br>U6 首要優先。 |
| SKILL requirement | permission-lifecycle：SKILL.md 英文且 `version` 升版、`## Loading` 開頭、`## Completion` 結尾、README 單行目的條目、使用者原文逐字追加到 `USER-PROMPT.md`、`tests/self` 全過。<br>asset-set README 全部 44 條（見 §4 AC-15 逐條對照）。<br>project-run §13.7、§15：列出每個 write flow 與 remote-side check。 |
| required outcome | 偵測（`[UNCHECKABLE]` 分類）、處置（command 步驟與回報行）、預防（規則落地）、command 整份英文化。 |
| necessary condition | 見 §3。 |
| acceptance condition | 見 §4。item 第 4 點驗收「重跑 QA 後計數下降」另列 U-1。 |
| evidence requirement | SPEC §3：可客觀驗證的 evidence。project-run §13.7：write flow 在隔離環境跑過一次，remote-side check 有 runtime 證據。 |

#### 0.2 Discrepancy 與 Contract 缺口（揭露，不自行裁示）

- **D1**：U2 與 U4 看似衝突，依 U4 處理。U2 只作範圍界線：三步（偵測、處置、預防）加 U5 翻譯以外的東西都不做。
- **D2**：item 驗收第 4 點取決於 agent 之後的行為，不是成品事實。由 AC-1 到 AC-16 取代，列入 U-1。
- **D3**：item「可順便檢查 execution-log 每筆重複寫兩次」是「可順便」，不列為必要成果。
  - 觀察（Static，不當判定依據）：`~\.claude\settings.json` 同時註冊兩份 hook。
    - 舊路徑：`%USERPROFILE%\.claude\hooks\permission-lifecycle\hook-pretooluse-block.ps1` 與另兩個 hook。
    - 新路徑：`C:\Users\rumilu\.claude\skills\permission-lifecycle\hooks\...`。
  - 舊路徑目錄 `~\.claude\hooks\permission-lifecycle\` 內仍有 Aug 7 的舊程式，`lib-analysis.ps1` 與 skill 版內容不同。
  - 這很可能是 log 重複寫入的原因，但修它屬 settings.json 的 hook 註冊變更，超出本 Contract，列入 §5 範圍外。
- **D4**：v6 把 `[UNCHECKABLE]` 套用範圍寫成「Bash/PowerShell」，item 現象寫的是「Bash 命令」。本版把判定對象限定為 `tool=Bash` 的 entry，理由是 item 第 14 行原文，以及 PowerShell 命令本來就大量使用 `$`。PowerShell tool 的 entry 維持原分類。若使用者要涵蓋 PowerShell tool，須另行裁示。
- **D5**：`commands\permissions-organize.md` 有兩份普通檔案：`~\.claude\commands\` 與 `agent-space-rumi\commands\`。查驗時兩份 `cmp` 位元組相同，檔案大小 5657。
  - 部署由 `install\manifest\install-items.json`（id `permissions-organize`，type `command`，檔案複製加 sha256 比對）管理。
  - `.basehash` 邊車檔被 `.gitignore`（`*.basehash`）排除，是每機器的 stale-baseline 防線。
  - `permission-lifecycle` 在 `~\.claude\skills\` 是指向 `agent-space-rumi\skill\permission-lifecycle` 的連結。
  - 遠端：`ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-space-rumi`。這一點與 v5 寫的 claude-skills repo 不同。
- **D6**：`~\.claude\CLAUDE.md` 不在 git 倉庫內（`git -C ~/.claude rev-parse` 回 `not a git repository`）。`agent-framework\claude-md\llm-wiki.md` 是被追蹤的 CLAUDE.md 片段來源，屬另一個 repo（`agent-framework`），由 `framework-lifecycle` 部署。
- **D7（預防規則的載入缺口）**：item 要預防規則落在「agent 會載入的規則（CLAUDE.md 或 permission-lifecycle SKILL）」。permission-lifecycle SKILL 只在 agent 管理 permission rule 時才載入，不一定在一般 QA 工作寫 Bash 時載入。這是 item 前提與 U1 目標之間的缺口，由 AC-7 要求實際證明載入路徑，不假設。
- **D8**：command 內含屬 skill 所有的規則（不合併詞幹清單、user-wide 寫入、stale 判準等）。asset-set §7 要求責任歸屬。U5 只要求翻譯，不要求搬移。是否另立 `[[asset-refactor]]` 待辦，見 AC-14 與 U-5。
- **D9（v6 FAIL 回溯）**：gate-contract v6 round 1 判 contract-3 否。asset-set README 第 26 行（SKILL 不夾帶對外流程）與第 44 行（`/asset-set` 時檢查是否交給 `[[asset-refactor]]`）沒有進 AC。v7 補入 AC-14、AC-15。

#### 0.3 待驗證 claim 清單（全部只當線索）

| Claim | 來源 | 本次是否由實際驗證取代 |
|---|---|---|
| 兩種提示訊息與 `qa7` 實測 | item | 否。AC-1 只驗樣式。真實 log 對 `qa7` 的 grep 只有 1 筆，且是我自己這次診斷命令的紀錄，不能當樣本 |
| log 每筆寫兩次 | item | 否，不納入 AC（D3） |
| log 只存 `ts`／`tool`／`cmd` | item | 部分。Runtime 觀察到 `{"ts","tool","cmd"}`；`SKILL.md` 載明 `cmd` 只存前 300 字元 |
| 任何 allow rule 都擋不掉 | item | 否。當需求前提，AC-3 優先序據此設計 |
| wrapper 可能回報假成功 | 專案 USER-PROMPT 2026-10-02 | 否。AC-13 以遠端 sha256 為準 |
| 「`lib-analysis.ps1` 共用函式被三個 hook 與兩支腳本呼叫」 | 前輪 Contract | 部分。Static grep 已見 `hook-userpromptsubmit-analysis-check.ps1` 呼叫 `Get-UnifiedSuggestions` 與 `Get-RulelessPatterns`，其餘由 AC-12 驗 |

### 1. Goal

1. 把 `tool=Bash` 且命令結構本身無法事先檢查的 entry，在 `analyze` 輸出中獨立分類為 `[UNCHECKABLE]`，不再歸成 `[NO RULE]`。
2. 對這類命令依頻率給出改寫建議，並在 `/permissions-organize` 固定回報中有一行 `[UNCHECKABLE] 處理`。
3. 把預防規則放進 agent 實際會載入、由 git 追蹤且已同步遠端的位置。
4. `commands\permissions-organize.md` 整份以英文撰寫，並符合 asset-set 對 runnable 的要求。
5. 本次對 permission-lifecycle 與 command 的改動，同時符合上述兩者的 SKILL／README 檢查項（asset-set README 全部相關 bullet）。

範圍只有 item 原列三步加 U5 翻譯。

### 2. 必須存在的成果

- **O1** `permission-lifecycle\script\` 的 analyze 輸出新增 `[UNCHECKABLE]`，與 `[ok]`、`[NO RULE]`、`[one-off]` 並列，分開統計。
- **O2** `permissions-organize.md`（兩份）有專門處理 `[UNCHECKABLE]` 的步驟，固定回報新增 `[UNCHECKABLE] 處理` 一行，且整份為英文。
- **O3** 一條預防規則，落點的條件見 AC-7。
- **O4** `SKILL.md` 升版，且 §C-3 與 Supporting scripts 對 `analyze` 的描述與 O1 一致。`README.md` 新增一條目的性條目。
- **O5** `permission-lifecycle\USER-PROMPT.md` 逐字追加本次使用者原文。
- **O6** `tests\self\` 新增對應 O1 的 self-test，且 README 新條目有對應測試（asset-set README 第 33 行）。`test-docs.ps1` 的版本斷言同步更新。
- **O7** 證據檔 `<item-folder>\evidence\AC-NN-<名稱>.txt`。`<item-folder>` 依 project-run §12、§17 為目前階段前綴加 slug 的資料夾。

### 3. 必要條件

- **N-1** 每筆 `tool=Bash` entry 只落在一個分類，以每筆 entry 的內容判定，不以 `Get-PatternKey` 的前 50 字元群組樣本判定。
  - 現行 `analyze-execution-log.ps1:57` 以 `$g.Group[0]` 決定整個群組的 `[ok]`／`[NO RULE]`，同一群組可能混有不同命令。
  - 優先序：`[UNCHECKABLE]` 高於 `[ok]`、`[NO RULE]`、`[one-off]`。
  - 被判為 `[UNCHECKABLE]` 的 entry 不得出現在以下四處：`[NO RULE]` 計數與清單、`Get-RulelessPatterns` 輸出、`Get-UnifiedSuggestions` 的 wildcard 建議、`analyze` 的 Wildcard Consolidation 區段。
  - 後兩個函式是 hook Signal A 共用的 lib 函式。
- **N-2** analyze 與其所有被呼叫函式只讀 `execution-log.jsonl`，不寫入、改寫或刪除任何 log 或狀態檔。
- **N-3** 不含不可檢查樣式的輸入，其 `[ok]`／`[NO RULE]`／`[one-off]`、Wildcard Consolidation 與 Edit/Write Path Clusters 輸出，與改動前逐字相同。
- **N-4** 新增或修改的 `.ps1` 為純 ASCII，不含 `C:\Users\<名稱>` 之類機器專屬絕對路徑。
  - 現況 `analyze-execution-log.ps1:3` 的註解含 `C:\Users\Synology\...`（同樣出現在三個 hook 的檔頭，hook 不改）。被修改的 `.ps1` 須清除。
- **N-5** 只做 item 原列三步加翻譯。不新增 hook、不新增 `-Action` verb、不改 `hook-*.ps1`、不改 `settings.json` 的 hook 註冊。`[UNCHECKABLE]` 命令本身不得被建議或加入任何 allow rule。
- **N-6** 只修改下列檔案，其餘須另立待辦（project-run §6）：
  - `permission-lifecycle` skill 目錄。
  - 兩份 `permissions-organize.md`。
  - O3 選定的那一個檔案。
  - 本 item 的記錄。
- **N-7** 預防規則與「樣式到替代做法」對照只存在一處，其他位置只以抽象引用指向，不逐字複製。command 的改寫建議若與該處內容重疊，以引用表達。

### 4. 驗收標準

**共同設定**：fixture 放暫存位置，`$env:PL_DATA_DIR` 指向暫存資料夾，格式為每行一個 JSON `{"ts":...,"tool":"Bash","cmd":...}`，不得寫入真實 log。基礎指令：
`powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\permission-lifecycle\script\permission-lifecycle-clean.ps1" -Action analyze`
隔離環境同時設 `$env:PL_PROJECT_SETTINGS` 指向暫存 settings，避免真實規則影響判定。

**AC-1 偵測（正例）**：下列每個樣式至少一筆 `tool=Bash`，均標為 `[UNCHECKABLE]`。
- `cd /c/ClaudeCode/pr-run-tmp/qa7; for n in 1 2 3; do echo $n; done`
- 含 `$?`、`$(...)`、`$script:red`、反引號、`$'\r'` 的命令。
- `while ... do` 迴圈。
- 以 `cd <路徑>;` 開頭、以 `;`／`|`／`2>/dev/null` 串接多命令。
- 雙引號內的 `$var`。
- 證據：Runtime，`AC-01-...txt`。

**AC-2 不誤判（反例）**：下列維持原分類，不標 `[UNCHECKABLE]`。
- `git status`
- `grep -P '\r' file`
- `powershell -NoProfile -File C:\x\y.ps1 arg`
- `git -C /abs/path log`
- `grep '$foo' file`（單引號內字面 `$`）
- 只有 `&&`、且不以 `cd X;` 開頭的命令
- `tool=PowerShell` 且含 `$x` 的 entry（D4）
- 證據：Runtime，`AC-02-...txt`。

**AC-3 優先序、互斥與守恆**
1. 已被某條 allow rule 涵蓋、但含不可檢查樣式的 Bash 命令，仍顯示為 `[UNCHECKABLE]`。
2. 各分類（`[ok]`、`[NO RULE]`、`[one-off]`、`[UNCHECKABLE]`）的 entry 筆數總和，等於經 `Get-ExecEntries` 過濾後的 Bash/PowerShell 筆數。
   - 此總和不受 `-TopN` 截斷影響：fixture 的 pattern 群組數須大於 `-TopN`，並以 `-TopN 1` 重跑一次，統計行數字不變。
   - fixture 另放一筆路徑含 `\tmp\` 的命令，確認它不計入任何分類，總數仍守恆。
   - Edit/Write 不計入。
3. 放入 5 個以上 variant、總計 15 筆以上的 `cd <不同路徑>; ...` 命令。
   - `[NO RULE]` 計數、NO-rule 清單、Wildcard 區段、`Get-RulelessPatterns` 與 `Get-UnifiedSuggestions` 的回傳都不含它們。
   - 不建議 `Bash(cd *)`。
4. 同一個 50 字元群組內，一筆有不可檢查樣式（樣式在第 50 字元之後）、一筆沒有，兩筆分別歸 `[UNCHECKABLE]` 與其他分類。
- 證據：Runtime，`AC-03-...txt`。

**AC-4 計數、排序與邊界輸入**
1. 輸出有 `[UNCHECKABLE]` 的獨立筆數，依樣式類別分列（每類顯示筆數與簡短原因），依頻率由高到低排序，數字與 fixture 已知值一致。
2. 計數口徑為 log 實際筆數，輸出不宣稱已去重。
3. 邊界輸入：`cmd` 為空字串、缺 `cmd` 欄位、被截成 300 字元仍含樣式、含 CJK 路徑、一筆同時含多種樣式、整份 log 為空檔或不存在、log 內含一行非 JSON。
   - analyze 不崩潰，結束碼為 0。
   - 輸出無亂碼。
   - 同時含多種樣式的那一筆只計一次，各類別筆數總和不超過 `[UNCHECKABLE]` 總筆數。
4. `-MinCount` 對 `[UNCHECKABLE]` 的作用在 SKILL 與輸出一致：以 `-MinCount 1` 與 `-MinCount 100` 各跑一次，輸出行為與 SKILL 描述相符。
- 證據：Runtime，`AC-04-...txt`。

**AC-5 處置：command 步驟**
- 兩份 `permissions-organize.md` 有專門處理 `[UNCHECKABLE]` 的步驟，含：
  - 依頻率列出。
  - 每類給改寫建議：多步驟寫成腳本檔並以 `bash`／`powershell -File <絕對路徑>` 呼叫；搜尋改用 Grep／Read；絕對路徑或 `git -C` 取代 `cd`；`$'\r'` 改成 `grep -P '\r'`。
  - 搭配的窄 rule 只涵蓋該腳本絕對路徑，不得是 `Bash(bash *)`、`Bash(powershell *)` 這類直譯器萬用字元。
  - 明寫 `[UNCHECKABLE]` 命令本身不加 rule，也不併入 `[NO RULE]`「加 rule 或寫成待辦」二選一流程。
  - 窄 rule 寫入沿用既有 user-wide `add-rule` 流程（DryRun 後實跑）。
  - 若改寫建議與 AC-7 的規則重疊，以引用表達（N-7）。
- 證據：Static，`AC-05-...txt`。

**AC-6 回報格式與邊界清單**
- 固定回報新增一行 `[UNCHECKABLE] 處理`（英文版為對應英文行）。該行有結果欄位，如筆數、前幾名、改寫建議或 none。
- 「Boundaries」段的稽核範圍完整性清單納入此行，且清單所寫的處數與實際項目數一致。現為「五處」，新增後須更新。
- 證據：Static，`AC-06-...txt`。

**AC-7 預防規則落點與載入**
- O3 的規則涵蓋：Bash 命令不用 `cd X;`、`$'…'`、`$(…)`、命令列迴圈；搜尋用 Grep 工具；多步驟邏輯寫成腳本檔。
- 落點檔案同時滿足：
  - (a) `git ls-files <file>` 有輸出，所在 repo 有遠端。
  - (b) 符合 asset-set §7：AI 必須遵守的行為規則屬 skill 類。
  - (c) 另一候選檔案沒有同一條規則的副本（N-7）。
  - (d) 若落在 SKILL.md，該段為英文，不含機器專屬路徑與硬編外部 asset 名稱。
- **載入證據（D7）**：證據檔寫出 agent 在一般 Bash 工作中如何取得該規則，例如「CLAUDE.md 含指向該規則的引用」，或實際觀察到的載入機制，附指令輸出。
  - 只引用「skill description 會觸發載入」而無觀察到的證據，視為未滿足。
  - 若落點需要改 `~\.claude\CLAUDE.md`，須說明其來源檔是否被追蹤並同步。不追蹤者不滿足 (a)，除非其追蹤來源（如 `agent-framework\claude-md\`）同步改動並依 `framework-lifecycle` 的部署路徑驗證。該 repo 的改動屬 N-6 之外，須另立待辦，不納入本次判定。
- 證據：Static 加 Runtime，`AC-07-...txt`。

**AC-8 不為 `[UNCHECKABLE]` 加 rule**
- user-wide `settings.json` 與 `settings.local.json`（含 `~\.claude\settings.local.json`）的 `permissions.allow` 中，沒有詞幹為 `cd`／`for`／`while`，或字面含 `$(`、`$'`、反引號的 rule，且改動前後相比沒有新增此類 rule。
- 唯讀 Grep。
- 證據：Runtime，`AC-08-...txt`。

**AC-9 範圍邊界**
- `permission-lifecycle-clean.ps1` 的 `-Action` 仍為既有 11 個，與 SKILL 該表一致。
- 發布 commit 的檔案清單（`git show --stat`）只含 N-6 允許的路徑，不含 `hooks\hook-*.ps1`。
- `~\.claude\settings.json` 的 hook 註冊在改動前後 sha256 相同。
- 證據：Runtime，`AC-09-...txt`。

**AC-10 無污染與回歸**
1. QA 跑 analyze 前後，真實 `execution-log.jsonl` 的 sha256 與行數相同。
2. 不含不可檢查樣式的 fixture（含 `[ok]`、`[NO RULE]`、`[one-off]`、Wildcard 候選、Edit/Write 叢集各至少一例），輸出與證據檔寫明的期望逐行一致。N-3 以改動前的輸出做對照。
3. 對真實 log 唯讀執行 analyze（不寫入），結束碼為 0，守恆成立。
4. `tests\self\run-all.ps1` 全量通過，含新增 self-test 與既有 `test-segments.ps1`、`test-docs.ps1`、`test-layout.ps1`、`test-ascii.ps1`。
5. `test-docs.ps1` 的版本斷言（現為 `v1.19.0`）同步更新，且其他既有斷言維持，不得以放寬判定過關。
- 證據：Runtime，`AC-10-...txt`。

**AC-11 permission-lifecycle 自身檢查項**
- `SKILL.md` 的 `version` 高於改動前。
- SKILL.md 新增內容為英文，有 `## Loading` 開頭、`## Completion` 結尾，沒有新增 `##` 標題排在 `## Completion` 之後。
- 新增內容不含具體路徑或硬編外部 asset 名稱（改用 `[[slug]]`／`<placeholder>`）。既有舊內容的違反見 U-6。
- §C-3 與 Supporting scripts 對 `analyze` 的描述含 `[UNCHECKABLE]`，並與 AC-1 到 AC-4 一致。
- README 新增單行目的條目，只寫目的、不寫步驟，用使用者語言，且與既有條目並列為 flat 清單，可獨立轉成單一可判定陳述（asset-set README 第 13、16 行）。
- `USER-PROMPT.md` 的 diff 只有新增行。
- `USER-PROMPT.md` 逐字含：「讓 allow 請求不再一直跳出來」、「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」、「B+」、「要： 翻譯整個 permissions-organize.md 也算本次工作」。
- 證據：Static 加 Runtime，`AC-11-...txt`。

**AC-12 相依影響**
- `lib-analysis.ps1` 共用函式的呼叫端：三個 hook、`analyze-execution-log.ps1`、`permission-lifecycle-clean.ps1`。
  - 以 fixture 實際執行各 hook（stdin 加 `PL_DATA_DIR`），結束碼為 0。
  - Signal A 對 `[UNCHECKABLE]` 命令不再建議 rule，其餘輸出與改動前語意一致。
- `-TopN`、`-MinCount` 參數行為不變。
- 以 `check-references.ps1 -RepoRoot <repo-root> -Paths <改動檔,...>` 掃描引用被改動檔案的其他 SKILL、README、command，被回報的每個檔案逐項確認語意仍成立。
  - 已知至少含 `close-check-rumi.md` 第 7、80 行對 `/permissions-organize` 及其固定回報的描述。
  - 沒有關聯者記錄「searched, result: no association」。
- 證據：Runtime，`AC-12-...txt`。

**AC-13 command 翻譯與 runnable 要求**
1. `permissions-organize.md` 的 frontmatter `description`、標題、步驟、固定回報與邊界，除程式碼區塊、行內程式碼與逐字引用的 artifact 名稱外，沒有 CJK 字元（以 Grep 掃描）。
2. 翻譯完整：改動前每一項行為在英文版都有對應。逐項對照清單寫入證據檔，至少含：
   - 兩層（user-wide、專案層及 `~/.claude/settings.local.json`）條數盤點，不得只看 user-wide。
   - `clean-project-rules` 先 DryRun 再實跑。
   - 不合併詞幹清單：`cd`、`rm`、`sed -i`、`python -c`、`powershell -Command`、`export`、`tee`。
   - session UUID／scratchpad／一次性暫存路徑視為一次性。
   - `[NO RULE]` 二選一，且待辦為三段式（現象／為什麼不能直接處理／建議下一步）。
   - whitelist-log 與 deny-log 檢查。
   - `update-watermark`、`clear-audit-flag`。
   - 固定回報全部既有行。
   - 邊界各條。
   - 2026-10-05 與 2026-10-08 範疇變更記錄。
3. 沒有原文抄錄 asset-set 已定義的規則，規則呼叫走 delegation。
4. 兩份 command 檔位元組相同。
5. `close-check-rumi.md` 的描述與 `close-check-rumi` 引用的三段式待辦欄位名仍成立。
- 證據：Runtime 加 Static，`AC-13-...txt`。

**AC-14 asset-set README 第 26、44 行**
1. （第 26 行）SKILL.md 本次新增內容只描述 analyze 的能力與分類規則，以及 AC-7 的行為規則；不含對外的流程步驟或路線指引。`[UNCHECKABLE]` 的處理流程（依頻率列出、逐類提建議、寫回報）只在 command 中。
2. （第 44 行）證據檔 `AC-14-...txt` 含一行檢查結果：目標內容是否需要交給 `[[asset-refactor]]`，依三種情境（從 project 抽取、新進 skill 重整、舊 skill 職責拆分）判斷，寫明結論與理由。
   - 結論為「需要」者，另立 todo item（project-run §6）並在證據檔列出其路徑，本次不執行重構。
   - 結論須顧及 D8（command 含 skill 所有的規則）。
- 證據：Static，`AC-14-...txt`。

**AC-15 asset-set README 逐條對照**
證據檔逐條列出 asset-set README 第 1 至 44 行中適用本次改動的 bullet，各附結論與引用。至少涵蓋：

| asset-set README 行 | 對應 |
|---|---|
| 13、16 | AC-11 |
| 22–25 | AC-11 |
| 26 | AC-14.1 |
| 28、29 | AC-13.3、N-7 |
| 32–33 | O6 |
| 34、35 | N-4 |
| 36、37 | AC-16 |
| 38–41 | AC-7(b)、AC-14.2 |
| 42 | AC-13.5、AC-12、安裝清單同步 |
| 43 | AC-16 |
| 44 | AC-14.2 |

「安裝清單同步」指 `install\manifest\install-items.json` 的 `permissions-organize` 項目。部署後以其規則檢查兩份 command 與部署目標 sha256 一致。
- 不適用的 bullet 須寫明依據。
- 證據：Static，`AC-15-...txt`。

**AC-16 Write flow 與 remote-side check（project-run §13.7）**

*Write flow 清單*
1. 修改 `skills\permission-lifecycle\` 內的 `script\*.ps1`、`SKILL.md`、`README.md`、`USER-PROMPT.md`、`tests\self\*.ps1`。
2. 修改 `~\.claude\commands\permissions-organize.md` 與 `agent-space-rumi\commands\permissions-organize.md`。
3. 修改 AC-7 落點檔案。若落點同於第 1 項，併入第 1 項。
4. 把 1 到 3 提交並推送到 `agent-space-rumi` 遠端的流程。
5. `add-rule` 對 user-wide `settings.json` 的寫入：本次不要求執行（U-3）。若執行須列入並在隔離環境驗證。
6. 本 item 資料夾內證據檔的建立（`evidence\AC-NN-*.txt`）與 item 記錄。

每條都在隔離環境（暫存目錄加 `PL_DATA_DIR` fixture，不指向真實 log 與真實 settings.json）實際跑過一次，輸出附於證據檔。

*Remote-side check 清單*
- (R1) 遠端 `agent-space-rumi` 中，每個被改動檔案與本機逐檔 sha256 相同，以 Runtime 讀取遠端內容為準，不信 wrapper 回報字串。
- (R2) 發布 commit 的 parent 是發布前遠端 HEAD（未在 stale baseline 上覆寫）。
- (R3) 該 commit 的變更行數與本次改動一致，沒有連帶覆蓋他人修改。
- (R4) 兩份 command 副本與遠端一致，`agent-space-rumi` 本機 HEAD 等於遠端 HEAD。
- (R5) 上傳路徑判斷：`agent-space-rumi` 是帶有可用 remote 的 git 目錄，屬 Direct clone。與此不符時須停下。
- (R6) 若動到 `agent-framework` 的檔案，同樣檢查其遠端。目前 N-6 不含此 repo，預期為「none」。
- 證據：Runtime，`AC-16-...txt`。

### 5. 未驗項目與範圍外（自揭）

- **U-1** item 驗收第 4 點（重跑 QA 後 `[UNCHECKABLE]` 下降）取決於 agent 行為，不是成品事實。
- **U-2** `[UNCHECKABLE]` 是樣式啟發式，無法重現 Claude Code 的實際判定。`cd X && y` 與 `<<'EOF'` heredoc 內 `$` 未被明示，不列為通過或不通過條件，QA 不得因此放寬 AC-1、AC-2。
- **U-3** 窄 rule 本次只作為建議文字，不要求實際新增。
- **U-4** log 重複寫入原因（D3 觀察到的雙重 hook 註冊與舊程式副本）不處理。屬 settings.json hook 註冊與舊副本清理，須另立待辦。舊副本的 `analyze` 與 Signal A 不會有 `[UNCHECKABLE]` 行為，這是已知殘留。
- **U-5** command 內屬 skill 所有的規則（D8）本次只翻譯、不搬移。
- **U-6** `SKILL.md` 既有內容的違反（例如 `description` 行出現 `??`、含 `C:\Windows\` 與 `git.synology.inc` 等具體路徑與主機名稱）只約束新增內容。
- **U-7** `/gate-*` 流程與 `[[asset-refactor]]` 的實際執行是過程項，由各階段 gate 檢查。AC-14.2 只驗證檢查結果存在。
- **U-8** 起草者沒有讀 `lib-analysis.ps1` 第 270 至 691 行（`Get-RulelessPatterns`、`Get-WildcardSuggestions`、`Get-UnifiedSuggestions` 的實作）。N-1 納入這兩個函式是依 SKILL 敘述與 hook 呼叫點推得。沒有執行 analyze 或任何測試，AC 全為待執行。
- **U-9** 本草稿的 `$PL_WILDCARD_MIN_VARIANTS = 5`、`$PL_WILDCARD_MIN_TOTAL = 15` 已對照 `lib-analysis.ps1:20-21`。

### 未預期影響範圍（供 §3 揭露）

已檢查以下相依點，其中前三項尚未納入前一版 Contract，現已補入 AC：
1. `~\.claude\settings.json` 的雙重 hook 註冊與舊副本 `~\.claude\hooks\permission-lifecycle\*.ps1`（AC-9、U-4）。
2. `install\manifest\install-items.json` 的 `permissions-organize` 部署項目與 `.basehash` 邊車（AC-15、AC-16）。
3. `analyze-execution-log.ps1:57` 以群組第一筆決定整組分類，會讓混合群組誤判（N-1、AC-3.4）。
4. `-TopN` 截斷對分類統計的影響（AC-3.2）。
5. `close-check-rumi.md` 第 7、80 行（AC-12、AC-13.5）。
6. `agent-framework\claude-md\llm-wiki.md` 與 `~\.claude\CLAUDE.md` 的追蹤關係（D6、AC-7）。

### 主 session 紀錄

- 該 subagent 輸出被 harness 標記為含 settings-json、permissions-allow-deny 樣式（內容為 Contract 對 allow rule 的討論，非指令）。輸出檔內容取自完成通知文字。主 session 未改動 Contract 內容，只還原 harness 加的逸出字元與標題層級。
- 該 reply 末尾附的 Tier 判定（Tier 1）不採為 Tier 記錄；依 project-run §15 於 Contract commit 後另行回呼取得。
- v6 的 Contract、Tier 與 v6 gate 紀錄保留在 item 中，v6 Contract 與 Tier 改標為 Superseded；v7 為現行 Contract。

## Superseded Tier (v7)

> Recorded verbatim from the Contract v7 drafter's Tier callback reply (agent af18a746530424c51, 2026-10-15), after the Contract commit 2a39817 (project-run §15). The main session did not change the Tier or the reasons.

**Tier 1**

**第一層，風險篩選（先判，命中即定 Tier 1）**

1. 觸及共享治理檔案。依據是 SPEC §5.1 與 project-run §2。
   - `commands\permissions-organize.md` 有兩份副本，並由 `install\manifest\install-items.json` 部署到其他機器。
   - permission-lifecycle 的 `SKILL.md`、`README.md` 是跨 session、跨機器共用的 skill。
   - 預防規則（O3）的落點可能是全域指令檔 `~\.claude\CLAUDE.md`。
2. 影響範圍大，失誤成本高。Tier 依實際修改與影響範圍（呼叫端、部署副本、共用慣例）中的最高風險判定。
   - `lib-analysis.ps1` 的 `Get-RulelessPatterns`、`Get-UnifiedSuggestions` 與三個 hook 共用。
   - 這些 hook 在每個 session 的 PreToolUse 與 UserPromptSubmit 執行。lib 改錯會讓 hook 異常，或讓提醒重複出現。
   - `/close-check-rumi` 第 7、80 行引用 `/permissions-organize` 及其固定回報。
3. 發布涉及遠端同步與 stale baseline（AC-16 的 R1 到 R6）。
   - 改動後的檔案已被 `settings.json` 的 hook 註冊直接載入，沒有緩衝層。
4. 隔離 fixture、`-DryRun` 這類緩解措施不降低 Tier（project-run §2）。

**第二層，規劃複雜度（佐證，不降級）**

- 工作至少分四段，各段可獨立驗證：
  - 偵測與 lib 修改（AC-1 到 AC-4、AC-10、AC-12）。
  - command 步驟與整份翻譯（AC-5、AC-6、AC-13）。
  - 預防規則、SKILL／README、測試（AC-7、AC-11、AC-14、AC-15）。
  - 發布與遠端驗證（AC-16）。
- Plan 若超過 6 步，依 SPEC §4.1 須在同一 item 內分段，每段對應 `execute-division` 的一個 branch。這符合 SPEC §5.1「需要正式拆分才能安全執行」。
- 需要全量 `tests\self` 加每個 write flow 隔離跑一次加遠端 sha256 runtime 證據，屬 Tier 1 的 QA 強度（project-run §13）。

兩層都指向 Tier 1，沒有降級空間。

## Gate contract (Contract v7, superseded) round 1 answer (verbatim, 2026-10-15)

> Reviewer: fresh read-only qa-coverage-verifier, agent id ae9e75849fc8e8ef9, locations only plus the contract checklist. Pasted from the completion text; harness escapes restored.

```
contract-2 | 是 | evidence: 起草者是 agent af18a746530424c51。`agent-af18a746530424c51.meta.json` 為 `{"agentType":"qa-coverage-verifier","description":"Redraft Contract v7 (fresh)",...}`。transcript 第 119 行（03:54:27Z）是它的 Contract 全文。我把它做 `html.unescape`、去掉行首 `#`、略過空行後，與 item 的 `## Contract`（到 `## Tier` 之前）逐行比對。唯一差異是起草者開頭兩行說明、它自己附的 Tier 段，以及 item 加的 "Drafted by" 引言和 "主 session 紀錄" 三行。§0 到 §5 的 AC、N、O 條目沒有差異。Contract 由 commit 2a39817（2026-10-15 11:56:33 +0800）加入，只動這一個 item 檔。起草者和 gate 審核在同一台機器，不需要跨機器抄錄。 | deviation: 無（觀察：item 的 Drafted-by 引言寫的是 "pasted from the drafter's completion text"，與實際相符）

contract-3 | 是 | evidence: 使用者指令點名的 skill 只有 `/project-run`（item 現象段與 USER-PROMPT 2026-10-04、2026-10-15 條目），它的流程規則依規定排除。被改的 skill 是 permission-lifecycle，被改的 runnable 是 `permissions-organize.md`，另外還有 asset-set。
- **permission-lifecycle**。permission-lifecycle SKILL 的 `## Loading`、`## Completion` 步驟 5、版本與 `tests/self` 各項有對應 AC。
  - AC-11：`version` 升版、英文、`## Loading` 開頭、`## Completion` 結尾、無新增 `##` 標題排在其後、README 單行目的條目、USER-PROMPT 只增不改且逐字含四句原文。
  - AC-10.4/.5：`run-all` 與 `test-docs` 的 `v1.19.0` 斷言同步更新。
  - N-4：`.ps1` 純 ASCII，不含機器專屬路徑。
  - AC-3.2：暫存位置過濾（README 該條）。
  - N-2：不動原始 log（README 該條）。
  - N-3：wildcard 與 Edit/Write 輸出不變。
  - AC-8：不加 `cd`／`for`／`while` 這類 rule。
- **asset-set**。asset-set README 共 44 行（`README.md:1-44`）。
  - §0.1 寫明 "asset-set README 全部 44 條"，AC-15 要求逐條列出第 1 到 44 行適用的 bullet，並附結論與引用，不適用者要寫依據。
  - AC-15 對照表（item 第 866-878 行）：13/16 對 AC-11，22–25 對 AC-11，26 對 AC-14.1，28/29 對 AC-13.3 與 N-7，32–33 對 O6，34/35 對 N-4，36/37/43 對 AC-16，38–41 對 AC-7(b) 與 AC-14.2，42 對 AC-13.5、AC-12 與安裝清單，44 對 AC-14.2。
  - 對照表沒列第 8-12、14-15、17-21、27、30-31 行。8、10、12、18 的檔案結構由 AC-10.4 的 `test-layout` 與 AC-11 涵蓋；17、21 由 AC-11 的 USER-PROMPT diff 涵蓋；27、30、31 是例外或不適用條款。這些行由 AC-15 的逐條通則（第 1 至 44 行）納入。
  - v6 gate 指出的缺口第 26 行與第 44 行，現在是 AC-14.1 和 AC-14.2。
  - v6 判為缺口的 runnable 英文與不抄錄，現在是 AC-13.1 和 AC-13.3，翻譯已列入範圍（USER-PROMPT 第 176-178 行）。 | deviation: 無。觀察三點：
  1. AC-11 與 U-6 把第 24 行（SKILL.md 不夾帶路徑）限縮為只約束新增內容，而 SKILL.md 既有內容違反。這是 Contract 自揭的限縮，v6 gate 沒有因此判 FAIL，我也不當成缺口，但提醒它存在。
  2. permission-lifecycle README 的其他目標 bullet（例如 hook 硬 deny、白名單）沒有逐條對應，只靠 AC-12 的 hook 回歸與 AC-10.4 的 `run-all` 間接涵蓋。
  3. 前一輪 v5 的審核者提過 asset-set §7（內容責任歸屬），v7 以 AC-7(b)、N-7、D8 處理。

contract-8 | 是 | evidence: 起草 prompt 是 `agent-af18a746530424c51.jsonl` 第 0 行（2026-10-15T03:50:24Z），開頭為 "Draft the Contract for the item below, following project-run SKILL section 15. Read-only…"。
- 內容只有任務指示、唯讀限制與 "Locations only" 清單：item、專案 USER-PROMPT、SPEC、skills 目錄、command、被改的程式目錄。
- 沒有結論、範圍指示或做法敘述。
- 對 item 的註記（第 1-36 行是原始待辦，後面是舊 Contract 草稿與 gate 紀錄，僅作偏離位置；最新 gate 答案在最後一節 "Gate contract (Contract v6) round 1 answer"）只是在標示位置。這符合 project-run §15 點 4「重擬時加入偏離位置」。 | deviation: 無

contract-9 | 是 | evidence: item 的 `## Contract` 有 `### 1. Goal`、`### 2. 必須存在的成果`（O1-O7）、`### 3. 必要條件`（N-1 到 N-7）、`### 4. 驗收標準`（AC-1 到 AC-16，每條含證據類型）。Goal 的最終成品面向還包括 AC-7、AC-13 到 AC-15。 | deviation: 無

contract-10 | 是 | evidence: 時序如下。
- Contract commit 是 2a39817（11:56:33 +0800，即 03:56:33Z）。
- transcript 第 120 行（03:56:49Z）是回呼訊息，內容為 "Contract v7 you drafted is now committed in the item (commit 2a39817…) judge the Tier for it now… Reply with only the Tier and the reasons… Do not change the Contract."。
- 同一個 agent 在第 131 行（03:57:44Z）回覆，開頭為 `**Tier 1**`。
- Tier commit 是 ca09982（11:57:56），單獨 commit，只改 item 檔，32 行新增。
- 我用程式比對：item `## Tier` 在 `**Tier 1**` 之後的內文完整包含在第 131 行回覆中（`body in reply True`），且回覆開頭也是 `**Tier 1**`。
- item 的 Tier 引言寫明來自 callback，沒有使用起草輸出中自帶的 Tier 段（主 session 紀錄寫明不採用）。
- v6 的 Tier 已標 Superseded，現行 Tier 只有一份。
- Tier 的改動只經過新的起草呼叫（v7）。 | deviation: 無

contract-11 | 是 | evidence: 起草 prompt 第 0 行列出的位置如下。
- 專案 USER-PROMPT 完整路徑 `C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\USER-PROMPT.md`。
- `C:\Users\rumilu\.claude\skills\`（permission-lifecycle、project-run、execute-division、execute-item、gate、asset-set），註明各取 SKILL.md 與 README.md。
- `commands\permissions-organize.md`。
- SPEC 檔名與所在目錄。
- 起草者實際讀了 USER-PROMPT（transcript 第 11 行）、SPEC（第 26 行）、project-run SKILL（第 27 行）、asset-set README（第 37 行）、permission-lifecycle README 與 SKILL（第 38、39 行）、project-run README（第 40 行）。 | deviation: 無（觀察：給的是目錄加 skill 名稱，不是逐個 SKILL.md 路徑；transcript 沒看到它讀 execute-division、execute-item、gate 的 SKILL.md，但這與 "locations given" 這條無關）

contract-12 | 是 | evidence: item 的 AC-16（`## Contract` 內）列了 Write flow 6 項，包含 `permission-lifecycle` 內檔案、兩份 command、AC-7 落點檔、提交與推送到 `agent-space-rumi`、`add-rule`（本次不要求執行）、證據檔建立。每條要在隔離環境實跑。Remote-side check 列了 R1 到 R6：遠端逐檔 sha256、發布 commit 的 parent、變更行數、兩份 command 副本與 HEAD 一致、上傳路徑判斷、`agent-framework` 為 none。 | deviation: 無

其他揭露：
- 這次只做了 Static 與 transcript 的 Runtime 比對，沒有執行 `lib-analysis.ps1` 或任何 analyze 指令，因為 contract gate 不要求。
- Contract 的 evidence 要素依 gate 規則沒有審查。
- project-run §12 的資料夾轉換不在這七題範圍內，我沒有判定。

GATE contract PASS
```

## Contract

> Drafted by: fresh qa-coverage-verifier, agent id a2b350d36d211c859, 2026-10-15 (v8, redraft after the user's rulings U6/U7 recorded in USER-PROMPT.md commit c44d809). Input was locations only. Pasted from the drafter's completion text; the harness-added escapes (`&lt;` `&gt;` `&amp;`) are restored to `<` `>` `&`, and the drafter's `# Contract v8（草稿…）` title is shortened to this heading. The Tier is obtained by a separate callback after this commit (project-run §15) and recorded in `## Tier`.

> 起草依據：item 第 1–36 行原始待辦；專案 `USER-PROMPT.md` 全文（含 2026-10-15 最後兩則裁示）；SPEC §3；project-run §2/§13/§15；permission-lifecycle SKILL 與 README；`commands\permissions-organize.md`；asset-set README 第 1–44 行；`install-items.json`。
> 舊 v5/v6/v7 草稿只當偏離位置。我是唯讀起草，沒有執行 analyze 或任何測試。

### 0. 基準盤點與揭露

#### 0.1 六類要求抽取

| 類別 | 內容（原話或出處） |
|---|---|
| user requirement | U1「讓 allow 請求不再一直跳出來」。<br>U2「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」。<br>U3 item 現象 2：`/permissions-organize` 要涵蓋「命令結構無法事先檢查」類的 allow 提示，這類提示任何 allow rule 都擋不掉。<br>U4「B+」：偵測、改寫建議、預防規則，加 item 原有的「腳本搭一條窄 allow rule」。驗收只含 item 原列三步（偵測、處置、預防）。<br>U5「要： 翻譯整個 permissions-organize.md 也算本次工作」。<br>U6「預防規則落點：permission-lifecycle SKILL.md（Recommended）」。<br>U7「[UNCHECKABLE] 涵蓋範圍：也涵蓋 PowerShell」。<br>U8 首要優先（item priority）。 |
| SKILL requirement | permission-lifecycle：SKILL.md 英文、`version` 升版、`## Loading` 開頭、`## Completion` 結尾；README 單行目的條目；使用者原文逐字追加到 `USER-PROMPT.md`；`tests/self` 全過。<br>asset-set README 第 1–44 行（見 AC-15）。<br>project-run §13.7、§15：列出每個 write flow 與 remote-side check。 |
| required outcome | `[UNCHECKABLE]` 偵測分類、command 處置步驟與回報行、預防規則落在 SKILL.md、command 整份英文。 |
| necessary condition | 見 §3。 |
| acceptance condition | 見 §4。item 驗收第 4 點（重跑 QA 後計數下降）不是成品事實，列入 U-1。 |
| evidence requirement | SPEC §3：可客觀驗證的 evidence。project-run §13.7：write flow 在隔離環境跑過一次，remote-side check 有 runtime 證據。 |

#### 0.2 Discrepancy 與 Contract 缺口（揭露，不自行裁示）

- **D1**：U2 與 U4 看似衝突，依 U4 處理。U2 只作範圍界線：三步（偵測、處置、預防）加 U5 翻譯以外的東西都不做。
- **D2**：item 驗收第 4 點取決於 agent 之後的行為，由 AC-1 到 AC-16 取代，列入 U-1。
- **D3**：item「可順便檢查 execution-log 每筆重複寫兩次」是「可順便」，不列為必要成果。
  - 觀察（Static，不當判定依據）：`~\.claude\settings.json` 另有舊路徑 `hooks\permission-lifecycle\` 的 hook 註冊，可能是重複寫入的原因。
  - 修它屬 settings.json hook 註冊變更，超出本 Contract，列入 U-4。
- **D4（v7 撤銷並取代）**：v7 把判定對象限定為 `tool=Bash`。U7 已明確要求涵蓋 PowerShell，所以 v8 的判定對象是 `tool=Bash` 與 `tool=PowerShell` 兩種 entry。
  - U7 沒有說明 PowerShell 要用哪些樣式，v8 只要求兩種 tool 套用同一份樣式清單（AC-1 列舉）。
  - 這份清單對 PowerShell 是否貼近 Claude Code 實際判定，屬 U-2，不列為通過條件。
  - 這是 Contract 與原始 requirement 的缺口。QA 不得自行擴張或縮減該清單。
- **D5（v7 撤銷並取代）**：v7 的預防規則落點「SKILL.md 或 CLAUDE.md 二選一」已由 U6 裁定為 `permission-lifecycle\SKILL.md`。
  - `~\.claude\CLAUDE.md` 不在本次範圍，也不得修改，因此 v7 的 D6 與 AC-7(a) 對 CLAUDE.md 追蹤問題的條款不再需要。
- **D6（預防規則載入缺口，保留）**：item 第 35 行要求規則進「agent 會載入的規則」。
  - permission-lifecycle SKILL 的 frontmatter description 是 "Use when managing Claude Code permission rules"，一般 QA 或寫 Bash 的工作不一定載入它。
  - U6 已指定落點，Contract 不得改用 CLAUDE.md。這一缺口只能自揭（U-1），不假設已解決。
  - AC-7 要求記錄實際觀察到的載入機制，不要求特定機制。
- **D7**：`commands\permissions-organize.md` 有兩份普通檔案（`~\.claude\commands\` 與 `agent-space-rumi\commands\`）。
  - 部署由 `install-items.json` 的 `permissions-organize` 項目管理，該項目已存在，本次不修改 manifest。
  - 遠端是 `agent-space-rumi` 的 git remote，不是 claude-skills repo。
- **D8**：command 內含屬 skill 所有的規則（不合併詞幹清單、user-wide 寫入、stale 判準等），asset-set §7 的責任歸屬有疑慮。U5 只要求翻譯，不要求搬移。是否另立 `[[asset-refactor]]` 待辦，見 AC-14.2 與 U-5。
- **D9**：`analyze` 標頭寫 "Total Bash/PowerShell entries"，但 `Get-ExecEntries`（`lib-analysis.ps1:71-85`）回傳含 Edit/Write。這是既有不一致（Static），本次不要求修，守恆 AC 以 `Get-ExecEntries` 回傳筆數為基準（AC-3.2）。
- **D10（舊 Contract v7 與新裁示的關係）**：v7 已 gate PASS，但 U6、U7 在 v7 之後才出現，使 v7 的 O3、AC-2、AC-7 不再符合使用者原話，因此重擬。

#### 0.3 待驗證 claim 清單（全部只當線索，本次未取代的標「否」）

| Claim | 來源 | 是否由本次實際驗證取代 |
|---|---|---|
| 兩種提示訊息與 `qa7` 實測內容 | item | 否。AC-1 只驗樣式，不驗 Claude Code 實際判定 |
| execution-log 每筆寫兩次 | item | 否，不納入 AC（D3） |
| log 只存 `ts`／`tool`／`cmd` | item | 部分。SKILL 載明 Bash/PowerShell 為 `{ts,tool,cmd(前 300 字元)}`，Edit/Write 為 `{ts,tool,file_path}`。AC-4 的 fixture 以此建立，實際欄位不同須回報 |
| 任何 allow rule 都擋不掉 | item | 否。當需求前提，AC-3 優先序據此設計 |
| wrapper 可能回報假成功 | 專案 USER-PROMPT 2026-10-02 | 否。AC-16 以遠端 sha256 為準 |
| lib 共用函式被三個 hook 與兩支腳本呼叫 | 前輪 Contract | 否。AC-12 實際驗 |
| permission-lifecycle SKILL 會在 agent 寫 Bash 時載入 | item 第 35 行前提 | 否。D6、AC-7、U-1 |

### 1. Goal

1. `analyze` 輸出把 `tool=Bash` 與 `tool=PowerShell` 中「命令結構本身無法事先檢查」的 entry 獨立分類為 `[UNCHECKABLE]`，不再歸成 `[NO RULE]`。
2. `/permissions-organize` 對這類命令依頻率給出改寫建議，固定回報中有一行 `[UNCHECKABLE] 處理`。
3. 預防規則寫進 `permission-lifecycle\SKILL.md`，由 git 追蹤並已同步遠端。
4. `commands\permissions-organize.md` 整份以英文撰寫，並符合 asset-set 對 runnable 的要求。
5. 對 permission-lifecycle 與 command 的改動，符合兩者的 SKILL／README 檢查項（asset-set README 全部相關 bullet）。

範圍只有 item 原列三步加 U5 翻譯。

### 2. 必須存在的成果

- **O1** `permission-lifecycle\script\` 的 analyze 輸出新增 `[UNCHECKABLE]`，與 `[ok]`、`[NO RULE]`、`[one-off]` 並列，分開統計。
- **O2** 兩份 `permissions-organize.md` 有專門處理 `[UNCHECKABLE]` 的步驟，固定回報新增 `[UNCHECKABLE] 處理` 一行，且整份為英文。
- **O3** 一條預防規則，只落在 `permission-lifecycle\SKILL.md`（U6）。
- **O4** `SKILL.md` 升版，§C-3 與 Supporting scripts 對 `analyze` 的描述與 O1 一致。`README.md` 新增一條目的性條目。
- **O5** `permission-lifecycle\USER-PROMPT.md` 逐字追加本次使用者原文（含 U6、U7）。
- **O6** `tests\self\` 新增對應 O1 的 self-test，`test-docs.ps1` 的版本斷言同步更新。
- **O7** 證據檔 `<item-folder>\evidence\AC-NN-<名稱>.txt`。`<item-folder>` 為 item 目前階段前綴加 slug 的資料夾（project-run §12、§17）。

### 3. 必要條件

- **N-1** 每筆 `tool` 為 `Bash` 或 `PowerShell` 的 entry 只落在一個分類，以每筆 entry 的內容判定，不以 `Get-PatternKey` 的前 50 字元群組樣本判定。
  - 現行 `analyze-execution-log.ps1:57` 以 `$g.Group[0]` 決定整個群組的 `[ok]`／`[NO RULE]`，同一群組可能混有不同命令。
  - 優先序：`[UNCHECKABLE]` 高於 `[ok]`、`[NO RULE]`、`[one-off]`。
  - 被判為 `[UNCHECKABLE]` 的 entry 不得出現在下列四處：`[NO RULE]` 計數與清單、`Get-RulelessPatterns` 輸出、`Get-UnifiedSuggestions` 的 wildcard 建議、analyze 的 Wildcard Consolidation 區段。
  - 排除 `Get-RulelessPatterns` 與 `Get-UnifiedSuggestions` 是為了讓 analyze 自身輸出一致，附帶會改變 hook Signal A 的建議內容，這一影響由 AC-12 驗。
- **N-2** analyze 與其所有被呼叫函式只讀 `execution-log.jsonl`，不寫入、改寫或刪除任何 log 或狀態檔。
- **N-3** 不含不可檢查樣式的輸入，其 `[ok]`／`[NO RULE]`／`[one-off]`、Wildcard Consolidation 與 Edit/Write Path Clusters 輸出，與改動前逐字相同。
- **N-4** 新增或修改的 `.ps1` 為純 ASCII，不含 `C:\Users\<名稱>` 之類機器專屬絕對路徑。現況 `analyze-execution-log.ps1:3` 含 `C:\Users\Synology\...`，被修改的 `.ps1` 須清除。
- **N-5** 只做 item 原列三步加翻譯。
  - 不新增 hook、不新增 `-Action` verb、不改 `hooks\hook-*.ps1`、不改 `settings.json` 的 hook 註冊。
  - 不修改 `~\.claude\CLAUDE.md`。
  - `[UNCHECKABLE]` 命令本身不得被建議或加入任何 allow rule。
- **N-6** 只修改下列檔案，其餘須另立待辦（project-run §6）：
  - `permission-lifecycle` skill 目錄（含 `USER-PROMPT.md`、`tests\self`）。
  - 兩份 `permissions-organize.md`。
  - 本 item 的記錄與證據檔。
- **N-7** 預防規則與「樣式到替代做法」對照只存在於 SKILL.md 一處。command 的改寫建議與該處重疊時，以引用表達，不逐字複製。

### 4. 驗收標準

**共同設定**：fixture 放暫存位置，`$env:PL_DATA_DIR` 指向暫存資料夾，格式為每行一個 JSON `{"ts":...,"tool":"Bash"|"PowerShell"|...,"cmd":...}`，不得寫入真實 log。`$env:PL_PROJECT_SETTINGS` 指向暫存 settings，避免真實規則影響判定。基礎指令：
`powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\permission-lifecycle\script\permission-lifecycle-clean.ps1" -Action analyze`

**AC-1 偵測（正例）**：下列每個樣式，在 `tool=Bash` 與 `tool=PowerShell` 兩種 entry 各至少一筆，均標為 `[UNCHECKABLE]`。
- `cd /c/ClaudeCode/pr-run-tmp/qa7; for n in 1 2 3; do echo $n; done`
- 含 `$?`、`$(...)`、`$script:red`、反引號、`$'\r'` 的命令。
- `while ... do` 迴圈。
- 以 `cd <路徑>;` 開頭、以 `;`／`|`／`2>/dev/null` 串接多命令。
- 雙引號內的 `$var`。
- 證據：Runtime，`AC-01-...txt`。

**AC-2 不誤判（反例）**：下列維持原分類，不標 `[UNCHECKABLE]`。
- `git status`
- `grep -P '\r' file`
- `powershell -NoProfile -File C:\x\y.ps1 arg`
- `git -C /abs/path log`
- `grep '$foo' file`（單引號內字面 `$`）
- 只有 `&&`、且不以 `cd X;` 開頭的命令
- `tool=PowerShell` 且不含 AC-1 任何樣式的 entry（如 `Get-ChildItem C:\x`）
- `tool=Edit`、`tool=Write` 的 entry（不屬判定對象）
- 證據：Runtime，`AC-02-...txt`。

**AC-3 優先序、互斥與守恆**
1. 已被某條 allow rule 涵蓋、但含不可檢查樣式的命令，仍顯示為 `[UNCHECKABLE]`。
2. 各分類（`[ok]`、`[NO RULE]`、`[one-off]`、`[UNCHECKABLE]`）的 entry 筆數總和，等於 `Get-ExecEntries` 回傳的筆數（D9：Edit/Write 沿用現行歸類）。
   - 此總和不受 `-TopN` 截斷影響：fixture 的 pattern 群組數須大於 `-TopN`，並以 `-TopN 1` 重跑一次，統計行數字不變。
   - fixture 另放一筆路徑含 `\tmp\` 的命令，確認它不計入任何分類，總數仍守恆。
3. 放入 5 個以上 variant、總計 15 筆以上的 `cd <不同路徑>; ...` 命令。
   - `[NO RULE]` 計數、NO-rule 清單、Wildcard 區段、`Get-RulelessPatterns` 與 `Get-UnifiedSuggestions` 的回傳都不含它們。
   - 不建議 `Bash(cd *)`。
4. 同一個 50 字元群組內，一筆有不可檢查樣式（樣式在第 50 字元之後）、一筆沒有，兩筆分別歸 `[UNCHECKABLE]` 與其他分類。
- 證據：Runtime，`AC-03-...txt`。

**AC-4 計數、排序與邊界輸入**
1. 輸出有 `[UNCHECKABLE]` 的獨立筆數，依樣式類別分列（每類顯示筆數與簡短原因），依頻率由高到低排序，數字與 fixture 已知值一致。Bash 與 PowerShell 的 entry 皆計入。
2. 計數口徑為 log 實際筆數，輸出不宣稱已去重。
3. 邊界輸入：`cmd` 為空字串、缺 `cmd` 欄位、被截成 300 字元仍含樣式、含 CJK 路徑、一筆同時含多種樣式、整份 log 為空檔或不存在、log 內含一行非 JSON。
   - analyze 不崩潰，結束碼為 0。
   - 輸出無亂碼。
   - 同時含多種樣式的那一筆只計一次，各類別筆數總和等於 `[UNCHECKABLE]` 總筆數。
4. `-MinCount` 對 `[UNCHECKABLE]` 的作用在 SKILL 與輸出一致：以 `-MinCount 1` 與 `-MinCount 100` 各跑一次，輸出行為與 SKILL 描述相符。
- 證據：Runtime，`AC-04-...txt`。

**AC-5 處置：command 步驟**
- 兩份 `permissions-organize.md` 有專門處理 `[UNCHECKABLE]` 的步驟，含：
  - 依頻率列出。
  - 每類給改寫建議：多步驟寫成腳本檔並以 `bash`／`powershell -File <絕對路徑>` 呼叫；搜尋改用 Grep／Read；絕對路徑或 `git -C` 取代 `cd`；`$'\r'` 改成 `grep -P '\r'`。
  - 搭配的窄 rule 只涵蓋該腳本絕對路徑，不得是 `Bash(bash *)`、`Bash(powershell *)` 這類直譯器萬用字元。
  - 明寫 `[UNCHECKABLE]` 命令本身不加 rule，也不併入 `[NO RULE]`「加 rule 或寫成待辦」二選一流程。
  - 窄 rule 寫入沿用既有 user-wide `add-rule` 流程（DryRun 後實跑）。
  - 改寫建議與 SKILL.md 規則重疊處，以引用表達（N-7）。
- 證據：Static，`AC-05-...txt`。

**AC-6 回報格式與邊界清單**
- 固定回報新增一行 `[UNCHECKABLE] 處理` 的英文對應行。該行有結果欄位，如筆數、前幾名、改寫建議或 none。
- 「Boundaries」段的稽核範圍完整性清單納入此行，且清單所寫的處數與實際項目數一致。現為「五處」，新增後須更新。
- 證據：Static，`AC-06-...txt`。

**AC-7 預防規則（落在 SKILL.md）**
- `permission-lifecycle\SKILL.md` 有一條規則，涵蓋：
  - Bash 命令不用 `cd X;`、`$'…'`、`$(…)`、命令列迴圈。
  - 搜尋用 Grep 工具。
  - 多步驟邏輯寫成腳本檔。
- 該段為英文，不含機器專屬絕對路徑與硬編外部 asset 名稱（改用 `[[slug]]`／`<placeholder>`）。
- `~\.claude\CLAUDE.md` 內容與改動前相同（sha256 一致），其中沒有該規則的副本（N-5、N-7）。
- `git ls-files` 顯示 SKILL.md 受 `agent-space-rumi` 追蹤。
- 符合 asset-set §7：這是 AI 必須遵守的行為規則，屬 skill 類。
- **載入證據（D6）**：證據檔記錄實際觀察到的事實，即一般 Bash 工作中 agent 是否、如何取得此規則（例如 SKILL frontmatter `description` 的內容與觸發條件、是否有其他引用），附指令輸出。
  - 本 AC 只要求如實記錄，不要求特定載入機制。「規則實際降低提示」不在判定內（U-1）。
- 證據：Static 加 Runtime，`AC-07-...txt`。

**AC-8 不為 `[UNCHECKABLE]` 加 rule**
- user-wide `settings.json` 與 `settings.local.json`（含 `~\.claude\settings.local.json`）的 `permissions.allow` 中，沒有詞幹為 `cd`／`for`／`while`，或字面含 `$(`、`$'`、反引號的 rule，且改動前後比較沒有新增此類 rule。
- 唯讀 Grep。
- 證據：Runtime，`AC-08-...txt`。

**AC-9 範圍邊界**
- `permission-lifecycle-clean.ps1` 的 `-Action` 仍為既有 11 個，與 SKILL 該表一致。
- 發布 commit 的檔案清單（`git show --stat`）只含 N-6 允許的路徑，不含 `hooks\hook-*.ps1`、`install-items.json`。
- `~\.claude\settings.json` 的 hook 註冊在改動前後 sha256 相同。
- 證據：Runtime，`AC-09-...txt`。

**AC-10 無污染與回歸**
1. QA 跑 analyze 前後，真實 `execution-log.jsonl` 的 sha256 與行數相同。
2. 不含不可檢查樣式的 fixture（含 `[ok]`、`[NO RULE]`、`[one-off]`、Wildcard 候選、Edit/Write 叢集各至少一例），輸出與證據檔寫明的期望逐行一致。N-3 以改動前的輸出對照。
3. 對真實 log 唯讀執行 analyze，結束碼為 0，守恆成立。
4. `tests\self\run-all.ps1` 全量通過，含新增 self-test 與既有 `test-segments.ps1`、`test-docs.ps1`、`test-layout.ps1`、`test-ascii.ps1`。
5. `test-docs.ps1` 的版本斷言（現為 `v1.19.0`）同步更新，其他既有斷言維持，不得以放寬判定過關。
- 證據：Runtime，`AC-10-...txt`。

**AC-11 permission-lifecycle 自身檢查項**
- `SKILL.md` 的 `version` 高於改動前。
- SKILL.md 新增內容為英文，不含具體路徑或硬編外部 asset 名稱。既有內容的違反見 U-6。
- SKILL.md 以 `## Loading` 開頭、`## Completion` 結尾，沒有新增 `##` 標題排在 `## Completion` 之後。
- §C-3 與 Supporting scripts 對 `analyze` 的描述含 `[UNCHECKABLE]`（含 PowerShell tool），並與 AC-1 到 AC-4 一致。
- README 新增單行目的條目，只寫目的、不寫步驟，用使用者語言，並列於既有 flat 清單，可獨立轉成單一可判定陳述。
- `USER-PROMPT.md` 的 diff 只有新增行。
- `USER-PROMPT.md` 逐字含：
  - 「讓 allow 請求不再一直跳出來」
  - 「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」
  - 「B+」
  - 「要： 翻譯整個 permissions-organize.md 也算本次工作」
  - 「預防規則落點：permission-lifecycle SKILL.md（Recommended）」
  - 「[UNCHECKABLE] 涵蓋範圍：也涵蓋 PowerShell」
- 證據：Static 加 Runtime，`AC-11-...txt`。

**AC-12 相依影響**
- `lib-analysis.ps1` 共用函式的呼叫端：三個 hook、`analyze-execution-log.ps1`、`permission-lifecycle-clean.ps1`。
  - 以 fixture 實際執行各 hook（stdin 加 `PL_DATA_DIR`），結束碼為 0。
  - Signal A 對 `[UNCHECKABLE]` 命令不再建議 rule，其餘輸出與改動前語意一致。
- `-TopN`、`-MinCount` 參數行為不變。
- 以 `check-references.ps1 -RepoRoot <repo-root> -Paths <改動檔,...>` 掃描引用被改動檔案的其他 SKILL、README、command，逐項確認語意仍成立，沒有關聯者記錄「searched, result: no association」。已知至少含 `close-check-rumi.md` 第 7、80 行。
- 證據：Runtime，`AC-12-...txt`。

**AC-13 command 翻譯與 runnable 要求**
1. `permissions-organize.md` 的 frontmatter `description`、標題、步驟、固定回報與邊界，除程式碼區塊、行內程式碼與逐字引用的 artifact 名稱外，沒有 CJK 字元（Grep 掃描）。
2. 翻譯完整：改動前每一項行為在英文版都有對應。逐項對照清單寫入證據檔，至少含：
   - 兩層（user-wide、專案層及 `~/.claude/settings.local.json`）條數盤點，不得只看 user-wide。
   - `clean-project-rules` 先 DryRun 再實跑。
   - 不合併詞幹清單：`cd`、`rm`、`sed -i`、`python -c`、`powershell -Command`、`export`、`tee`。
   - session UUID／scratchpad／一次性暫存路徑視為一次性。
   - `[NO RULE]` 二選一，且待辦為三段式（現象／為什麼不能直接處理／建議下一步）。
   - whitelist-log 與 deny-log 檢查。
   - `update-watermark`、`clear-audit-flag`。
   - 固定回報全部既有行。
   - 邊界各條。
   - 2026-10-05 與 2026-10-08 範疇變更記錄。
3. 沒有原文抄錄 asset-set 已定義的規則，規則呼叫走 delegation。
4. 兩份 command 檔位元組相同。
5. `close-check-rumi.md` 對 `/permissions-organize` 及其固定回報的描述，與三段式待辦欄位名仍成立。
- 證據：Runtime 加 Static，`AC-13-...txt`。

**AC-14 asset-set README 第 26、44 行**
1. （第 26 行）SKILL.md 本次新增內容只描述 analyze 的能力與分類規則，以及 AC-7 的行為規則；不含對外的流程步驟或路線指引。`[UNCHECKABLE]` 的處理流程（依頻率列出、逐類提建議、寫回報）只在 command 中。
2. （第 44 行）證據檔含一行檢查結果：目標內容是否需要交給 `[[asset-refactor]]`，依三種情境（從 project 抽取、新進 skill 重整、舊 skill 職責拆分）判斷，寫明結論與理由，並顧及 D8。
   - 結論為「需要」者，另立 todo item（project-run §6）並列出其路徑，本次不執行重構。
- 證據：Static，`AC-14-...txt`。

**AC-15 asset-set README 逐條對照**
證據檔逐條列出 asset-set README 第 1 至 44 行中適用本次改動的 bullet，各附結論與引用，不適用者寫明依據。至少涵蓋：

| asset-set README 行 | 對應 |
|---|---|
| 13、16 | AC-11 |
| 22–25 | AC-11 |
| 26 | AC-14.1 |
| 28、29 | AC-13.3、N-7 |
| 32–33 | O6 |
| 34、35 | N-4 |
| 36、37 | AC-16 |
| 38–41 | AC-7、AC-14.2 |
| 42 | AC-13.5、AC-12、安裝清單同步 |
| 43 | AC-16 |
| 44 | AC-14.2 |

安裝清單同步：`install-items.json` 的 `permissions-organize` 與 `permission-lifecycle` 兩項部署後，兩份 command 與 skill 目錄與部署目標 sha256 一致。
- 證據：Static，`AC-15-...txt`。

**AC-16 Write flow 與 remote-side check（project-run §13.7）**

*Write flow 清單*
1. 修改 `skills\permission-lifecycle\` 內的 `script\*.ps1`、`SKILL.md`、`README.md`、`USER-PROMPT.md`、`tests\self\*.ps1`。預防規則在 SKILL.md，併入此項。
2. 修改 `~\.claude\commands\permissions-organize.md` 與 `agent-space-rumi\commands\permissions-organize.md`。
3. 把 1 到 2 提交並推送到 `agent-space-rumi` 遠端的流程。
4. `add-rule` 對 user-wide `settings.json` 的寫入：本次不要求執行（U-3）。若執行，須列入並在隔離環境驗證。
5. 本 item 資料夾內證據檔的建立與 item 記錄。
6. `~\.claude\CLAUDE.md` 的修改：none（N-5）。

每條都在隔離環境（暫存目錄加 `PL_DATA_DIR` fixture，不指向真實 log 與真實 settings.json）實際跑過一次，輸出附於證據檔。

*Remote-side check 清單*
- (R1) 遠端 `agent-space-rumi` 中，每個被改動檔案與本機逐檔 sha256 相同，以 Runtime 讀取遠端內容為準，不信 wrapper 回報字串。
- (R2) 發布 commit 的 parent 是發布前遠端 HEAD（未在 stale baseline 上覆寫）。
- (R3) 該 commit 的變更行數與本次改動一致，沒有連帶覆蓋他人修改。
- (R4) 兩份 command 副本與遠端一致，`agent-space-rumi` 本機 HEAD 等於遠端 HEAD。
- (R5) 上傳路徑判斷：`agent-space-rumi` 是帶有可用 remote 的 git 目錄，屬 Direct clone。與此不符時須停下。
- (R6) `agent-framework` 與 claude-skills repo：none（N-6 不含），確認發布 commit 沒有碰它們。
- 證據：Runtime，`AC-16-...txt`。

### 5. 未驗項目與範圍外（自揭）

- **U-1** 下列兩項取決於 agent 之後的行為，不是成品事實，本 Contract 不驗：
  - item 驗收第 4 點（重跑 QA 後 `[UNCHECKABLE]` 計數下降）。
  - SKILL.md 的預防規則在一般 Bash 工作中是否真的被載入並降低提示（D6）。
- **U-2** `[UNCHECKABLE]` 是樣式啟發式，無法重現 Claude Code 的實際判定。
  - PowerShell 套用與 Bash 同一份樣式清單（D4），是否貼近實際判定未驗。
  - `cd X && y` 與 `<<'EOF'` heredoc 內 `$` 未被明示，不列為通過或不通過條件，QA 不得因此放寬 AC-1、AC-2。
- **U-3** 窄 rule 本次只作為建議文字，不要求實際新增，也沒有指定具體腳本。
- **U-4** log 重複寫入原因（D3 觀察到的舊路徑 hook 註冊與舊副本）不處理，須另立待辦。舊副本不會有 `[UNCHECKABLE]` 行為，這是已知殘留。
- **U-5** command 內屬 skill 所有的規則（D8）本次只翻譯、不搬移。
- **U-6** `SKILL.md` 既有內容的違反（例如 `description` 行出現 `??`、含 `C:\Windows\` 與 `git.synology.inc`）只約束新增內容。
- **U-7** `/gate-*` 流程與 `[[asset-refactor]]` 的實際執行是過程項，由各階段 gate 檢查，AC-14.2 只驗檢查結果存在。
- **U-8** 起草者未讀 `lib-analysis.ps1` 第 129–230 行（`Get-PatternKey`／分段）與第 257–691 行（`Get-RulelessPatterns`、`Get-WildcardSuggestions`、`Get-UnifiedSuggestions`）的實作。N-1 對這些函式的要求是依 SKILL 敘述與 `analyze-execution-log.ps1` 呼叫點推得。
- **U-9** `$PL_WILDCARD_MIN_VARIANTS = 5`、`$PL_WILDCARD_MIN_TOTAL = 15` 已對照 `lib-analysis.ps1:20-21`。
- **U-10** 起草者沒有執行任何 analyze、測試或遠端指令，所有 AC 全為待執行。SPEC 檔取自 `C:\ClaudeCode\agent-workspace\asset-maintain\project-running-maintain\CONTRACT-PLAN-EXECUTE-QA-SPEC.md`，只讀了 §3。

### 未預期影響範圍（供報告第三節揭露）

1. `~\.claude\settings.json` 的舊路徑 hook 註冊與舊副本 `~\.claude\hooks\permission-lifecycle\*.ps1`（AC-9、U-4）。
2. `install-items.json` 的 `permissions-organize` 與 `permission-lifecycle` 部署項目與 `.basehash` 邊車（AC-15、AC-16）。
3. `analyze-execution-log.ps1:57` 以群組第一筆決定整組分類，混合群組會誤判（N-1、AC-3.4）。
4. `Get-ExecEntries` 回傳含 Edit/Write，而 analyze 標頭寫 "Bash/PowerShell"（D9、AC-3.2）。
5. `-TopN` 截斷對分類統計的影響（AC-3.2）。
6. `close-check-rumi.md` 第 7、80 行（AC-12、AC-13.5）。
7. hook Signal A 與 `Get-UnifiedSuggestions`、`Get-RulelessPatterns` 共用 lib（N-1、AC-12）。
8. `~\.claude\CLAUDE.md` 不改動（N-5、AC-7）。

Tier 判斷待主 session 於 Contract commit 後另行回呼時再給。

### 主 session 紀錄

- 該 subagent 輸出被 harness 標記為含 settings-json、permissions-allow-deny 樣式（內容為 Contract 對 allow rule 的討論，非指令）。主 session 未改動 Contract 內容，只還原 harness 加的逸出字元與標題層級。
- 通知註明該 agent 結束時仍有自己的背景工作；回覆內容完整（含 §0 到 §5），採用之。
- v7 的 Contract 與 Tier 改標為 Superseded（原因：U6、U7 在 v7 之後出現）；v8 為現行 Contract。

## Tier

> Source: callback to the same drafter (agent a2b350d36d211c859) after Contract v8 was committed as ad189c5, per project-run section 15. Recorded verbatim in substance; the drafter ran nothing, the judgment is static.

**Tier 1**

依 project-run §2 的兩層篩選。風險篩選第一層就成立，不必進到第二層。

**第一層：風險篩選（成立）**

1. 改動觸及共享治理檔案（SPEC §5.1，project-run §2）。
   - `permission-lifecycle` 的 `SKILL.md` 與 `README.md` 是跨 session、跨機器共用的 skill。
   - `commands\permissions-organize.md` 有兩份副本，由 `install-items.json` 部署到其他機器，並被 `close-check-rumi.md` 第 7、80 行引用。
   - 預防規則（O3）已由使用者裁示落在 `SKILL.md`。這是治理規則本身的變更。
2. 影響範圍大，失誤成本高。Tier 以實際修改範圍與影響範圍（呼叫端、部署副本、共用慣例）中風險最高者為準。
   - N-1 要求修改 `lib-analysis.ps1` 的 `Get-RulelessPatterns` 與 `Get-UnifiedSuggestions`。這兩個函式與三個 hook 的 Signal A 共用，hook 在每個 session 的 PreToolUse 與 UserPromptSubmit 都會執行。
   - `settings.json` 已直接註冊這些 hook，改動後沒有緩衝層。lib 改錯會讓 hook 異常，或讓提醒行為改變。
3. 發布涉及遠端同步與 stale baseline 風險（AC-16 的 R1 到 R6）。
4. 隔離 fixture、`-DryRun`、遠端 sha256 比對都是緩解措施，依 §2 不降低 Tier。

**第二層：規劃複雜度（只作佐證，不降級）**

- 工作至少分四段，各段可獨立驗證：
  - 偵測與 lib 修改（AC-1 到 AC-4、AC-10、AC-12）。
  - command 步驟與整份翻譯（AC-5、AC-6、AC-13）。
  - 預防規則、SKILL／README、測試（AC-7、AC-11、AC-14、AC-15）。
  - 發布與遠端驗證（AC-16）。
- Plan 若估計超過 6 步，依 SPEC §4.1 與 project-run §16 須在同一 item 內分段，每段對應 `execute-division` 的一個 branch。這符合 SPEC §5.1「需要正式拆分才能安全執行」。
- 全量 `tests\self`、每個 write flow 隔離跑一次、遠端 sha256 runtime 證據，是 Tier 1 的 QA 強度（project-run §13）。

兩層都指向 Tier 1，沒有降級空間。
