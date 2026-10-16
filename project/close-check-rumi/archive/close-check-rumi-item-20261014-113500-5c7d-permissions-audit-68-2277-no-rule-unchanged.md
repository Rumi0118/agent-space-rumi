# 2026-10-14 permissions-organize（/close-check-rumi 步驟 6）：user-wide 68／專案層 2277+243，僅移除 1 條，[NO RULE] 高頻 pattern 皆未加 rule

## 現象
- user-wide 68 條（無 stale）、`C:\ClaudeCode\.claude\settings.local.json` 2277 -> 2276、`~/.claude/settings.local.json` 243 不變。僅移除 `Bash(mkdir -p /c/ClaudeCode/tmp-gate)`（已被 user-wide 涵蓋）。
- `analyze` 的 [NO RULE] 前列（17 個 pattern，最高 177x）：`powershell(.exe) -NoProfile -Command '& "..."'`、`cd <dir> && git ...`、`export MSYS_NO_PATHCONV=1 ...`、變數賦值後呼叫 synology-git-backend、`powershell -NoProfile -ExecutionPolicy Bypass -Command`、PowerShell `& "C:\ClaudeCode\work-script\..."`（該路徑已失效，見 MEMORY `reference_synology_git_backend_identity_location`）。
- 專案層 consolidation 建議（`powershell -NoProfile -ExecutionPolicy Bypass *`、`powershell.exe -NoProfile -Command *`、`mv *`、`bash *`、`cd *` 等）皆屬可執行任意內容，未合併。
- whitelist-log 4 筆（scratchpad-cleanup 3、git-clean-gitignored-only 1，皆 8 月，未過寬）；deny-log 最近為 2026-10-08 的遞迴強制刪除與強制旗標擋下，皆為預期行為。watermark 已更新（68, 2026-10-14）；pending-audit.json 不存在。
- 重驗方式：`permission-lifecycle-clean.ps1 -Action analyze` 看上述 pattern 是否仍為 [NO RULE]。

## 為什麼 agent 不能直接處理
- 這些 pattern 的詞幹（`powershell -Command`、`cd`、`export`、變數賦值後呼叫）可執行任意內容，加萬用字元 rule 等於放行任意指令，依 permission-lifecycle §D 與 permissions-organize 規定不得加；帶動態參數又沒有對應腳本者，稽核中不即興造腳本。
- 與 [[close-check-rumi-item-20261011-210957-b4ba-no-rule-cd-compound-not-ruled]]、[[close-check-rumi-item-20261011-210957-1564-analyze-no-rule-false-positive]]、[[close-check-rumi-item-20261010-034000-c8e2-permissions-audit-68-2268-no-rule-unchanged]] 同一組現象，無新增類型。

## 建議下一步
1. 使用者裁示是否把最高頻的「呼叫 synology-git-backend」包成固定 wrapper script（以 -Action 為參數），再對該 script 加單一 rule，取代每次不同的 `powershell -Command '& ...'`／變數賦值組合。
2. 專案層 2276 條 rule 累積過多，可裁示是否整批清空 `C:\ClaudeCode\.claude\settings.local.json` 改靠 user-wide。
