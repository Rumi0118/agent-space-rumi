# 2026-10-15 uncheckable 實作後遺留：test-deploy 環境失敗、execution-log 重複寫入、驗收 7 重跑

## 現象

1. permission-lifecycle 的 `tests/self/test-deploy.ps1` 有 2 個失敗：`~/.claude/hooks/permission-lifecycle` 仍有舊程式碼副本，`settings.json` 仍有舊 PreToolUse hook 註冊。與本次改動無關，未對乾淨基線驗證。
2. `execution-log.jsonl` 疑似同一指令重複寫入（實作 uncheckable item 時觀察到，範圍外）。
3. synology-agent-script-maintain 的 `todo-permissions-organize-uncheckable-command-prompts-20261014` item 驗收 7 需日後重跑 analyze 比對：基線 459/777，本輪 471/789；該 item 尚未封存、STATE.md 未更新。

重驗方式：(1) 執行 `tests/self/test-deploy.ps1` 看是否仍 2 失敗；(2) 檢查 `~/.claude/hooks/permission-lifecycle` 目錄是否存在；(3) analyze 的 `[UNCHECKABLE]` 占比是否下降。

## 為什麼 agent 不能直接處理

1 涉及刪除使用者本機舊 hook 與改 settings.json 的 hook 註冊，影響即時生效的權限攔截，需確認新舊哪個為準；2 為範圍外觀察，使用者已指示範圍外事項不處理；3 需等實際使用一段時間後才有可比數據。

## 建議下一步

1 確認 SKILL 現行 hook 路徑後，移除舊副本與舊註冊再重跑 test-deploy；2 追查 hook 的 log 寫入點是否被註冊兩次；3 數日後重跑 analyze，占比顯著下降即封存該 item 並更新其 STATE.md。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```
