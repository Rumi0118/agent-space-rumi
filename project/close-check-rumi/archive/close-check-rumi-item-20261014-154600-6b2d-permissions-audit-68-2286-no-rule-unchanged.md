# 2026-10-14 permissions-organize（第二輪）：user-wide 68／專案層 2286+243，未移除任何條，[NO RULE] 高頻 pattern 皆未加 rule

## 現象
- allow rule 條數：user-wide 68 -> 68；專案層 `C:\ClaudeCode\.claude\settings.local.json` 2286 -> 2286；`~/.claude/settings.local.json` 243 -> 243。`clean-project-rules -DryRun` 兩檔皆無亂碼規則、無已被 user-wide 涵蓋者；`list-stale -Since 20` 無 stale rule。
- `analyze`（14559 筆，2026-08-03～2026-10-14）仍有 17 個 [NO RULE] 高頻 pattern，與先前輪次相同：`powershell.exe/powershell -NoProfile -Command '& "<backend>"'`（177／146）、`backend=... ` 變數賦值後呼叫（164／74／64）、`export MSYS_NO_PATHCONV=1 ...`（144）、`cd <repo> && git ...`（139／137／84／70）、`& "C:\ClaudeCode\work-script\script-steward\..."`（130）、`& "...synology-git-backend..."`（88）、`powershell -NoProfile -ExecutionPolicy Bypass -Command/-File`（76／61）。
- whitelist-log：scratchpad-cleanup 3 筆、git-clean-gitignored-only 1 筆，未見過寬。deny-log 最近 3 筆：2 筆 `rm -rf` 被擋、1 筆 `-Force` 需使用者明確授權，皆為預期護欄行為。watermark 已更新（68, 2026-10-14）；pending-audit.json 不存在。
- 重驗方式：`powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze`，看上述 pattern 是否仍為 [NO RULE]。

## 為什麼 agent 不能直接處理
- 詞幹（`powershell -Command`、`cd`、`export`、變數賦值後呼叫）可執行任意內容，依 permission-lifecycle §D 與 /permissions-organize 規定不得合併成萬用字元；加 rule 等於放行任意指令。
- 專案層 2286 條多為一次性長字串，整批清空屬價值裁示；帶動態參數又沒有對應腳本者，稽核中不即興造腳本。與 [[close-check-rumi-item-20261014-113500-5c7d-permissions-audit-68-2277-no-rule-unchanged]] 同一現象，僅條數略增。

## 建議下一步
1. 降低次數要改工作方式：固定 wrapper script（如 `C:\ClaudeCodew-*.sh` 已涵蓋部分 agent-workspace 發布），由使用者裁示是否為 backend 呼叫形式建立單一 wrapper 與對應精準 rule。
2. 由使用者裁示是否整批清理專案層 `settings.local.json` 的一次性規則。

## 補充（2026-10-14 稍晚 /close-check-rumi 步驟 6 再次稽核）

- allow rule：user-wide 68（`~/.claude/settings.json`）／專案層 `C:\ClaudeCode\.claude\settings.local.json` 2292 -> 2289（移除 3 條已被 user-wide 涵蓋：`cp item.md item.pre-contract.md`、`cat contract.md`、`cat > *`）／`~/.claude/settings.local.json` 243 不變。
- stale rule 0；`[NO RULE]` 高頻 pattern 與本檔上段相同（backend 變數賦值型、`cd <dir> && git`、script-steward 呼叫、`powershell -Command` 內嵌），皆動態參數或可執行任意內容，不加 rule，由本 item 持續記載。
- whitelist-log：scratchpad-cleanup 3、git-clean-gitignored-only 1；deny-log 最近一筆為 `rm -rf` 被擋（符合預期）。watermark 已更新（68, 2026-10-14）；pending-audit.json 不存在。
