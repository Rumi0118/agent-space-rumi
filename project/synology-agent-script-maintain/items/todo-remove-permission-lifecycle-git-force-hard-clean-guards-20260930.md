---
source: STATE.md
source_heading: "2026-09-30 新增待辦：移除 permission-lifecycle hard-deny 對 git push --force / git reset --hard / git clean -f 的攔截"
original_date: 2026-09-30
status: todo
---

## 2026-09-30 新增待辦：移除 permission-lifecycle hard-deny 對 git push --force / git reset --hard / git clean -f 的攔截

**來源**：本機另一 session，使用者先要求移除本機 `git-guard` hook（獨立於 permission-lifecycle 之外，只擋 `git commit`/`git push` 到 `git@git.synology.inc:snq/` 或 `synology/` protected namespace 的另一個 PreToolUse hook，已在該 session 直接處理完成：刪除 `hooks/git-guard/hook-pretooluse-git-guard.ps1`、移除 `settings.json` 內對應的 PreToolUse 註冊），接著在同一 session 進一步要求：`permission-lifecycle` 的 `hooks/hook-pretooluse-block.ps1` 裡以下三條 hard-deny 規則也要移除。

**現況（改動前，`hook-pretooluse-block.ps1` 內對應規則）**：
- `git reset --hard`：擋下，理由「discards changes permanently. Explain impact and ask the user to run manually.」
- `git clean -f`（含各種 flag 排列組合，如 `-fd`）：擋下，理由「deletes untracked files. Run git clean -n first and ask the user to confirm.」（注意：同檔案內另有 whitelist 例外，`git clean -X`/`-x` 只清 gitignored/全部 untracked 且較安全，不受此規則攔截）
- `git push --force` / `git push -f`：擋下，理由「can overwrite remote history. Ask the user to run manually.」

**要做的事**：從 `hook-pretooluse-block.ps1` 的 Job 1（Deny dangerous Bash/PowerShell operations）分支鏈中移除上述三條 `elseif` 判斷區塊，讓這三種指令不再被 hard-deny 攔截、直接放行執行（不再要求改走「使用者手動執行」路徑）。

**與本專案既有方向的關係**：README「方向二：免 allow 替代路徑」原本描述的是評估是否要*擴大* permission-lifecycle 硬攔截涵蓋範圍；這次待辦方向相反——是*縮小*既有硬攔截涵蓋範圍（拿掉三條規則），屬於同一機制下的反向調整，記錄於同一專案以利之後對照。

**執行方式**：使用者已在原 session 指示改動落地要走 `/asset-set` → 走現有 governed-asset 修改流程（而非直接本機改檔後手動 push），本項目待辦本身只記錄需求，實際改動執行與驗證結果應在完成後回填本檔案或建立對應完成記錄。
