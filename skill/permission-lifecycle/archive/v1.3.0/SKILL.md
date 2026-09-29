---
name: permission-lifecycle
description: Claude Code permission rule 生命週期管理：Script Gateway、破壞性操作 hard-deny（PreToolUse 硬強制）、規則快照、無 rule 重複指令偵測
---

# permission-lifecycle

讓 allow 提示不中斷工作，並維持規則庫的健康狀態。由三個機制組成：

| 子系統 | 機制 | 作用 |
|--------|------|------|
| A. Script Gateway | SOP + 行為規範 | 把重複 Bash 操作引導進 `work-script/`，靠 blanket rule 覆蓋 |
| B. 破壞性操作 hard-deny | PreToolUse hook（硬強制）+ 行為規範 | 破壞性操作在到達 allow-once/always 提示**之前**就被 deny，Claude 改走替代路徑 |
| C. 快照 & 無 rule 重複指令偵測 | SessionStart hook + UserPromptSubmit hook | 每天記錄規則快照；偵測「重複出現但沒有 allow rule」的指令並提醒 |

> **命名誠實聲明**：本 SKILL 不做、也做不到「allow-once 計次」。PreToolUse hook 在權限提示**之前**執行，任何 hook 都無法得知使用者按了「allow once」還是「always allow」（實測驗證，2026-07-23）。因此 C 子系統改用**可行的代理訊號**：「某指令重複出現、卻沒有對應 allow rule」——這通常就代表使用者一直在手動按 allow。詳見下方 §C 與 Hook 參考。

---

## A. Script Gateway SOP

**原則**：任何重複的 Bash 操作都應寫成 script，放進 `C:\ClaudeCode\work-script\<domain>\`。

**何時轉成 script**：
- 同一個 Bash 指令在本 session 重複出現 > 1 次
- 已知是固定操作（SSH 到固定主機、固定路徑的 git 操作等）
- 手動 allow 過 1 次的操作，如果以後還會用到

**步驟**：
1. 建立 `C:\ClaudeCode\work-script\<domain>\<name>.ps1`
2. 封裝操作邏輯
3. 呼叫方式：`powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\..."` → 被 blanket rule 覆蓋，不需另外 allow

**已有 blanket rules（不需再加）**：
```
Bash(powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\*)
Bash(ssh *)
Bash(scp *)
```

---

## B. 破壞性操作 hard-deny（行為規範，Claude 必須遵守）

以下操作**不能永久 allow**。**Claude 不得嘗試直接執行，必須主動改走替代路徑。**
`hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。

### 破壞性 Bash 操作

| 危險操作 | 替代做法 |
|---------|---------|
| `rm -rf`、`rm -r` | 說明意圖，輸出要刪除的路徑清單，讓使用者自行執行 |
| `del /f /s`、`rmdir /s /q` | 說明意圖，讓使用者自行執行 |
| `git reset --hard`、`git restore .`、`git checkout -- .` | 說明意圖，讓使用者自行執行 |
| `git clean -f`、`git clean -df` | 先 `git clean -n` 列出影響，讓使用者確認再執行 |
| `git push --force`、`git push -f` | 說明意圖，讓使用者自行執行 |
| `git branch -D`（強制刪除分支） | 說明意圖，讓使用者自行執行 |

### 寫入 project 範圍外的路徑

| 危險操作 | 替代做法 |
|---------|---------|
| Write/Edit 到 `C:\Windows\`、`C:\Program Files\`、`C:\ProgramData\` | 改寫 script 到 `work-script/`，讓使用者執行 |
| 寫入遠端主機（非透過已允許 script） | 改走 `reference-claude-skills-host` memory 的 scp/ssh 模板 |

> hook 的 pattern 比對會**先剝掉引號內容**再判斷，所以指令裡「只是提到」危險字（如 `echo "never run rm -rf"`）不會被誤擋。

---

## C. 快照 & 無 rule 重複指令偵測

### C-1. 每日規則快照（自動）
`hook-session-start.ps1` 每天把 `~/.claude/settings.json` 的 allow 清單記一筆到 `rule-log.jsonl`，並在規則數量比上次稽核 watermark 多超過門檻時，**寫入 `pending-audit.json` 稽核旗標**（由 `hook-userpromptsubmit-analysis-check.ps1` 讀取後，統一透過 `todo-management` SKILL 加 TODO — v1.3.0 起不再直接呼叫已刪除的 `todo-manager.ps1`）。

### C-2. 無 rule 重複指令偵測（自動）
`hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
`hook-userpromptsubmit-analysis-check.ps1` 每天最多一次，同時處理兩個 signal：
- **Signal A**：指令 pattern **重複 ≥ 3 次且無對應 allow rule**
- **Signal B**：`pending-audit.json` 存在（來自 C-1）

