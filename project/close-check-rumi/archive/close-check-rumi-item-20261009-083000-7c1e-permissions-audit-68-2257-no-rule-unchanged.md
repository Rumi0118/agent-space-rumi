# 2026-10-09 permissions-organize（/close-check-rumi 步驟 6）：user-wide 68／專案層 2257，無可移除項，[NO RULE] 高頻 pattern 皆未加 rule

## 現象
- allow rule 條數：user-wide `~/.claude/settings.json` 68／專案層 `C:\ClaudeCode\.claude\settings.local.json` 2257／`~/.claude/settings.local.json` 243。整理前後皆同（68/2257/243 -> 68/2257/243）。
- `clean-project-rules -DryRun`（兩個專案層檔）：亂碼規則 0、已被 user-wide 涵蓋 0，無可移除項，故未實跑。Consolidation suggestions 皆屬可執行任意內容詞幹（`powershell -NoProfile -Command *`、`cd *`、`mv *`、`rmdir *`、`sed -n/-i`、`tee *`、`export *`、`python3 -c *`、`node -e *`、`bash *`、`cmd //c *`、`Stop-Process *`、`ssh -i *`）或含一次性路徑（scratchpad／UUID／tmp），依規則只回報、不合併。
- `list-stale -Since 20`：無 stale（68 條現行規則）。
- `analyze` `[NO RULE]` 高頻：`powershell.exe -NoProfile -Command '& "C:\Users\Sy…`（177x）、`backend="$USERPROFILE/.claude/skills/synology-git-…`（164x）、`powershell -NoProfile -Command "& 'C:\Users\Synolo…`（146x）、`cd "C:\Users\Synology\.claude\claude-skills" && git …`（137x）、PowerShell `& "C:\ClaudeCode\work-script\script-steward\script…`（130x）、`& "…\synology-git-backend\…`（88x）等；皆為「`-Command` 包裝＋動態參數」或 `cd … && …` 複合命令。
- whitelist-log：scratchpad-cleanup 3、git-clean-gitignored-only 1，皆為預期用途，未過寬。deny-log 近 5 筆：4 筆強制旗標（-Force）、1 筆 `rm -rf`，皆為預期阻擋。
- watermark 已更新（count 68, 2026-10-09）；audit flag 不存在。
重驗方式：`permission-lifecycle-clean.ps1 -Action analyze` 看上述 pattern 是否仍為 `[NO RULE]`；`-Action clean-project-rules -ProjectSettingsPath <path> -DryRun` 看可移除項。

## 為什麼 agent 不能直接處理
- 高頻 pattern 的詞幹是 `powershell -Command`／`cd`，屬可執行任意內容，稽核規則不得合併成萬用字元；加 rule 等於放行任意命令。
- 同類命令實際在呼叫固定腳本（`synology-git-backend.ps1`、`script-steward`），但呼叫形式（`-Command '& "…" -Action …'` 包裝、cd 前綴）各異，無法用單一精準 rule 涵蓋；是否把呼叫形式標準化成直接 `-File` 呼叫並加精準 rule 需使用者裁示。
- 專案層 2257 條多為一次性長字串，是否整批清空屬價值裁示（`clean-project-rules` 只做移除亂碼與被 user-wide 涵蓋者）。

## 建議下一步
- 沿用 [[close-check-rumi-item-20261009-070000-e5b1-permissions-no-rule-ssh-cd-fwchecks-rerun]] 與 [[close-check-rumi-item-20261008-214500-a3f7-permissions-no-rule-arbitrary-exec-patterns]] 的方向：把 NAS 固定操作與 synology-git-backend 呼叫標準化為直接 `-File` 呼叫，再對該腳本加精準 rule（`add-rule -DryRun` 先行）。
- 使用者裁示是否整批清空專案層 2257 條一次性規則（規模遠大於 e5b1 記錄的 455，持續膨脹）。
