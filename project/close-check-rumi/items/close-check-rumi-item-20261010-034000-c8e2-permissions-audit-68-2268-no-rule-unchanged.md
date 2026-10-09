# 2026-10-10 permissions-organize（/close-check-rumi 步驟 6）：user-wide 68／專案層 2268，僅移除 1 條，[NO RULE] 高頻 pattern 皆未加 rule

## 現象
- allow rule 條數（整理前 -> 後）：user-wide 68 -> 68／`C:\ClaudeCode\.claude\settings.local.json` 2268 -> 2267／`~/.claude/settings.local.json` 243 -> 243。
- 專案層清除：`Bash(mkdir -p /c/ClaudeCode/tmp-gate)`（已被 user-wide 涵蓋）；亂碼規則 0。
- `list-stale -Since 20`：無 stale。
- `analyze` `[NO RULE]` 高頻（16 組）與 2026-10-09 的 7c1e 記載相同：`powershell(.exe) -NoProfile -Command '& "…"'`（177x／146x／76x／61x）、`backend="$USERPROFILE/…synology-git-backend.ps1"` 包裝（164x／74x）、`cd … && git`（137x／106x／84x／70x）、`script-steward.ps1`／`synology-git-backend.ps1` 的 PowerShell 呼叫（130x／88x／82x／65x）。
- Consolidation suggestions 皆為可執行任意內容詞幹（`powershell -NoProfile -File *`、`-Command *`、`ssh -p 23231 -i *`、`mkdir -p *` 等），一律不合併、不加 rule。
- whitelist-log：scratchpad-cleanup 3、git-clean-gitignored-only 1，未過寬。deny-log 近 10 筆：`rm -rf` 4 筆、`-Force` 5 筆，皆為預期阻擋（含本輪 2026-10-10 兩筆誤擋：heredoc 內文字含 `rm -rf` 被 hook 擋，改寫措辭後通過）。
- watermark 已更新（68, 2026-10-10）；audit flag 不存在。
重驗方式：`permission-lifecycle-clean.ps1 -Action analyze` 看上述 pattern 是否仍為 `[NO RULE]`；`-Action clean-project-rules -ProjectSettingsPath <path> -DryRun` 看可移除項。

## 為什麼 agent 不能直接處理
- 詞幹為可執行任意內容，稽核規則不得合併成萬用字元；加 rule 等於放行任意命令。實際呼叫的固定腳本（`synology-git-backend.ps1`、`script-steward`）呼叫形式各異，無單一精準 rule；專案層 2267 條多為一次性長字串，整批清空屬價值裁示。

## 建議下一步
- 與 [[close-check-rumi-item-20261009-083000-7c1e-permissions-audit-68-2257-no-rule-unchanged]] 同一方向：把常用固定呼叫收斂成有明確參數的 work-script／wrapper 單一入口，再為該入口加精準 rule；並裁示是否清空專案層一次性規則（已從 2257 增至 2268）。
- 另：hook 對 heredoc 內文字比對 `rm -rf` 造成誤擋，可評估是否收緊比對到實際指令位置（permission-lifecycle 變更須走 asset-set）。