任一 signal 觸發即注入提醒，**請 Claude 透過 `todo-management` SKILL 加 TODO 條目（分類 `[maintenance]`）**，不在對話中催促當下加 rule。加完後 Signal B 需由 Claude 刪除 `pending-audit.json`，下次 SessionStart 若仍超標會重新寫入。

### C-3. 稽核流程（收到 TODO 或提醒時執行）

**讀取現狀**
```powershell
# 規則快照最近 20 筆
Get-Content "C:\ClaudeCode\work-script\permission-lifecycle\rule-log.jsonl" |
  Select-Object -Last 20 | ForEach-Object { $_ | ConvertFrom-Json }

# 重複但無 rule 的指令 pattern（詳細報告）
powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\analyze-execution-log.ps1"
```

**判斷 stale rules**
- 某條 rule 在最近 20 筆快照都出現 → 依然活躍
- 某條 rule 在最近 20 筆快照中**完全沒出現** → stale 候選，建議移除

**稽核步驟**
1. 讀快照 log 找 stale 候選；讀 analyze 報告找 `[NO RULE]` 的重複 pattern
2. 對 stale：評估是否仍需要 → 移除確認不再用的 rule
3. 對 `[NO RULE]` 重複 pattern：加 allow rule、或包成 work-script
4. 更新 watermark：
   ```powershell
   $count = (@(Get-Content "$env:USERPROFILE\.claude\settings.json" | ConvertFrom-Json).permissions.allow).Count
   @{count=$count; date=(Get-Date -Format 'yyyy-MM-dd')} |
     ConvertTo-Json | Set-Content "C:\ClaudeCode\work-script\permission-lifecycle\watermark.json" -Encoding UTF8
   ```
5. 若本次稽核是被 Signal B 觸發（`pending-audit.json` 存在），完成後刪除該檔：
   ```powershell
   Remove-Item "C:\ClaudeCode\work-script\permission-lifecycle\pending-audit.json" -ErrorAction SilentlyContinue
   ```

---

## Hook 完整參考

> 這一節讓「只讀 SKILL、沒開過 .ps1」也能完全理解每個 hook 在做什麼、放哪、輸入輸出長怎樣。全部 script 都以 `exit 0` 靜默失敗，確保壞掉的 hook 不會卡住 session。全部路徑寫死在 `C:\ClaudeCode\work-script\permission-lifecycle\`（本機值，換機器要改）。

### Hook 1 — `hook-session-start.ps1`

| 欄位 | 內容 |
|------|------|
| **目的** | 每日快照 allow 規則清單 + 規則數量超標時寫稽核旗標 |
| **觸發** | `SessionStart`（每次 session 開始） |
| **完整邏輯** | 1) 讀 `~/.claude/settings.json` 的 `permissions.allow`，算 `currentCount`。 2) 若 `rule-log.jsonl` 今天還沒記過（比對最後一筆的 `date`），append 一筆 `{date, ts, count, rules[]}`。 3) 讀 `watermark.json` 的 `count`，算 `delta = currentCount - watermark`；`delta < 10` 就結束。 4) `delta >= 10` → 覆寫 `pending-audit.json`（`{ts, currentCount, watermark, delta, threshold}`），由 UserPromptSubmit hook 讀取後統一透過 `todo-management` SKILL 加 TODO。 |
| **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-session-start.ps1` |
| **I/O 契約** | 輸入：SessionStart 的 stdin（本 hook 不解析）。輸出：無 stdout（純副作用：寫 log／寫旗標）。 |
| **產物** | `rule-log.jsonl`（每日快照）、`pending-audit.json`（稽核旗標，v1.3.0 起） |

