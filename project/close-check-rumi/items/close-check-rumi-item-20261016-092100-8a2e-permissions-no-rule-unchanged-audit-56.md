# permissions-organize 2026-10-16：user-wide 56 條未增減，[NO RULE] 高頻 pattern 仍皆為任意執行類不加 rule

**現象**：2026-10-16 audit：user-wide allow 56 條（無 stale，`list-stale -Since 20` 為 0）；`~/.claude/settings.local.json` 不存在；專案層 `C:\ClaudeCode\.claude\settings.local.json` 不存在（0 條）。`analyze`（40580 筆）：[ok] 11838、[NO RULE] 9942、[one-off] 7275、[UNCHECKABLE] 11525；重複 ≥5 次無 rule 的 10 個 pattern 為 `powershell -File ...synology-git-backend`（1297x，路徑形式不同）、`powershell.exe -NoProfile -Command "& '...'"`（783x）、`cd <項目目錄> && grep/sed`、`ssh -i ... root@rumi725p...`（324x）、`export MSYS_NO_PATHCONV=1` 多行、`cd .../agent-framework && git ...`。UNCHECKABLE 前三類：變數展開 6969、`cd X;` 前綴 2611、`$(...)` 1086。whitelist-log 無資料；deny-log 近期為 `cd ... && echo` 類被擋。未加任何 rule、未合併萬用字元；watermark 已更新、pending-audit 已清。
**重驗方式**：`powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze`（約 2 分鐘），看上述 pattern 是否仍列在 [NO RULE]。

**為什麼 agent 不能直接處理**：stem 為 `cd`／`ssh`／`export`／`powershell -Command`，屬 SKILL 規定的「執行任意內容」類，不可合併成萬用規則；`powershell -File <synology-git-backend 絕對路徑>` 已有窄規則涵蓋部分路徑形式，其餘為呼叫寫法不一（`-NoProfile` 有無、路徑斜線），須改呼叫習慣。

**建議下一步**：呼叫 backend 一律用 SKILL「Bash 工具呼叫慣例」的 `powershell -NoProfile -File "<入口>" -Action ...` 單一寫法；多步邏輯寫成腳本後只對該腳本絕對路徑加窄規則；`cd X &&` 改用絕對路徑或 `git -C`。（同 `5c2e`、`0a1e` 兩筆既有 item，本筆為本輪數據，不另開新決策。）
