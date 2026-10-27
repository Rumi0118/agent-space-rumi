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

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 permission-lifecycle hook 的同類 item 已有先例移往該專案（本專案 STATE item 10「已搬移（2026-10-01）至 synology-agent-script-maintain」）；`synology-agent-script-maintain/STATE.md`「範疇」含本機安裝與設定
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 2026-10-27 結案（/auto-project-run 第 13 輪）

替代證據：f899c0b 與設定檢查確認第 1、2 點不再成立；第 3 點（驗收 7 重跑）由 `items/todo-permissions-organize-uncheckable-command-prompts-20261014/item.md` 追蹤。
