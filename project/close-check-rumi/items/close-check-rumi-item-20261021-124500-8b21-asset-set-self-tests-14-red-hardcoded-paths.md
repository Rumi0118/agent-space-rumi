# asset-set 的 tests/self 有 14 支長期紅燈（寫死舊路徑與不存在的部署路徑）

## 現象
本 session 為了驗證 asset-set README 第 16 條改字，對 `agent-framework/skills/asset-set` 跑 `run-self-tests.ps1`：80 支中 66 GREEN、14 RED（放了鏡像目錄 `C:\ClaudeCode\tmp\mirrors\agent-framework\skills\asset-set` 之後；未放鏡像為 29 GREEN／51 RED）。紅燈來源皆為環境性：測試寫死 `C:\ClaudeCode\tmp\mirrors\...`、部署路徑 `~/.claude/commands/asset-set.md`、`~/.claude/claude-skills/...`，這些在目前機器上不存在。紅燈在本 session 改動之前就存在，沒有任何測試鎖定被改的那一條原文。完整紀錄寫在 `agent-workspace/asset-maintain/project-running-maintain/items/todo-gate-qa-round-can-not-finish.md` 的「完成紀錄（2026-10-20，①②③）」。

## 為什麼 agent 不能直接處理
修法有兩種取捨需要使用者價值裁示：把測試改成用環境變數解析路徑（符合 asset-set README 第 35 條），或把測試移除／改成不依賴部署副本；且改動 asset-set tests/self 屬使用者主管的治理資產，超出本 session 範圍（①②③ 與第 8 點）。

## 建議下一步
另開一個 item 處理：逐支列出 14 支紅燈與它們依賴的路徑，改成以 `$env:USERPROFILE` 與 clone 內相對路徑解析，改完重跑 `run-self-tests.ps1` 要求 80/80。

```reverify
manual: needs running asset-set self tests; no whitelisted read-only check
```
