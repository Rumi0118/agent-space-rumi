# item 93：`/permissions-organize` analyze 的候選 rule 全是暫存目錄路徑，未自動新增

**日期**：2026-10-08

## 現象

`permission-lifecycle-clean.ps1 -Action analyze`（從 `~/.claude/hooks/permission-lifecycle/` 執行）列出重複出現但無對應 rule 的 Edit/Write 路徑，如 `Edit(C:\ClaudeCode\tmp\prm-exec\**)`、`Edit(C:\ClaudeCode\tmp\fw-route\**)`、`Edit(C:\ClaudeCode\tmp_project_run\branch3-artifacts\**)`、`Write(C:\ClaudeCode\tmp\aw-clone\asset-maintain\**)`、`Write(C:\ClaudeCode\07-plans-draft\install-mechanism-unification\staging\**)`、`Write(C:\Users\Synology\.claude\commands\*.md)`。`list-stale` 無 stale rule（53 條現行 rule 皆在近 20 筆快照出現）。本次因此 stale 移除、新增 rule、wildcard 合併皆為「無」，只做了 `update-watermark`（count=53, 2026-10-08）與 `clear-audit-flag`。

## 為什麼 agent 不能直接處理

這些路徑多是一次性任務的暫存子目錄，逐條加 rule 會讓清單膨脹且很快變 stale；改成 `C:\ClaudeCode\tmp\**` 這類寬 wildcard 則放寬寫入範圍。`Write(~/.claude/commands/*.md)` 更涉及部署產物保護（commands 目錄是唯讀鏡像）。範圍取捨是權限政策判斷，需使用者裁示。

## 建議下一步

1. 決定是否接受單一 `Edit|Write(C:\ClaudeCode\tmp\**)` 與 `tmp_project_run\**` 的寬規則（一次取代這幾條候選）。
2. `commands\*.md` 的 Write 維持不加，改走 deploy 流程。
3. 裁示後用 `permission-lifecycle-clean.ps1 -Action add-rule`（先 `-DryRun`）執行，並再跑一次 `analyze` 確認候選消失。
