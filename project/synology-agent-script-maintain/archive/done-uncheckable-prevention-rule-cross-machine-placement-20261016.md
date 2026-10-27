---
source: user-request
original_date: 2026-10-16
status: todo
priority: 首要（阻擋 todo-permissions-organize-uncheckable-command-prompts-20261014 的驗收）
---

## 2026-10-16 新增待辦：[UNCHECKABLE] 預防規則放在一般 session 看不到的地方，沒有從源頭減少提示

**使用者原話（逐字）**：
- 「你改 CLAUDE.md 我其他電腦沒作用」
- 「先把問題記錄成 item 然後告訴我先處理哪個 item」

**問題**：
- 預防規則（Bash 命令不用 `cd X;` 前綴、`$'…'`、`$(…)`、`$變數`、命令列迴圈；git 用 `git -C`；搜尋用 Grep 工具；多步驟寫成腳本檔）目前只在 permission-lifecycle SKILL.md 的「Command-line patterns to avoid」。這是 2026-10-15 使用者裁示的落點（UP-D）。
- 這個 SKILL 只在跑 `/permissions-organize` 或明確載入時才讀，一般 session 的 agent 看不到。
- 實測（真實 execution-log，以預防規則上線時間 2026-10-15T14:38:35／commit 705b140 切分，只算 Bash/PowerShell，用 v1.23.0 偵測）：
  - 上線前：316 / 755 筆 [UNCHECKABLE]（41.9%）。
  - 上線後：95 / 168 筆（56.5%），全是 Bash，大多是 agent 自己寫的命令（`S=$(cygpath ...)`、`for r in ...; do`、`cd /c/... && git ...`）。
- 所以主 item 的步驟 4（驗收：[UNCHECKABLE] 計數下降）不可能通過。

**限制**：
- 只改本機 `~/.claude/CLAUDE.md` 沒用，其他電腦不會生效（使用者原話）。
- ~~不加 allow rule、不加新機制~~（2026-10-16 更正：這是 agent 過度解釋。使用者原話：「怎麼會有這一句 "不新增 allow rule" 可以新增阿，就是要整理而已 怎麼又過度解釋了」。新增、整理 allow rule 都可以。）

**可能做法（未決定，待使用者裁示）**：
- 既有跨機部署路徑：framework-lifecycle manifest 的 `claude-md-section` 類型（`## LLM Wiki` 就是這樣部署到每台電腦的 CLAUDE.md；`deploy-item.ps1` 第 424 行起處理）。agent-space-rumi 的 `/space-install` 呼叫同一支 `deploy-item.ps1`。
- 做法：新增 `agent-space-rumi/claude-md/command-line-patterns.md`（一小段，指向 SKILL 的「Command-line patterns to avoid」，細節仍以 SKILL 為唯一來源），在 `agent-space-rumi/install/manifest/install-items.json` 加一個 `claude-md-section` 項目；各電腦跑一次 `/space-install` 後生效。
- 這會變更 UP-D 的落點決定（SKILL 之外再多一個載入點），需使用者同意。

**驗收**：
1. 每台電腦跑 `/space-install` 後，`~/.claude/CLAUDE.md` 有這一段（本機實查；其他電腦由 `/space-verify` 回報）。
2. 之後累積新的 log，以本 item 上線時間切分重算，[UNCHECKABLE] 比例低於上線前；這同時是主 item 步驟 4 的驗收。

**關聯**：`items/todo-permissions-organize-uncheckable-command-prompts-20261014/item.md`（「後續處理與驗收 (2026-10-16)」一節）。

## 2026-10-16 方向改變：不規範 agent 行為，改用 hook 代替檢查（做法 D）

**使用者原話（逐字）**：
- 「那 CLAUDE.md 要幹嘛」
- 「我不想要規範 agent 行為 好幾個月來我想要規範他 他都會千方百計繞過 並沒有用」
- 「A 不行 Claude Code 會有內建限制很多動作不能做」（A＝改用 auto mode）
- 「先做 D 的實驗」

**結論**：上面「可能做法」（CLAUDE.md／claude-md-section 放預防規則）作廢，auto mode 也排除。改評估做法 D：
- permission-lifecycle 的 PreToolUse hook 自己拆解 Claude Code 檢查不了的命令，逐段比對既有 allow rule。
- 每段命令名稱都是寫死的、而且都有 rule 涵蓋，就回傳 `permissionDecision: allow`，不跳提示。
- 比不過就照常跳提示。
- 不規範 agent 行為。allow rule 可以新增、整理（目的就是整理 allow rule）。

