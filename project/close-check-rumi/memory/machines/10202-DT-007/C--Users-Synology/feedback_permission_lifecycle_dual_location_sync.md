---
name: feedback-permission-lifecycle-dual-location-sync
description: permission-lifecycle .ps1 檔案同時住在 SKILL 位置與 live hook 位置；只改 SKILL 位置 settings.json 不會生效
metadata: 
  node_type: memory
  type: feedback
  originSessionId: dcb34e5f-4c96-40b9-8acd-b001b14a4cc0
  modified: 2026-08-05T14:58:22.178Z
---

permission-lifecycle 的 5 個 `.ps1` 檔同時住兩處：

- **SKILL 位置**：`~/.claude/skills/permission-lifecycle/*.ps1`（asset-governance workflow 讀寫的來源）
- **Live hook 位置**：`~/.claude/hooks/permission-lifecycle/*.ps1`（settings.json 的 hook command 實際指向的目錄；slug `permission-lifecycle-hook-script` 對應此處）

兩處是**分離的檔案副本**（不是 symlink），跨機透過 NAS sync-mode 保持一致，但**本機修改一邊不會自動同步到另一邊**。

**Why**：v1.7.0 交付時 asset-governance workflow Step 11 只寫入 SKILL 位置，Step 12 驗證也只跑 SKILL 位置——line hook 停在 v1.6.2，settings.json 呼叫的仍是舊版；使用者以為升到 v1.7.0 生效了，實際上還沒。差點就這樣過 CP2 push 出去。

**How to apply**：
- 只要修 permission-lifecycle 的 `.ps1`（hook-pretooluse-block.ps1 / lib-analysis.ps1 / hook-session-start.ps1 / hook-userpromptsubmit-analysis-check.ps1 / analyze-execution-log.ps1 / 未來加的 CLI script），Step 11 write-local **必須寫兩處**（SKILL 位置 + live hook 位置），Step 12 驗證**必須跑 live hook 位置**（`~/.claude/hooks/permission-lifecycle/`）確認 settings.json 呼叫路徑生效。
- Step 12 evidence 要明列 live hook 檔案雜湊或 `Select-String -Pattern <new-symbol>` 命中確認。
- 更新 SKILL.md `.md` 檔（非 `.ps1`）不受影響——那些只住 SKILL 位置。
- 未來重構若能把兩處合為 symlink 或單一 canonical 位置就消除這條 hazard，但涉及 NAS sync-mode 契約，先當已知 gap 記錄。
- 這條規範跟 [[feedback-governance-updates-walk-own-workflow]] / [[feedback-governance-skill-updates-no-lightweight-shortcut]] 是同層級——workflow 走完不等於變更生效。
