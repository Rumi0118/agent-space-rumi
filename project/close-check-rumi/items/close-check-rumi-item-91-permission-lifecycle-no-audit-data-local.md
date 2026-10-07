# close-check-rumi-item-91：本機 permission-lifecycle 稽核無資料可跑（rule-log 不存在、analyze 腳本路徑不符）

## 現象

2026-10-08 步驟 6：在 `C:\ClaudeCode` 這台機器執行 `/permissions-organize`。`~/.claude/settings.json` 的 `permissions.allow` 是 0 條，雖有註冊 SessionStart／PreToolUse／UserPromptSubmit 三個 hook，但 `~/.claude` 下找不到任何 `rule-log.jsonl`、`watermark.json`、`pending-audit.json`。`permission-lifecycle-clean.ps1 -Action list-stale` 回 `rule-log is empty; cannot compute stale set.`；`-Action analyze` 回 `analyze-execution-log.ps1 not found next to this script`（該檔實際在 `skill/permission-lifecycle/` 根目錄，而 clean 腳本在 `script/` 下找它）。本次因此沒有移除、新增或合併任何 rule，也沒有更新 watermark（沒有 watermark 可更新）。

## 為什麼 agent 不能直接處理

沒有稽核資料，不能憑空判斷 stale 或高頻 pattern；hook 實際把資料寫到哪裡（或為何沒寫）、`analyze` 腳本該放在哪個位置，是 permission-lifecycle 資產設計層面的決定，需要使用者裁示，不是收尾時可自行修改的範圍。

## 建議下一步

先確認這台機器 hook 的設定路徑與資料目錄（`<permission-lifecycle-hook-script>` 解析結果）；若是資產目錄調整後 `analyze-execution-log.ps1` 的相對位置沒跟上，修 `permission-lifecycle-clean.ps1` 的查找路徑並補測試。相關：[[close-check-rumi-item-87-permission-lifecycle-watermark-json-untracked-blocks-space-verify]]、[[close-check-rumi-item-88-permission-lifecycle-signal-b-count-mismatch-and-no-rule-patterns]]。
