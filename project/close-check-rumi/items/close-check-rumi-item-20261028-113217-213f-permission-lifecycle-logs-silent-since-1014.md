# permission-lifecycle 的 execution-log 自 2026-10-28 10:14 起停止寫入，本輪 /permissions-organize 審核窗口無資料

## 現象
- 2026-10-28 11:32 跑 /close-check-rumi 步驟 6（/permissions-organize）時，`permission-lifecycle-clean.ps1 -Action analyze` 回 `No Bash/PowerShell/Edit/Write entries in window: after 2026-10-28T10:32:17`。
- 資料目錄 `C:/Users/Synology/.claude/hooks/permission-lifecycle/` 下各 log 的最後修改時間如下：
  - `execution-log.jsonl`：2026-10-28 10:14:08
  - `autoallow-log.jsonl`：09:50:45
  - `rule-log.jsonl`：09:43:00
  - `deny-log.jsonl`：2026-10-27 23:18:33
  - `whitelist-log.jsonl`：2026-10-27 10:07:21
- 10:14 之後本 session（`C:/ClaudeCode`，transcript `6d2d5670-0028-4bb5-bc72-3fa110843a6c.jsonl`）跑了數十次 Bash，含多次 `synology-git-backend.ps1` 發布與 `rm -rf /c/tmp/...`、`rm -rf ~/.claude/agent-space-rumi/skill/close-check-rumi-scan/script/__pycache__`。這些都沒有留下 execution-log、deny-log 或 whitelist-log 紀錄，而 10-27 以前同類 `rm -rf` 都有 deny-log 紀錄。
- 同一輪步驟 4 的 `/space-verify` 回報這 3 個 permission-lifecycle hook 為 REGISTERED，`~/.claude/settings.json` 也確實有 SessionStart／PreToolUse／UserPromptSubmit 三段設定。也就是設定存在，log 卻不再寫入。
- 本輪 watermark 已更新到 `2026-10-28T11:32:08`。

```reverify
manual: log 在本機 Windows 資料目錄，NAS 白名單指令無法重驗；看 execution-log.jsonl 最後修改時間是否晚於 2026-10-28T11:32，且下一次 analyze 窗口有紀錄
```

## 為什麼 agent 不能直接處理
- hook 不會報錯（失敗一律 `exit 0`），本 session 看不出它是沒被呼叫，還是被呼叫了卻寫檔失敗。可能的原因不只一種：session 中途 compaction 或改用 auto 權限模式後 hook 的行為、PreToolUse 只在某些路徑記錄、資料目錄被鎖住。要逐一實測，才能分辨原因。
- 修 hook 或改記錄邏輯都屬於 governed asset `permission-lifecycle` 的改動，要走 /asset-set + /execute-division，不能在收尾流程中直接動手。

## 建議下一步
1. 開一個新 session，跑一次 `ls` 之類的簡單 Bash，接著看 `execution-log.jsonl` 的最後修改時間有沒有更新：
   - 有更新：問題侷限在長 session 或 compaction 之後。
   - 沒更新：在 PowerShell 手動執行 `hooks/hook-pretooluse-block.ps1`，餵一段範例 stdin JSON，看能不能寫入 log。
2. 確認原因後，在 permission-lifecycle 的維護專案開 item，修法走 /asset-set + /execute-division。
3. 修好前，/permissions-organize 的 `[NO RULE]`／`[UNCHECKABLE]` 審核會漏看這段期間的指令。修好後可用 `analyze -All` 補看一次。
