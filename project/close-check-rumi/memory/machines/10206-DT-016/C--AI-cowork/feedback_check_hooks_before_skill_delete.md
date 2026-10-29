---
name: feedback-check-hooks-before-skill-delete
description: "廢除 SKILL 前先 grep settings.json 找 hook；hook 實體位置可能在 work-script/ 而非 skills/；先更 settings 再刪 script"
metadata:
  type: feedback
---

**規則**：廢除／整併 SKILL 前，先全域 grep `settings.json` 找有沒有 hook 指向該 SKILL 相關的 script **實體位置**；hook 引用的實體位置可能不在 `~/.claude/skills/<name>/` 或 `~/.claude/scripts/<name>/`，而在 `C:\ClaudeCode\work-script\<name>\`（家用機平鋪慣例）。**先更 settings.json 移除 hook block 再刪 script 檔**，否則每次 session start 會嘗試呼叫不存在的檔案。

**Why**：2026-07-31 force-workflow-build 廢除時，Phase 1 盤點只查了 `~/.claude/scripts/force-workflow-build/` 一個位置，漏了 `C:\ClaudeCode\work-script\force-workflow-build\script\`（含 hooks-userprompt.ps1 / hooks-stop.ps1）——這個路徑正是 `settings.json` UserPromptSubmit / Stop hook 引用的實體 script。若直接照 Phase 1 盤點刪，settings.json 兩個 hook 會 dangling、session start 每次報錯。實際 Phase 5 執行時發現此問題、補救順序為：先更 settings.json 移除 2 hook block → 再刪 work-script 目錄。

**How to apply**：
1. 盤點階段：`grep -r "<skill-name>" ~/.claude/settings.json` 必做，看有無 hook 或 permission rule
2. 盤點階段：檢查 `C:\ClaudeCode\work-script\<skill-name>\` 是否存在（家用機平鋪慣例，非 `.claude/scripts/`）
3. 順序：先修 settings.json（移 hook block 移 permission rule）→ 再刪 script 目錄 → 最後刪 SKILL 目錄
4. Windows 上 `settings.json` 移除 JSON block 後、必用 `python -c "import json; json.load(open(...))"` 驗 valid（trailing comma 常見坑）
5. 對照對象也含：其他 SKILL 引用（e.g. work-mode 的 hooks-snippet-windows.json 註解）、MEMORY 檔、CHANGELOG 引用

**判斷邊界**：適用「有 hook / permission / script 依賴」的 SKILL；純文件型 SKILL（沒 script、沒 hook）不需要走這套。
