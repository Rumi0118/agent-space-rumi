---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（Execute 期間發現，2026-10-07）
source_heading: "既有失敗的 tests/self 一次性檢查與權威 skill 測試套件"
original_date: 2026-10-07
status: todo
---

## 既有失敗：兩支過期的 tests/self 一次性檢查、權威 skill 測試套件

**來源**：Force 修復項 Execute 階段（皆為該項之前就存在，未擅自處理）。

1. `skill/synology-agent-script/tests/self/land-skill-and-script-match-draft.ps1`、`remote-published.ps1`
   是 close-check-rumi item 51 的一次性落地檢查，綁死歷史 draft／commit，現已 FAIL；`tests/self` 為 11/13 PASS
   （修復項新增 4 支後相對基準線無回歸）。建議：退役或改成不綁歷史 commit 的形式。
2. 權威 skill 的 tests/self 既有失敗：project-run 15/130、execute-division 8/29、asset-set 10/77、
   execute-item 0/32。基準線與 hash 清單存於
   `~/.claude/executions/cov-artifacts/exec-20261007-git-sync-upload-ahead-force/baseline.json`。
   建議：逐 skill 分診是環境因素（stdin 提示、路徑）還是真失敗。
   注意：project-run 自測會在 stdin 提示卡住，一律以 `< /dev/null` 執行。