### Hook 2 — `hook-pretooluse-block.ps1`

| 欄位 | 內容 |
|------|------|
| **目的** | (Job 1) 硬 deny 破壞性操作；(Job 2) 記錄每次 Bash/PowerShell 請求供分析 |
| **觸發** | `PreToolUse`，matcher `""`（所有工具）；在權限評估**之前**執行 |
| **完整邏輯** | 1) 讀 stdin JSON，取 `tool_name`／`tool_input`。 2) **Job 1**：若 `Bash`，取 `command`，**先剝掉引號內容**得 `$scan`（`-replace '"[^"]*"',''` 再 `-replace "'[^']*'",''`），對 `$scan` 比對破壞性 pattern（rm -rf、del /f、git reset --hard、git restore .、git clean -f、git push --force、git branch -D）。若 `Write` 且 `file_path` 落在 `C:\Windows\`／`Program Files`／`ProgramData\`，也標記。 3) 命中 → 輸出 deny JSON 並 `exit 0`（工具不執行）。 4) **Job 2**：未命中且工具是 Bash/PowerShell → append 一筆 `{ts, tool, cmd(前120字)}` 到 `execution-log.jsonl`。 |
| **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
| **I/O 契約** | 輸入 stdin：`{"tool_name":"Bash","tool_input":{"command":"..."}}`。輸出（deny 時）到 stdout：<br>`{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"[permission-lifecycle] BLOCKED -- ..."}}`<br>（legacy `{"decision":"block","reason":...}` 在 2026-07 版仍有效但已 deprecated，本 hook 用文件建議格式。）不 deny 時無 stdout。 |
| **產物** | `execution-log.jsonl`（每筆 Bash/PowerShell 請求） |

### Hook 3 — `hook-userpromptsubmit-analysis-check.ps1`

| 欄位 | 內容 |
|------|------|
| **目的** | 偵測兩個 signal，注入請 Claude 透過 `todo-management` SKILL 加 TODO 的提醒（**不是** allow-once 計次，見下） |
| **觸發** | `UserPromptSubmit`（每次使用者送出訊息） |
| **完整邏輯** | 1) **Gate 1 每日 flag**：`analysis-reminded-<date>.flag` 存在 → 結束（不重複打擾）。 2) **Signal A**（成長 gate 過關才跑）：讀 `execution-log.jsonl` 行數，跟 `analysis-check-state.json` 的 `lastLineCount` 比；有長就 dot-source `lib-analysis.ps1` 呼叫 `Get-RulelessPatterns -MinCount 3`，有結果就組一段 TODO 條目描述（列前 5 個 pattern）。無論成長 gate 是否過關都先把目前行數寫回 state。 3) **Signal B**：`pending-audit.json` 存在 → 組一段 TODO 條目描述（含 delta / current / watermark / threshold）。 4) 若 Signal A + Signal B 皆無 → 結束。 5) 有任一 signal → 組合訊息、寫今日 flag、`Write-Output` 提醒。 |
| **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-userpromptsubmit-analysis-check.ps1` |
| **I/O 契約** | 輸入：UserPromptSubmit 的 stdin（本 hook 不解析）。輸出到 stdout（會被注入 Claude context）：<br>`[permission-lifecycle] Detected rule-hygiene issues. Please add the following item(s) as TODO via the todo-management SKILL (category [maintenance]):`<br>接一或多個 `Item - Title / Body` 區塊。無命中時無 stdout。 |
| **產物** | `analysis-check-state.json`（`lastLineCount`）、`analysis-reminded-<date>.flag`（每日去重旗標） |

