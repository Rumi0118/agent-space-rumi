---
name: permission-lifecycle
description: Claude Code permission rule 生命週期管理：破壞性操作 hard-deny（PreToolUse 硬強制）+ 白名單放行、規則快照、無 rule 重複指令偵測、Wildcard 合併建議
---

# permission-lifecycle

讓 allow 提示不中斷工作，並維持規則庫的健康狀態。由兩個機制組成：

| 子系統 | 機制 | 作用 |
|--------|------|------|
| B. 破壞性操作 hard-deny | PreToolUse hook（硬強制）+ 行為規範 + 白名單放行 | 破壞性操作在到達 allow-once/always 提示**之前**就被 deny，Claude 改走替代路徑；明確安全的例外由 whitelist 通道放行並附 stderr 稽核（v1.7.0） |
| C. 快照 & 無 rule 重複指令偵測 & Wildcard 合併建議 | SessionStart hook + PreToolUse log + UserPromptSubmit hook | 每天記錄規則快照；偵測「重複出現但沒有 allow rule」的指令；**主動建議可合併成 wildcard 的組合，減少未來 allow 提示**（v1.4.1） |

> 原 §A Script Gateway 已於 v1.6.0 遷出至 [[asset-governance]]——「重複操作要不要包成 script」屬於**資產創建**議題，不在 permission-lifecycle 內。見下方 §A。子系統代號保留 B/C，避免破壞既有交叉引用。

> **命名誠實聲明**：本 SKILL 不做、也做不到「allow-once 計次」。PreToolUse hook 在權限提示**之前**執行，任何 hook 都無法得知使用者按了「allow once」還是「always allow」（實測驗證，2026-07-23）。因此 C 子系統改用**可行的代理訊號**：「某指令重複出現、卻沒有對應 allow rule」——這通常就代表使用者一直在手動按 allow。詳見下方 §C 與 Hook 參考。

---

## A. 資產化重複操作 → 見 [[asset-governance]]

「重複操作包成 script／tool」屬於**資產創建**議題，由 [[asset-governance]] 的 create-flow 負責，不在 permission-lifecycle 範圍。permission-lifecycle 只管事後：**已存在**的 script／tool 透過 blanket rule 統一放行（見「從零安裝」§步驟 2）；沒被 rule 覆蓋又重複出現的操作，由 §C-4 wildcard 合併建議提示補 rule；若發現真正的動態候選（引數每次不同、無法安全 wildcard 涵蓋），改請 asset-governance 資產化。

**遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。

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
| 寫入遠端主機（非透過已允許 script） | 改走對應連線 memory 的 scp/ssh 模板（使用者自行人工處理連線資訊） |

> hook 的 pattern 比對會**先剝掉引號內容**再判斷，所以指令裡「只是提到」危險字（如 `echo "never run rm -rf"`）不會被誤擋。

### B-1. Destructive whitelist（v1.7.0 新增）

**目標**：讓明確安全的 destructive-looking 操作能透過白名單通道放行，並保留 stderr 稽核紀錄，取代原本「使用者手動繞開／親自執行」的中斷成本。

**判斷順序**（hook 硬編碼於 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列）：

1. 命令先走既有 destructive regex 鏈（rm -rf、git reset --hard、...）。
2. **未命中** → Job 2 記 exec-log，正常放行。
3. **命中** → 掃 `$Whitelist`（每項為 `@{ Pattern = '...'; Reason = '...' }`）：
   - **有 whitelist Pattern 命中**（對 quote-stripped `$scan` regex 比對）→ append 一筆 `whitelist-log.jsonl`：`{ts, tool, subject(前 300 字), destructiveReason, whitelistReason}`；hook `exit 0`、不輸出 deny JSON，工具正常執行。
   - **無 whitelist 命中** → 走原本硬 deny 路徑（append `deny-log.jsonl`、輸出 deny JSON）。

**先命中 destructive 再檢查 whitelist** 的順序是刻意：白名單絕對不會誤放行「未被 destructive 抓到」的其他命令。

**種子條目**（v1.7.0 交付時固定寫入 hook 陣列）：

