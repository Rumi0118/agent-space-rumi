---
name: permission-lifecycle
description: Claude Code permission rule 生命週期管理：問題分類、Script Gateway、主動 allow rule、Allow-once 攔截、執行 log 分析、規則快照與稽核
---

# permission-lifecycle

讓 allow 提示不中斷工作，並維持規則庫的健康狀態。

---

## 載入時必做：驗證安裝

**每次此 SKILL 被載入，Claude 必須立即執行以下驗證，不需等使用者要求：**

1. 讀取 `~/.claude/settings.json` 的 `hooks` 區塊
2. 確認以下 hooks 存在：
   - `SessionStart` → `hook-session-start.ps1`
   - `PreToolUse` → `hook-pretooluse-block.ps1`
   - `UserPromptSubmit` → `hook-userpromptsubmit-analysis-check.ps1`
3. 確認以下 scripts 存在於 `C:\ClaudeCode\work-script\permission-lifecycle\`：
   - `hook-session-start.ps1`
   - `hook-pretooluse-block.ps1`
   - `hook-userpromptsubmit-analysis-check.ps1`
   - `analyze-execution-log.ps1`
4. 任何缺失項目 → 立即補充，並告知使用者補了什麼

---

## 問題分類與對應解法

| 問題類型 | 特徵 | 正確解法 |
|---------|------|---------|
| 重複操作 | 每次幾乎相同的指令反覆出現 | Script Gateway → 包成 script，走 blanket rule |
| 已知安全類別 | 參數每次不同，但操作類別固定（如：SSH 到同一主機） | 主動加 category-level allow rule |
| 真正一次性操作 | 不會再重複，allow-once 是正確行為 | 接受手動 allow，不需處理 |

> allow-once 操作定義上就是一次性的。「累積 allow-once 次數再建議 script」路線無效，不要走這個方向。

---

## A. Script Gateway SOP

**原則**：重複的 Bash/PowerShell 操作應封裝成 script，放進 `C:\ClaudeCode\work-script\<domain>\`。

**何時轉成 script**：
- 同一個指令在本 session 重複出現 > 1 次
- 已知是固定操作（相同參數、相同目的地的固定流程）

**步驟**：
1. 建立 `C:\ClaudeCode\work-script\<domain>\<name>.ps1`
2. 封裝操作邏輯
3. 呼叫：`powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\..."` → 被 blanket rule 覆蓋，不需另外 allow

---

## B. 主動 Allow Rule（已知安全類別）

**原則**：操作類別已知安全但參數每次不同，主動加 category-level allow rule，不等它反覆出現。

**何時加**：
- 操作目標固定，查詢內容每次不同
- 操作類型明確安全（無破壞性、不涉及系統路徑）
- 已出現過一次 allow 提示，確認以後還會發生

**加法**：編輯 `~/.claude/settings.json`，在 `permissions.allow` 加入 pattern，例如：
```json
"PowerShell(& ssh * rumi725p.synology.me *)"
```

---

## C. 執行 Log 分析（收到分析提醒時執行）

`hook-userpromptsubmit-analysis-check.ps1` 在執行 log 累積 100 筆新紀錄後，每天提醒一次。

### 執行分析
```powershell
powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\analyze-execution-log.ps1"
```

### 分析報告說明
- `[NO RULE]` 標記 = 頻繁出現但沒有對應 allow rule 的操作
- 對每個 `[NO RULE]` 條目判斷：加 allow rule？包成 script？還是接受為一次性？

### 更新 watermark（分析完後執行）
```powershell
$c = (Get-Content 'C:\ClaudeCode\work-script\permission-lifecycle\execution-log.jsonl' | Measure-Object -Line).Lines
@{count=$c; date=(Get-Date -Format 'yyyy-MM-dd')} | ConvertTo-Json |
  Set-Content 'C:\ClaudeCode\work-script\permission-lifecycle\execution-log-watermark.json' -Encoding UTF8
```

---

## D. Allow Rule 稽核（收到規則稽核提醒時執行）

`hook-session-start.ps1` 在 allow rule 數量比 watermark 累積 ≥ 10 條時，加待辦提醒。

### 快速讀取現狀
```powershell
Get-Content "C:\ClaudeCode\work-script\permission-lifecycle\rule-log.jsonl" |
  Select-Object -Last 20 | ForEach-Object { $_ | ConvertFrom-Json }
```

### 判斷 stale rules
- 最近 20 筆快照完全沒出現的 rule → stale 候選，建議移除

### 更新 watermark
```powershell
$count = (@(Get-Content "$env:USERPROFILE\.claude\settings.json" | ConvertFrom-Json).permissions.allow).Count
@{count=$count; date=(Get-Date -Format 'yyyy-MM-dd')} |
  ConvertTo-Json | Set-Content "C:\ClaudeCode\work-script\permission-lifecycle\watermark.json" -Encoding UTF8
```

---

## E. Allow-once 行為規範（Claude 必須遵守）

以下操作 Claude 不得直接執行，PreToolUse hook 會硬攔截。

### 破壞性 Bash 操作

| 危險操作 | 替代做法 |
|---------|---------|
| `rm -rf`、`rm -r` | 說明意圖，列路徑清單，讓使用者執行 |
| `del /f /s`、`rmdir /s /q` | 說明意圖，讓使用者執行 |
| `git reset --hard`、`git restore .`、`git checkout -- .` | 說明意圖，讓使用者執行 |
| `git clean -f`、`git clean -df` | 先 `git clean -n` 列影響，讓使用者確認後執行 |
| `git push --force`、`git push -f` | 說明意圖，讓使用者執行 |
| `git branch -D` | 說明意圖，讓使用者執行 |

### 寫入系統路徑

| 危險操作 | 替代做法 |
|---------|---------|
| Write/Edit 到 `C:\Windows\`、`C:\Program Files\`、`C:\ProgramData\` | 改寫 script 到 `work-script/`，讓使用者執行 |

---

## 安裝清單

Hooks 位置：`~/.claude/settings.json` → `hooks` 區塊
- `SessionStart` → `hook-session-start.ps1`
- `PreToolUse` → `hook-pretooluse-block.ps1`
- `UserPromptSubmit` → `hook-userpromptsubmit-analysis-check.ps1`

Scripts 位置：`C:\ClaudeCode\work-script\permission-lifecycle\`
- `hook-session-start.ps1`：每日快照 + rule 稽核提醒
- `hook-pretooluse-block.ps1`：攔截危險操作 + 記錄執行 log
- `hook-userpromptsubmit-analysis-check.ps1`：執行 log 累積提醒
- `analyze-execution-log.ps1`：頻率分析報告

Data 位置：`C:\ClaudeCode\work-script\permission-lifecycle\`
- `rule-log.jsonl`：allow rule 快照
- `watermark.json`：rule 稽核 watermark
- `execution-log.jsonl`：Bash/PowerShell 執行 log
- `execution-log-watermark.json`：執行 log 分析 watermark

