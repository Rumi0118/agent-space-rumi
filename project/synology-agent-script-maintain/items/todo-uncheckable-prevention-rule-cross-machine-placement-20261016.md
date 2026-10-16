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
- 不加 allow rule、不加新機制（使用者 2026-10-15：「這種另外加規則的不要吧 自找麻煩嗎」）。

**可能做法（未決定，待使用者裁示）**：
- 既有跨機部署路徑：framework-lifecycle manifest 的 `claude-md-section` 類型（`## LLM Wiki` 就是這樣部署到每台電腦的 CLAUDE.md；`deploy-item.ps1` 第 424 行起處理）。agent-space-rumi 的 `/space-install` 呼叫同一支 `deploy-item.ps1`。
- 做法：新增 `agent-space-rumi/claude-md/command-line-patterns.md`（一小段，指向 SKILL 的「Command-line patterns to avoid」，細節仍以 SKILL 為唯一來源），在 `agent-space-rumi/install/manifest/install-items.json` 加一個 `claude-md-section` 項目；各電腦跑一次 `/space-install` 後生效。
- 這會變更 UP-D 的落點決定（SKILL 之外再多一個載入點），需使用者同意。

**驗收**：
1. 每台電腦跑 `/space-install` 後，`~/.claude/CLAUDE.md` 有這一段（本機實查；其他電腦由 `/space-verify` 回報）。
2. 之後累積新的 log，以本 item 上線時間切分重算，[UNCHECKABLE] 比例低於上線前；這同時是主 item 步驟 4 的驗收。

**關聯**：`items/todo-permissions-organize-uncheckable-command-prompts-20261014/item.md`（「後續處理與驗收 (2026-10-16)」一節）。