| Pattern | Reason | 涵蓋情境 |
|---|---|---|
| `\brm\s+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*\s+.*(AppData\\Local\\Temp\\claude\\|/AppData/Local/Temp/claude/)` | `scratchpad-cleanup` | Claude session scratchpad 內清檔 |
| `\bgit\s+clean\s+-[a-zA-Z]*f[a-zA-Z]*[dD][a-zA-Z]*[xX]` 或 `\bgit\s+clean\s+-[a-zA-Z]*[xX][a-zA-Z]*` | `git-clean-gitignored-only` | `-X` / `-fdX` 只刪 gitignored 檔（相對安全） |

**如何新增 whitelist 條目**（後續維護）：

1. 在 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列 append 新 hashtable（Pattern + Reason）
2. 手動送同批 whitelist / destructive 反向 case 驗證（見「§驗證安裝」下方新增 case）
3. `whitelist-log.jsonl` 觀察兩週：若無 FP 進來、且被放行的紀錄符合意圖 → 保留；反之收緊 Pattern
4. 走 asset-governance workflow bump minor（新機制擴充也算加新功能）

**觀測管道**：`whitelist-log.jsonl` 是唯一輸出。空檔 = 本 session 沒觸發過白名單；有紀錄 = 用來稽核「白名單是否放太寬」。

---

## C. 快照 & 無 rule 重複指令偵測

### C-1. 每日規則快照（自動）
`hook-session-start.ps1` 每天把 `~/.claude/settings.json` 的 allow 清單記一筆到 `rule-log.jsonl`，並在規則數量比上次稽核 watermark 多超過 **`$PL_RULE_GROWTH_THRESHOLD`（v1.4.1 = 30）** 時，**寫入 `pending-audit.json` 稽核旗標**（由 `hook-userpromptsubmit-analysis-check.ps1` 讀取後，統一透過 `todo-management` SKILL 加 TODO — v1.3.0 起不再直接呼叫已刪除的 `todo-manager.ps1`）。

