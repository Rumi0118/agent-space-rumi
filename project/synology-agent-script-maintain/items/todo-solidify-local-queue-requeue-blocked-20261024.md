# todo：把「BLOCKED task 加失敗原因、換新 id 交回本地 AI 重寫並重上佇列」固化成 local-queue 指令（2026-10-24）

## 現象
token-saving 專案（agent-workspace `asset-maintain/token-saving`）2026-10-23～24 的 session 中，local-queue 回報 14 筆 task BLOCKED（`ts-cut-docfix-3b`～`6b`、`ts-fix-docfix-1`／`2`、`ts-cut-slides-2`～`9`）。依 local-queue SKILL「Stuck」節，每筆都要：複製 `delegate/<old-id>/` 成 `delegate/<new-id>/`（排除 `out/`、`.prl/`、`prl-run.log`、`result.md`）、把 `task.md` 的 `task-id: <old>` 換成 `<new>`、在 `task.md` 檔尾附加 `## Failure reason (previous attempt <old>, BLOCKED)` 段、再 `queue.py add <new-dir> --item <item> --by <name>`。這組動作完全機械、不需要 LLM 判斷（失敗原因文字可由呼叫端帶入），本 session 是在 `C:/tmp/ts-requeue.py` 臨時寫腳本處理，前一輪（`ts-fix-ts1-3b` 等）也手寫過一次；換 session 就要重寫，耗 token。
- local-queue `script/queue.py` 目前的子指令只有 init／add／pull／cancel／list／purge／work，沒有 requeue 類指令。

```reverify
cmd: grep -c "requeue" "$HOME/.claude/skills/local-queue/script/queue.py"
expect: 0
```

## 為什麼 agent 不能直接處理
close-session-check 收尾要求規定「加入待辦」只記錄固定動作存在，「動手固化」要使用者另外裁示；local-queue 是 agent-framework 的治理資產，改它要走 /asset-set + /execute-division，且指令介面（新 id 命名規則、失敗原因由誰產生、是否一併改 item 的本地佇列節）需使用者決定。

## 建議下一步
1. 介面草案：`queue.py requeue <task-dir> <new-id> --reason-file <path> --item <item NAS path> --by <name>`，做「複製（排除 out/.prl/prl-run.log/result.md）→ 換 task-id 行（找不到就拒絕）→ 檔尾附失敗原因段 → add」，新 dir 已存在就拒絕。
2. 是否順便輸出 item 本地佇列節要新增的列（`| <new-id> | <產出路徑> | 待回收 |`），讓 Claude 只做貼上與判讀。
3. 參考實作：本 session 的 `ts-requeue.py` 邏輯已完整寫在本項第 1 點；實際產出可見 token-saving `delegate/ts-cut-docfix-3c/task.md` 檔尾的 Failure reason 段。
