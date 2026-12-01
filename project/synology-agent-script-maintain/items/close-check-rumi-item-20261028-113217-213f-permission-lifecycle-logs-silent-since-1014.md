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

## 2026-10-29 12:40 追加（機器 10206-DT-016，/close-check-rumi 步驟 7）

- 本機同樣：`analyze` 回 `No Bash/PowerShell/Edit/Write entries in window: after 2026-10-29T11:49:35`。本 session（Claude 桌面版 Code 分頁，cwd `C:\AI_cowork`）從約 11:00 起跑了數十次 Bash，沒有任何一筆進 log。
- 本機資料目錄 `C:/Users/Synology/.claude/hooks/permission-lifecycle/` 各 log 最後修改：execution-log 2026-10-28 09:52:18、autoallow-log 10-28 09:51:23、rule-log 10-28 09:46:03、deny-log 10-27 16:58:28、whitelist-log 10-25 10:41:02。
- 新發現的事實：專案層 `C:\AI_cowork\.claude\settings.local.json` 的 PreToolUse 鏡射（memory `project_pretooluse_hook_dispatch_broken` 所記的「永久鏡射」）指向 `C:\Users\Synology\.claude\hooks\permission-lifecycle\hook-pretooluse-block.ps1`，但該檔已不存在：程式碼在 2026-10-17 被 `/space-install` 搬到資料目錄的 `archive/stale-code-20261017022708/`，現行唯一一份在 `~/.claude/skills/permission-lifecycle/hooks/`。同檔還有其他鏡射指向不存在的舊路徑（例如 `~/.claude/tools/synology-git-backend/hooks/...`）。
- 這不是完整解釋：鏡射在 10-17 就失效，log 卻寫到 10-28，代表 10-28 前另有途徑（例如 user-wide 註冊在其他類型 session 有被呼叫）。`/space-verify` 本輪仍回報 3 個 hook 為 REGISTERED（user-wide）。哪一種 session 會呼叫 user-wide hook，本輪沒有實測。

建議下一步補充：
3. `ensure-hooks.ps1` 只管 user-wide `settings.json`；若專案層鏡射仍需要，把它納入 `ensure-hooks.ps1` 一起維護路徑（或確認鏡射已不需要後移除），不要再讓舊路徑殘留。
4. 分別在 CLI session 與桌面版 Code 分頁各跑一次 `ls`，看 execution-log 是否更新，分辨是哪一種 session 不呼叫 user-wide hook。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：permission-lifecycle 的 `execution-log` 自 10-28 停寫，另有專案層鏡射指向已不存在的 hook 路徑，屬 hook 維護；次要：`ensure-hooks.ps1` 牽涉 space-install
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