### C-2. 無 rule 重複指令偵測 & Wildcard 合併建議（自動）
`hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
`hook-userpromptsubmit-analysis-check.ps1` 每天最多一次，處理兩個 signal：

- **Signal A**：先呼叫 `Get-UnifiedSuggestions`（來源 A execution-log + 來源 B 現有 rules，詳見 C-4）。有 wildcard 合併建議就列出；無合併候選才 fallback 到 `Get-RulelessPatterns`（單一 pattern 重複 **≥ `$PL_SIGNAL_A_MIN_COUNT`（v1.4.1 = 5）** 次且無對應 rule）
- **Signal B**：`pending-audit.json` 存在（來自 C-1）

**Gate 順序**（cheap → expensive）：
1. Daily flag（一天一次上限）
2. Exec-log 有成長才做 Signal A
3. **Exec-log 總筆數 ≥ `$PL_EXECLOG_MIN_TOTAL`（v1.4.1 = 200）才做 Signal A**（v1.4.1 新增；樣本不夠就不做 wildcard 歸納）
4. Signal B 獨立跑，不受 exec-log gate 影響

任一 signal 觸發即注入提醒，**請 Claude 透過 `todo-management` SKILL 加 TODO 條目（分類 `[maintenance]`）**，不在對話中催促當下加 rule。加完後 Signal B 需由 Claude 刪除 `pending-audit.json`，下次 SessionStart 若仍超標會重新寫入。

所有門檻常數集中放在 `lib-analysis.ps1` 頂端 `$script:PL_*`，方便未來調整。

### C-5. Edit/Write Path Clusters（v1.5.1）

目標：**當 Edit/Write 每次檔名都不同時（session-scratchpad、tmp 檔、timestamp 檔），也要能被主動建議 wildcard**。

不然 v1.5.0 雖然開始 log Edit/Write，但每個 file_path 完整當 pattern key，`tmpABC.txt`/`tmpDEF.txt`/`tmpGHI.txt`... 各是獨立 pattern、永遠達不到 MinCount。

`Get-EditWritePathClusters` 針對 Edit/Write：

- **候選 key 產生**：對每筆 entry `C:\A\B\C\file.ext`，產出：
  - `C:\A\B\C\*.ext`（leaf-level 副檔名特定）
  - `C:\A\B\C\**`（parent 遞迴）
  - `C:\A\B\**`
  - `C:\A\**`
  - `C:\**`
- **門檻**：`totalCount ≥ $PL_SIGNAL_A_MIN_COUNT`（5）AND `distinct file paths ≥ 2`。單檔 churn 由 `Get-RulelessPatterns` 負責，這裡不重複報
- **Dedup**：最長合格前綴優先。同 prefix 下 `*.ext` 與 `**` 覆蓋數相同時，取 `*.ext`（更精確）
- **風險標註**：僅系統路徑（`C:\Windows` / `Program Files` / `ProgramData`）——bidirectional 檢查（rule prefix 在 sp 下 or rule pattern 涵蓋 sp）

### C-4. Wildcard 合併建議（v1.4.1）

目標：**主動找可以合併成 wildcard 的重複指令，讓 allow 提示少出現**。

不是「單獨列出重複無 rule 的指令然後叫你加 rule」——是「這 8 個 no-rule 指令其實可以合成一條 `Bash(scp * host:/*)`，加這一條就同時解決」。

兩個來源，`Get-UnifiedSuggestions` 統一輸出：

- **來源 A（exec-log 觀察）**：把 execution-log.jsonl 按 token 前綴分組，同一 stem 累積 **≥ `$PL_WILDCARD_MIN_VARIANTS`（5）種不同 variant** 且 **≥ `$PL_WILDCARD_MIN_TOTAL`（15）次總命中** → 建議 `Tool(stem *)`
- **來源 B（現有 rules 合併）**：settings.json 的 allow 清單，**≥ `$PL_CONSOLIDATION_MIN_RULES`（3）條精確 rule 共用 token 前綴** → 建議塌成 `Tool(prefix *)` 並列出要刪的舊 rules

兩來源皆採「**最長合格前綴優先**」dedup（更具體 = 更安全）。

**風險標註**：如果建議的 wildcard 會覆蓋 §B 破壞性 pattern（例 `Bash(git *)` 涵蓋 `git reset --hard`），輸出會標註——**但仍安全建議**，因為 PreToolUse 硬 deny 是**獨立層**在權限檢查前擋，wildcard allow 不會削弱破壞性防線。`lib-analysis.ps1` 的 `$destructive` 陣列僅作 audit 風險標註，不隨 §B-1 hook whitelist 同步放寬——那邊是純標註、不會影響硬 deny 或 whitelist 放行結果（v1.7.0 澄清）。

### C-3. 稽核流程（收到 TODO 或提醒時執行，`/permissions-clean` 的實際 SOP）

> **整理寫入目標**：所有加／改／刪 rule 的動作**一律寫回 user-wide `~/.claude/settings.json`**，不寫 project-level `.local.json`。詳見 §D。

> **`<permission-lifecycle-hook-script>`**：hook scripts 的實體安裝目錄，由 [[asset-storage-path]] SKILL 解出。查 MEMORY `[[reference-asset-storage-path-permission-lifecycle-hook-script]]`；未登記走 [[asset-storage-path]] §情境 A 註冊。

**讀取現狀**
```powershell
# 規則快照最近 20 筆
Get-Content "<permission-lifecycle-hook-script>\rule-log.jsonl" |
  Select-Object -Last 20 | ForEach-Object { $_ | ConvertFrom-Json }

# 重複但無 rule 的指令 pattern（詳細報告）
powershell -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\analyze-execution-log.ps1"
```

**判斷 stale rules**
- 某條 rule 在最近 20 筆快照都出現 → 依然活躍
- 某條 rule 在最近 20 筆快照中**完全沒出現** → stale 候選，建議移除

**稽核步驟**
1. 讀快照 log 找 stale 候選；讀 analyze 報告找 `[NO RULE]` 的重複 pattern
2. 對 stale：評估是否仍需要 → 移除確認不再用的 rule
3. 對 `[NO RULE]` 重複 pattern：多數情況加 allow rule 即可（固定 CLI、已存在 script 未被 blanket 覆蓋）。若指令是動態引數且尚未有對應 script／tool，改請 [[asset-governance]] 資產化，不要在稽核時臨時湊 script
4. 更新 watermark：
   ```powershell
   $count = (@(Get-Content "$env:USERPROFILE\.claude\settings.json" | ConvertFrom-Json).permissions.allow).Count
   @{count=$count; date=(Get-Date -Format 'yyyy-MM-dd')} |
     ConvertTo-Json | Set-Content "<permission-lifecycle-hook-script>\watermark.json" -Encoding UTF8
   ```
5. 若本次稽核是被 Signal B 觸發（`pending-audit.json` 存在），完成後刪除該檔：
   ```powershell
   Remove-Item "<permission-lifecycle-hook-script>\pending-audit.json" -ErrorAction SilentlyContinue
   ```
6. **檢查 whitelist-log.jsonl**（v1.7.0）：
   ```powershell
   # 最近 50 筆 whitelist 放行紀錄
   Get-Content "<permission-lifecycle-hook-script>\whitelist-log.jsonl" |
     Select-Object -Last 50 | ForEach-Object { $_ | ConvertFrom-Json } |
     Format-Table ts, tool, whitelistReason, subject -Wrap

   # 按 whitelistReason 分組計數
   Get-Content "<permission-lifecycle-hook-script>\whitelist-log.jsonl" |
     ForEach-Object { $_ | ConvertFrom-Json } |
     Group-Object whitelistReason |
     Select-Object Count, Name |
     Sort-Object Count -Descending
   ```
   判準：若某條 `whitelistReason` 出現頻率遠高於使用者實際做該類操作的頻率（例：`scratchpad-cleanup` 一週上百次但實際 scratchpad 清理不常）→ Pattern 可能誤放行、需回 `hook-pretooluse-block.ps1` `$Whitelist` 收緊；或 `subject` 欄位看到不符合種子條目意圖的命令 → 直接收緊該條 Pattern。收緊完走本 workflow bump minor。

---

## D. 整理方向規範（v1.6.1 新增）

**核心規則**：任何 rule 整理動作（合併 wildcard、刪 stale rule、補 blanket rule、Edit/Write path cluster wildcard）**一律寫回 user-wide `~/.claude/settings.json`**，不寫 project-level `<project-root>/.claude/settings.local.json`。

**理由**：使用者操作習慣是跨 session、跨 project 的——一支常用 script 加 wildcard 之後，希望**所有 session、所有 project** 都不再跳 allow。整理放在 user-wide 就是「一次做完、到處生效」；放在 project 會每開新專案重來一次，違反這個 SKILL 的存在意義。

**具體對照**：

| 動作 | 寫入目標 | 註 |
|---|---|---|
| C-4 wildcard 合併（`Tool(prefix *)`） | user-wide | 合併掉的舊 rule 若原本在 project，一併從 project 刪、只留 user-wide 新版 |
| §從零安裝 §步驟 2 的 blanket allow rule | user-wide | 本來就是 user-wide |
| C-3 稽核發現 stale rule | 兩處都刪 | stale 是壞的，不管住哪都該清 |
| C-5 Edit/Write path cluster wildcard | user-wide | 同 C-4 |
| 新增 script／tool 的 blanket wildcard（例 `Tool(& "…\my.ps1" *)`） | user-wide | 該 script 通常是全機通用資產 |

**唯一例外**：規則字面含 project-only 資訊（例：scratchpad session UUID、只該對這 project 生效的路徑）→ 留 project-level `.local.json`。這類 rule 通常也不會被 C-4 建議合併（token 前綴各不同），會自然留在 project。

**跨機套用**：本 SKILL 的更新透過 NAS sync 或 git pull 傳到各機器，各機器下次 SessionStart 依新規範走。**Legacy 資料的搬移**（例：把過去已存在的 project-level rule 遷 user-wide）不會自動發生，需要每台機器各跑一次稽核（走 `/permissions-clean` 或手動 read → migrate → verify）；每台機器只要跑一次，之後新 rule 都會直接落在 user-wide。

---

## Hook 完整參考

> 這一節讓「只讀 SKILL、沒開過 .ps1」也能完全理解每個 hook 在做什麼、放哪、輸入輸出長怎樣。全部 script 都以 `exit 0` 靜默失敗，確保壞掉的 hook 不會卡住 session。**v1.4.1 起 script 內的 `$SCRIPT_DIR` 用 `$PSScriptRoot`（PowerShell built-in = script 檔案自己的目錄），不再寫死絕對路徑**，因此把整組 `.ps1` 放到任何目錄都能直接跑。實體位置由 `<permission-lifecycle-hook-script>` 佔位對應（見 §C-3 blockquote 定義、[[asset-storage-path]] 解出）；sync-mode 預設會落到 `hooks/permission-lifecycle/` bucket 對應的本機資料夾。

### Hook 1 — `hook-session-start.ps1`

| 欄位 | 內容 |
|------|------|
| **目的** | 每日快照 allow 規則清單 + 規則數量超標時寫稽核旗標 |
| **觸發** | `SessionStart`（每次 session 開始） |
| **完整邏輯** | 1) dot-source `lib-analysis.ps1` 取 `$PL_RULE_GROWTH_THRESHOLD`（v1.4.1 = 30）。 2) 讀 `~/.claude/settings.json` 的 `permissions.allow`，算 `currentCount`。 3) 若 `rule-log.jsonl` 今天還沒記過（比對最後一筆的 `date`），append 一筆 `{date, ts, count, rules[]}`。 4) 讀 `watermark.json` 的 `count`，算 `delta = currentCount - watermark`；`delta < THRESHOLD` 就結束。 5) `delta >= THRESHOLD` → 覆寫 `pending-audit.json`（`{ts, currentCount, watermark, delta, threshold}`），由 UserPromptSubmit hook 讀取後統一透過 `todo-management` SKILL 加 TODO。 |
| **檔案位置** | `<permission-lifecycle-hook-script>\hook-session-start.ps1` |
| **I/O 契約** | 輸入：SessionStart 的 stdin（本 hook 不解析）。輸出：無 stdout（純副作用：寫 log／寫旗標）。 |
| **產物** | `rule-log.jsonl`（每日快照）、`pending-audit.json`（稽核旗標，v1.3.0 起） |

### Hook 2 — `hook-pretooluse-block.ps1`

| 欄位 | 內容 |
|------|------|
| **目的** | (Job 1) 硬 deny 破壞性操作；(Job 1a, v1.7.0) 命中破壞性 pattern 後掃 `$Whitelist`，命中則寫 `whitelist-log.jsonl` 並放行；(Job 1b, v1.6.0) 把每次真 deny 記到 `deny-log.jsonl` 讓事件可觀測；(Job 2) 記錄每次 Bash/PowerShell/Edit/Write 請求供分析 |
| **觸發** | `PreToolUse`，matcher `""`（所有工具）；在權限評估**之前**執行 |
| **完整邏輯** | 1) 讀 stdin JSON，取 `tool_name`／`tool_input`。 2) **Job 1**：若 `Bash`，取 `command`，**先剝掉引號內容**得 `$scan`（`-replace '"[^"]*"',''` 再 `-replace "'[^']*'",''`），對 `$scan` 比對破壞性 pattern（rm -rf、del /f、git reset --hard、git restore .、git clean -f、git push --force、git branch -D）。若 `Write` 且 `file_path` 落在 `C:\Windows\`／`Program Files`／`ProgramData\`，也標記。 3) 命中破壞性 pattern → **Job 1a（v1.7.0）**：掃 `$Whitelist`（頂端硬編碼陣列，每項 `@{Pattern; Reason}`），對 `$scan` 試 regex；有 Pattern 命中 → append 一筆 `whitelist-log.jsonl`：`{ts, tool, subject(前 300 字), destructiveReason, whitelistReason}`，跳過 Job 1b，走正常放行（不輸出 deny JSON、繼續執行 Job 2）。 4) 命中破壞性 pattern 且未被 whitelist 放行 → **Job 1b（v1.6.0）**：append 一筆 `deny-log.jsonl`：`{ts, tool, subject(前 300 字), reason}`。這是唯一的 deny 觀測管道。輸出 deny JSON 到 stdout 並 `exit 0`。 5) **Job 2**（未命中破壞性 pattern 或被 whitelist 放行）：append log 到 `execution-log.jsonl`——Bash/PowerShell 用 `{ts, tool, cmd(前 300 字)}`；Edit/Write 用 `{ts, tool, file_path(完整)}`。 |
| **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
| **I/O 契約** | 輸入 stdin：`{"tool_name":"Bash","tool_input":{"command":"..."}}`。輸出（deny 時）到 stdout：<br>`{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"[permission-lifecycle] BLOCKED -- ..."}}`<br>（legacy `{"decision":"block","reason":...}` 在 2026-07 版仍有效但已 deprecated，本 hook 用文件建議格式。）不 deny 時無 stdout；whitelist 放行時無 stdout。 |
| **產物** | `execution-log.jsonl`（每筆 Bash/PowerShell/Edit/Write 請求，v1.5.0 起）、`deny-log.jsonl`（每次真 deny 事件，v1.6.0 起）、`whitelist-log.jsonl`（每次 whitelist 放行事件，v1.7.0 起） |

### Hook 3 — `hook-userpromptsubmit-analysis-check.ps1`

| 欄位 | 內容 |
|------|------|
| **目的** | 偵測兩個 signal，注入請 Claude 透過 `todo-management` SKILL 加 TODO 的提醒（**不是** allow-once 計次，見下） |
| **觸發** | `UserPromptSubmit`（每次使用者送出訊息） |
| **完整邏輯** | 1) **Gate 1 每日 flag**：`analysis-reminded-<date>.flag` 存在 → 結束。 2) dot-source `lib-analysis.ps1` 取常數與函式。 3) **Signal A**（三 gate 都過關才跑）：Gate 2 exec-log 有長；Gate 3（v1.4.1） exec-log 總筆數 ≥ `$PL_EXECLOG_MIN_TOTAL`（200）。跑 `Get-UnifiedSuggestions` → 有 wildcard 候選就列前 5 條（含 source 標籤 `[exec-log]`／`[existing-rules]`／`[exec-log+existing-rules]`、變體/次數統計、要刪除的舊 rules、破壞性覆蓋標註）；沒候選才 fallback `Get-RulelessPatterns`（單 pattern 列表）。無論 gate 是否過關都先把行數寫回 state。 4) **Signal B**：`pending-audit.json` 存在 → 組 TODO 條目（含 delta / current / watermark / threshold）。不受 exec-log gate 影響。 5) 皆無 → 結束。任一有 → 組合訊息、寫今日 flag、`Write-Output` 提醒。 |
| **檔案位置** | `<permission-lifecycle-hook-script>\hook-userpromptsubmit-analysis-check.ps1` |
| **I/O 契約** | 輸入：UserPromptSubmit 的 stdin（本 hook 不解析）。輸出到 stdout（會被注入 Claude context）：<br>`[permission-lifecycle] Detected rule-hygiene issues. Please add the following item(s) as TODO via the todo-management SKILL (category [maintenance]):`<br>接一或多個 `Item - Title / Body` 區塊。Signal A 的 body 內含每個 wildcard 建議的一行 `- Bash(prefix *)  [source]  [log:Nx/Kv]  [rules:M]` 加下方縮排的 replaces / destructive 標註。無命中時無 stdout。 |
| **產物** | `analysis-check-state.json`（`lastLineCount`）、`analysis-reminded-<date>.flag`（每日去重旗標） |

> **為什麼不是 allow-once 計次**：PreToolUse hook 在權限提示前跑，永遠看不到使用者按了 allow-once 還是 always。所以改用代理：`Get-RulelessPatterns` 找「重複出現、卻無對應 allow rule」的指令——這就是「一直被手動放行」的最佳可觀測近似。

### 支援 script（非 hook）

| Script | 用途 |
|--------|------|
| `lib-analysis.ps1` | 共用函式庫 + 全域門檻常數（`$script:PL_*`）。函式：`Get-ExecEntries` / `Get-AllowRules` / `Get-PatternKey` / `Get-EntryRaw` / `Test-CommandCovered` / `Test-PatternCovered`（legacy）/ `Split-CommandTokens` / `Get-RulelessPatterns` / `Get-WildcardSuggestions` / `Get-RuleConsolidation` / `Get-UnifiedSuggestions` / `Get-EditWritePathClusters`（v1.5.1）。**只定義函式與常數、載入無副作用**，供三個 hook 與 analyzer dot-source。函式庫內 `$destructive` audit 標註陣列是純視覺化用，不與 §B-1 hook whitelist 同步。 |
| `analyze-execution-log.ps1` | 手動跑的詳細報告：列 top-N pattern（`[ok]`／`[NO RULE]`／`[one-off]`）+ Wildcard Consolidation Suggestions 區段 + Edit/Write Path Clusters 區段（v1.5.1）。參數 `-TopN`（預設 25）、`-MinCount`（預設 `$PL_SIGNAL_A_MIN_COUNT` = 5）。 |

---

## 從零安裝

此節說明從零安裝到一台新機器的步驟。腳本本身用 `$PSScriptRoot` 自我定位、跨機器不需要修改內容。所有路徑一律走 [[asset-storage-path]] 解出、正文不寫死機器專屬絕對路徑。

> **`<permission-lifecycle-hook-script>`**：hook scripts 的實體安裝目錄，由 [[asset-storage-path]] SKILL 解出。查 MEMORY `[[reference-asset-storage-path-permission-lifecycle-hook-script]]`；未登記走 [[asset-storage-path]] §情境 A 註冊。

### 步驟

1. **放 script**：把以下 5 支檔案放進 `<permission-lifecycle-hook-script>` 解出的實體目錄：
   - `hook-session-start.ps1`
   - `hook-pretooluse-block.ps1`
   - `hook-userpromptsubmit-analysis-check.ps1`
   - `lib-analysis.ps1`
   - `analyze-execution-log.ps1`

   走 NAS pull 流程通常已自動落地到 sync-mode 對應資料夾（`hooks/permission-lifecycle/` bucket 映射到本機 `~/.claude/hooks/permission-lifecycle/`），此步只是備援用的手動 fallback。

2. **確認 blanket allow rule**（user-wide `~/.claude/settings.json` 的 `permissions.allow`）至少要有以下四條（`<permission-lifecycle-hook-script>` 依 §C-3 blockquote 展開）：
   ```
   Read(<permission-lifecycle-hook-script>\*)
   Write(<permission-lifecycle-hook-script>\*)
   Edit(<permission-lifecycle-hook-script>\*)
   Bash(powershell -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\*)
   ```

   > 依 §D「整理方向規範」：blanket allow rule 一律寫回 user-wide `~/.claude/settings.json`，不寫 project-level。

3. **註冊 hooks**：兩條路徑二擇一，**推薦走自動化**——

   - **(a) 推薦 — 自動 idempotent apply**：走 NAS pull 流程，`workmode.json` 的 `hooks_to_ensure` 條目透過 `update-config` skill 對 user-wide `~/.claude/settings.json` 做 idempotent 補寫（已註冊不重複加）。跨機不用手動維護 JSON snippet；`command` 內的絕對路徑由 apply 側依當機 `$env:USERPROFILE` 現場算。

   - **(b) 手動 fallback**：把下面 3 個 hook 合併進 user-wide `~/.claude/settings.json` 的 `hooks`（若已有同事件的其他 hook，加進其 `hooks` 陣列即可，不要整段覆蓋）。`<permission-lifecycle-hook-script>` 展開為當機實體路徑：
     ```json
     "hooks": {
       "SessionStart": [
         { "hooks": [
           { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-session-start.ps1\"" }
         ] }
       ],
       "PreToolUse": [
         { "matcher": "", "hooks": [
           { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
         ] }
       ],
       "UserPromptSubmit": [
         { "matcher": "", "hooks": [
           { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-userpromptsubmit-analysis-check.ps1\"" }
         ] }
       ]
     }
     ```

4. **重開 session** 讓 hooks 生效。

### 驗證安裝

> **`<permission-lifecycle-hook-script>`**：同 §C-3，查 MEMORY `[[reference-asset-storage-path-permission-lifecycle-hook-script]]`；未登記走 [[asset-storage-path]] §情境 A 註冊。

```powershell
# (a) hooks 有沒有註冊
(Get-Content "$env:USERPROFILE\.claude\settings.json" -Raw | ConvertFrom-Json).hooks.PSObject.Properties.Name

# (b) PreToolUse 硬 deny 真的擋得住 —— 應輸出含 "permissionDecision":"deny" 的 JSON
'{"tool_name":"Bash","tool_input":{"command":"git reset --hard HEAD"}}' |
  powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"

# (c) 分析可跑 —— 應印出分析報告
powershell -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\analyze-execution-log.ps1"

# (d) Destructive whitelist 放行（v1.7.0） —— 應為空輸出（whitelist 放行不輸出 deny JSON），並於 whitelist-log.jsonl append 一筆
'{"tool_name":"Bash","tool_input":{"command":"rm -rf C:/Users/Synology/AppData/Local/Temp/claude/abc/scratchpad/foo"}}' |
  powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
```
（在真實 session 裡，(b) 那類指令會被 harness 直接擋下並回 deny 原因——那就是端到端生效的證明。）

---

## 限制

- hook-session-start 讀取 rule 來源：user-wide `~/.claude/settings.json` **和**硬編碼的 `C:\ClaudeCode\.claude\settings.local.json`（若存在），偵測時取兩者聯集算 count，因此 project-scoped 的規則成長也會計入稽核 delta。**整理方向由 §D 規範，一律寫回 user-wide**——project-scoped 讀取只用於偵測，不是整理目標。硬編碼 project 路徑是 v1.6.1 時期未清理的技術債，未來版本考慮改用 `$env:CLAUDE_PROJECT_DIR` 或移除 project 讀取。
- pattern↔rule 比對是**寬鬆子字串 heuristic**（`Test-PatternCovered`）：可能誤判覆蓋或漏判，稽核時仍需人工判斷。
- 破壞性 pattern 比對用 quote-strip 去誤判，代價是「把危險指令整段塞進引號」的極端情況會漏擋——行為規範（§B）才是主防線，hook 只是保底。
- 「無 rule 重複指令」是 allow-once 的**代理訊號**，不是精確計次（原理上不可能，見上）。
- **Wildcard 合併建議只做「suffix wildcard」**（`Tool(prefix *)`）：對 `scp file jenkins@host:/path` 這種「中間變化、頭尾固定」的中間 wildcard（`Tool(scp * host:/path)`）**目前不建議**——`Get-UnifiedSuggestions` 只找共同前綴。這是 v1.4.1 的已知 gap，未來版本考慮。
- **Wildcard 建議走 token 邊界**：`Bash(powershell*Get-FileHash*)` 這種 token 內含 `*` 的既有 rule，token 化後每個 rule 的第一個 token 長得不一樣，`Get-RuleConsolidation` 不會歸為同組。要合併這類 rule 目前得人工判斷。
- **Edit/Write 走專屬 path-cluster 分析**（v1.5.1）：Edit/Write 的 file_path 是 `\` 分隔的路徑，跟 Bash/PowerShell 用空白分組的 token 邏輯不同——因此 `Get-WildcardSuggestions` 仍只吃 Bash/PowerShell。Edit/Write 由**新的 `Get-EditWritePathClusters`** 處理：對每筆 entry 產出 `<parent>\*.<ext>` 與從父目錄一路溯到 root 的 `<ancestor>\**` candidate keys，最長合格前綴優先 dedup，門檻 `MinCount ≥ 5` AND `distinct paths ≥ 2`（單檔重複由 `Get-RulelessPatterns` 負責，不重複報）。
- v1.4.1 起 script 內用 `$PSScriptRoot` 自動推導路徑（無寫死絕對路徑）；換機器時只需調整 `settings.json` 的 hook command line 指向新安裝目錄。實際絕對路徑由當機的 `$env:USERPROFILE` / `$HOME` 現場算出。
- **Destructive whitelist 是硬編碼陣列，不做動態擴充**（v1.7.0）：新增 whitelist 條目要改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列並走 asset-governance workflow bump minor；本 SKILL 明確**不做**動態 UI、不做互動式編輯器、不做 ML 自動學習 whitelist。
