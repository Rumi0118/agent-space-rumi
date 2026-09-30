# permission-lifecycle

- 管理 Claude Code permission rule 的完整生命週期，避免 allow 提示中斷工作。
- 破壞性操作（`rm -rf`、`git branch -D` 等）在到達 allow-once/always 提示前就被 PreToolUse hook 硬 deny，Claude 改走替代路徑；每次 deny 記到 `deny-log.jsonl`（`git reset --hard`／`git clean -f`／`git push --force` 已於 2026-09-30 移除硬攔截，改為正常放行執行）。
- 明確安全的破壞性操作例外（scratchpad 清檔等）由硬編碼白名單放行並記到 `whitelist-log.jsonl`（v1.7.0）。
- 每天記錄 rule 清單快照到 `rule-log.jsonl`；rule 數量比上次稽核 watermark 成長 ≥ 30 條時寫入 `pending-audit.json` 稽核旗標。
- 找出「重複出現卻沒有對應 allow rule」的指令，主動建議可合併成 wildcard 的組合，減少未來 allow 提示（v1.4.0 起）。
- 稽核提示與 wildcard 建議統一請 Claude 覆寫更新 `permission-lifecycle-audit` project 的 `STATE.md`（v1.9.0 起，不再累積 TODO 條目）。
- 稽核流程（列 stale rule、移除/新增 rule、更新 watermark、清稽核旗標、查 whitelist/deny log）統一透過 `permission-lifecycle-clean.ps1` 統一 CLI 執行，不再手動組 PowerShell 片段（v1.8.0）。
- 只追蹤 user-level rules（`~/.claude/settings.json`），不追蹤 project-level `settings.local.json`。
- pattern↔rule 比對用 `-like` 通配符 + tool 分離（跟 Claude Code 真實 matcher 一致），仍可能有邊際誤判，稽核需人工判斷。
- hook 原理上無法區分 allow-once 與 always-allow（PreToolUse 在權限提示前執行），故「重複指令偵測」是代理訊號，非精確計次。
- 破壞性 pattern 比對會先剝引號內容以去誤判，代價是把危險指令整段塞進引號的極端情況會漏擋（行為規範為主防線）。
- Wildcard 合併建議只做 suffix wildcard（v1.4.0）：對「中間變化、頭尾固定」的中間 wildcard（如 `Bash(scp * host:/path)`）目前不建議，需人工判斷。
- Signal B 觸發後 `pending-audit.json` 由 Claude 稽核完後手動刪除；忘了刪不會壞事，下次 SessionStart 若仍超標會覆寫。
- Destructive whitelist 是硬編碼陣列（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
- 稽核 CLI 只碰 user-wide `~/.claude/settings.json`（v1.8.0）：`remove-rule` / `add-rule` / `update-watermark` / `clear-audit-flag` 都不動 project-level `.local.json`。要動 project-level 請人工編輯。
- `.ps1` 檔案同時住 `~/.claude/skills/permission-lifecycle/` 與 `~/.claude/hooks/permission-lifecycle/`——兩處是分離副本、跨機透過 NAS pull 同步，本機更新需寫兩處才會生效。
- 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
- 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
