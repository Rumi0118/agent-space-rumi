---
source: STATE.md
source_heading: "2026-09-30 新增待辦：移除 permission-lifecycle hard-deny 對 git push --force / git reset --hard / git clean -f 的攔截"
original_date: 2026-09-30
status: done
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

**執行結果（2026-09-30，已完成）**：透過 `/asset-set` 完成三條規則的移除：
- 編輯 `hooks/hook-pretooluse-block.ps1` 兩處副本（canonical `agent-space-rumi/skill/permission-lifecycle/hooks/` 與 deployed `~/.claude/hooks/permission-lifecycle/hooks/`）：從 Job 1 分支鏈移除 `git reset --hard`／`git clean -f`／`git push --force`(`-f`) 三個 `elseif` 區塊，並移除因 `git clean -f` 移除而失去存在意義的 `git-clean-gitignored-only` whitelist 條目；保留 `rm -rf`、`del /f`／`rmdir /s`、`git restore .`／`git checkout -- .`、`git branch -D`、rule (a) raw-ssh-rumilu、rule (b) `-Force` 授權檢查等其餘規則不變。
- 同步更新 `SKILL.md`（frontmatter `version: v1.12.0` → `v1.14.0`，硬攔截表格、whitelist 表格、Limitations 章節）與 `README.md`（破壞性操作說明段落）反映此次變更。
- 兩處副本皆以 stdin-piped JSON 對 hook script 直接 smoke-test 驗證：`git reset --hard HEAD`／`git clean -f`／`git push --force origin master` 現在不再輸出 deny JSON（正常放行）；`git branch -D`／`rm -rf`／`git checkout -- .` 仍正確輸出 deny JSON。
- 透過 `synology-git-backend.ps1 -Action publish` 發布 canonical 三檔（`README.md`／`SKILL.md`／`hooks/hook-pretooluse-block.ps1`）至 `git.synology.inc:rumilu/agent-space-rumi.git`，commit `6075b6a`（`c70383c..6075b6a`）。
- deployed 副本（`~/.claude/hooks/permission-lifecycle/`）不受版控，僅本機直接編輯同步，未推送。
