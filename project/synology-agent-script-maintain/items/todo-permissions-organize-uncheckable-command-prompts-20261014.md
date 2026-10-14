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
