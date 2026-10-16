# permissions-organize 2026-10-16：user-wide 56 條未增減，[NO RULE] 高頻 pattern 仍皆為任意執行類不加 rule

**現象**：2026-10-16 audit：user-wide allow 56 條（無 stale，`list-stale -Since 20` 為 0）；`~/.claude/settings.local.json` 不存在；專案層 `C:\ClaudeCode\.claude\settings.local.json` 不存在（0 條）。`analyze`（40580 筆）：[ok] 11838、[NO RULE] 9942、[one-off] 7275、[UNCHECKABLE] 11525；重複 ≥5 次無 rule 的 10 個 pattern 為 `powershell -File ...synology-git-backend`（1297x，路徑形式不同）、`powershell.exe -NoProfile -Command "& '...'"`（783x）、`cd <項目目錄> && grep/sed`、`ssh -i ... root@rumi725p...`（324x）、`export MSYS_NO_PATHCONV=1` 多行、`cd .../agent-framework && git ...`。UNCHECKABLE 前三類：變數展開 6969、`cd X;` 前綴 2611、`$(...)` 1086。whitelist-log 無資料；deny-log 近期為 `cd ... && echo` 類被擋。未加任何 rule、未合併萬用字元；watermark 已更新、pending-audit 已清。
**重驗方式**：`powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze`（約 2 分鐘），看上述 pattern 是否仍列在 [NO RULE]。

**為什麼 agent 不能直接處理**：stem 為 `cd`／`ssh`／`export`／`powershell -Command`，屬 SKILL 規定的「執行任意內容」類，不可合併成萬用規則；`powershell -File <synology-git-backend 絕對路徑>` 已有窄規則涵蓋部分路徑形式，其餘為呼叫寫法不一（`-NoProfile` 有無、路徑斜線），須改呼叫習慣。

**建議下一步**：呼叫 backend 一律用 SKILL「Bash 工具呼叫慣例」的 `powershell -NoProfile -File "<入口>" -Action ...` 單一寫法；多步邏輯寫成腳本後只對該腳本絕對路徑加窄規則；`cd X &&` 改用絕對路徑或 `git -C`。（同 `5c2e`、`0a1e` 兩筆既有 item，本筆為本輪數據，不另開新決策。）

**解決（2026-10-16）**：根因是 analyze 沒有時間窗（每輪重算整份 exec-log，上一輪處理過的同一批又浮現）、以整段指令而非實際執行的那一段判斷涵蓋、command 允許「不加規則＋寫待辦」這種不收斂的結局。permission-lifecycle v1.21.0（agent-space-rumi `ea3f0a5`）改為：只算上次稽核 watermark `ts` 之後的紀錄、逐段（`cd X &&`／`export` 前綴各自一段）列出未涵蓋詞幹、資料目錄的 `accepted-prompts.json` 記錄「接受維持確認」的詞幹、SKILL §C-3 封閉決策表讓每一行在當輪就有結局；v1.21.1 修 accept-pattern 連續寫入巢狀化。2026-10-16 實跑：裁決 26 行（加 13 條 rule、accept 4 個詞幹、1 行暫存目錄視為退役），第二輪 `[NO RULE]` 0 筆。本項不需再處理，待使用者同意後移至 `archive/`。