> **為什麼不是 allow-once 計次**：PreToolUse hook 在權限提示前跑，永遠看不到使用者按了 allow-once 還是 always。所以改用代理：`Get-RulelessPatterns` 找「重複出現、卻無對應 allow rule」的指令——這就是「一直被手動放行」的最佳可觀測近似。

### 支援 script（非 hook）

| Script | 用途 |
|--------|------|
| `lib-analysis.ps1` | 共用函式庫：`Get-ExecEntries` / `Get-AllowRules` / `Get-PatternKey` / `Test-PatternCovered` / `Get-RulelessPatterns`。**只定義函式、載入無副作用**，供 hook 與 analyzer dot-source，確保 pattern↔rule 比對邏輯只有一份、不飄移。 |
| `analyze-execution-log.ps1` | 手動跑的詳細報告：列 top-N pattern，各標 `[ok]`／`[NO RULE]`／`[one-off]`。參數 `-TopN`（預設 25）、`-MinCount`（預設 3）。 |

---

## 從零安裝

### 步驟

1. **放 script**：把以下檔案放進 `C:\ClaudeCode\work-script\permission-lifecycle\`
   （換機器時，把所有 script 開頭寫死的 `C:\ClaudeCode\work-script\permission-lifecycle` 換成該機路徑）：
   - `hook-session-start.ps1`
   - `hook-pretooluse-block.ps1`
   - `hook-userpromptsubmit-analysis-check.ps1`
   - `lib-analysis.ps1`
   - `analyze-execution-log.ps1`

2. **確認 blanket allow rule**（`~/.claude/settings.json` 的 `permissions.allow`）至少要有：
   ```
   Read(C:\ClaudeCode\work-script\*)
   Write(C:\ClaudeCode\work-script\*)
   Edit(C:\ClaudeCode\work-script\*)
   Bash(powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\*)
   ```

3. **註冊 hooks**：把下面這段合併進 `~/.claude/settings.json` 的 `hooks`（若已有同事件的其他 hook，加進其 `hooks` 陣列即可，不要整段覆蓋）：
   ```json
   "hooks": {
     "SessionStart": [
       { "hooks": [
         { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-session-start.ps1\"" }
       ] }
     ],
     "PreToolUse": [
       { "matcher": "", "hooks": [
         { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
       ] }
     ],
     "UserPromptSubmit": [
       { "matcher": "", "hooks": [
         { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-userpromptsubmit-analysis-check.ps1\"" }
       ] }
     ]
   }
   ```

4. **重開 session** 讓 hooks 生效。

### 驗證安裝

```powershell
# (a) hooks 有沒有註冊
(Get-Content "$env:USERPROFILE\.claude\settings.json" -Raw | ConvertFrom-Json).hooks.PSObject.Properties.Name

# (b) PreToolUse 硬 deny 真的擋得住 —— 應輸出含 "permissionDecision":"deny" 的 JSON
'{"tool_name":"Bash","tool_input":{"command":"git reset --hard HEAD"}}' |
  powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"

# (c) 分析可跑 —— 應印出分析報告
powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\analyze-execution-log.ps1"
```
（在真實 session 裡，(b) 那類指令會被 harness 直接擋下並回 deny 原因——那就是端到端生效的證明。）

---

## 限制

- 只追蹤 user-level rules（`~/.claude/settings.json`），不追蹤 project-level `settings.local.json`。
- pattern↔rule 比對是**寬鬆子字串 heuristic**（`Test-PatternCovered`）：可能誤判覆蓋或漏判，稽核時仍需人工判斷。
- 破壞性 pattern 比對用 quote-strip 去誤判，代價是「把危險指令整段塞進引號」的極端情況會漏擋——行為規範（§B）才是主防線，hook 只是保底。
- 「無 rule 重複指令」是 allow-once 的**代理訊號**，不是精確計次（原理上不可能，見上）。
- 全部路徑為本機值，換機器需一併調整 script 內與 settings.json 的路徑。