**可行性實驗（2026-10-16）**：
- 實驗 hook：`C:\ClaudeCode\pl-d-experiment\hook-allow-experiment.ps1`。只對含 `pl-d-experiment-allow` 的 Bash 命令回傳 allow，其他放過；每次呼叫寫進 `hook-calls.log`。
- 第 1、2 次：註冊在 `pl-d-experiment\.claude\settings.local.json`，測試 session 跑了命令，但 hook 完全沒被呼叫（log 不存在）。結果無效。第 1 次的測試 session cwd 是 `C:\ClaudeCode`；第 2 次原因未確認。
- 第 3 次：改註冊在 user-wide `~/.claude/settings.json` 的 `PreToolUse`（先備份成 `settings.json.bak-pl-d-experiment-20261016`）。新 session、Default 模式：
  - `echo $(echo pl-d-experiment-control)`：有跳「can't be checked」提示（使用者回報），log `15:39:20 PASS`。
  - `echo $(echo pl-d-experiment-allow)`：**沒有跳提示**（使用者回報），log `15:39:26 ALLOW`。
- **結論：PreToolUse hook 回傳 allow 可以壓掉「can't be checked before it runs」提示，做法 D 可行。**
- 實驗後已移除 user-wide 的實驗 hook，settings.json 與備份逐欄位比對一致（PreToolUse 回到 2 項）。

**下一步（待使用者同意後實作）**：
- 在 permission-lifecycle 既有的 PreToolUse hook 加入放行判斷。
- 放行條件要保守：
  - 每段命令名稱必須是寫死的；`$cmd args`、`eval`、`source` 之類不放行。
  - `$(...)` 和反引號裡的命令也要逐段比對到 rule。
  - deny rule 和現有的 hard-deny 優先。
- 加 tests/self、bump 版本，經 `/space-install` 部署到各電腦。
- 驗收：重算 [UNCHECKABLE] 中「實際有跳提示」的比例。hook 可以記錄自己放行了哪些命令，用來量測。

## 2026-10-16 做法 D 實作紀錄（permission-lifecycle v1.24.0）

- 已實作：`script/lib-autoallow.ps1`（拆段與判斷）、`hooks/hook-pretooluse-block.ps1` Job 3、analyze 的 `Auto-allowed` 計數、`tests/self/test-autoallow.ps1`（52 PASS）。commit 7874b21，已 publish 並由 `/space-install` 部署（hook 已註冊於 user-wide settings.json）。
- 為了讓實測有意義，user-wide allow 補了 6 條：`echo *`、`date`、`date *`、`cygpath *`、`wc *`、`pwd`。
- 不放行清單照使用者確認的版本；參數含變數但命令名稱寫死且有 rule 涵蓋者放行。
- 已知未解：`tests/self/test-deploy.ps1` 失敗（data dir 內有舊的 hook 副本，來自 `todo-duplicate-pretooluse-hook-registration-20261016`，本次範圍外，改動前就已失敗）。user-wide PreToolUse 仍重複註冊 2 項，舊副本不含 Job 3。

### 驗收
- 單元／端到端測試：通過（見上）。
- 新 session 實測：**待使用者執行**。步驟：新開 session（Default 模式），依序要求 `echo $(date)`（全部被 rule 涵蓋，預期不跳提示）與 `echo $(whoami)`（`whoami` 沒 rule，預期仍跳提示）；再檢查 `hooks\permission-lifecycle\autoallow-log.jsonl` 與 analyze 的 `Auto-allowed` 計數。

### 驗收結果（2026-10-16，新 session、Default 模式實測）
- `echo $(date)`：**沒有跳提示**（使用者貼回的提示清單沒有這條）；`autoallow-log.jsonl` 有一筆 `{"segments":2,"cmd":"echo $(date)"}`，analyze 顯示 `Auto-allowed : 1`。
- `echo $(whoami)`：**照常跳提示**（"A nested command in this command can't be checked before it runs"）；autoallow-log 沒有這條。
- 測試用的 analyze 命令與 log 查看命令含 `$env:USERPROFILE`／`$USERPROFILE`，其命令名稱（`powershell`）有 rule 但 `[ -f ... ] && tail` 之類沒有對應 rule，照常跳提示，符合「有一段沒涵蓋就不放行」。
- 結論：條件 5 通過，做法 D 驗收完成。
- 小問題：autoallow-log 第一行開頭帶 BOM（檔案建立時 PowerShell 5.1 的 UTF8 編碼寫入）。目前沒有程式逐行解析此檔，暫不處理；若日後要解析需先去 BOM。

## 2026-10-27 結案（/auto-project-run 第 13 輪）

替代證據：本檔「2026-10-16 做法 D 實作紀錄」與驗收結果（permission-lifecycle v1.24.0，7874b21），做法 D 已取代原本「規則放哪台機器」的問題。
