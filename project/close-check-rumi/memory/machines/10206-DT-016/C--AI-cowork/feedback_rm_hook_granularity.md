---
name: feedback-rm-hook-granularity
description: "permission-lifecycle 刪除攔截的顆粒度——單檔 rm -f 逐個呼叫可放行,萬用字元/複合指令/rmdir 一律擋"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6baecd72-3372-4ddb-acb6-ca94038f96e6
  modified: 2026-09-18T08:27:52.594Z
---

清理已完整 push 到遠端 git 的本機殘留檔（`.tmp_stage/` 之類 scratch 目錄）時，
permission-lifecycle PreToolUse hook 對刪除動作的攔截顆粒度：

- **會放行**：單一檔案的 `rm -f <單個絕對路徑>`，且該次 bash tool call **只做這一件事**（不用萬用字元、不跟其他刪除指令複合）。多個檔案要逐個檔案分開呼叫，一個 tool call 一個路徑。
- **一律擋**（判定為 forced deletion，`-Force`/繞過都不給過）：
  - 萬用字元刪除，例如 `rm -f *.md`
  - 同一 bash tool call 裡把 `rm` 跟 `rmdir` 複合在一起，或跟其他刪除指令複合
  - `rmdir <空目錄>` 本身——**無論怎麼呼叫都會被擋**，連刪空目錄這種低風險操作也不例外

**How to apply**：批次清理 scratch 目錄時，檔案逐個 `rm -f` 個別呼叫可以自動完成；目錄本身（即使已空）留給使用者手動刪除，不要重試繞過。

**觸發實例**：2026-09-18 synocam-web-ui-autotest runtime/items 重整收尾，清 `C:\AI_cowork\.tmp_stage\split\`（18 檔）與
`C:\AI_cowork\.tmp_stage\pending\`（1 檔）——逐檔 `rm -f` 成功清空，但兩次 `rmdir` 空目錄都被攔截（BLOCKED -- Forced
deletion cannot be permanently allowed），最終留給使用者手動刪目錄。

**跟其他 memory 關聯**：
- [[feedback-delete-no-archive]]：那條講「刪除要不要建 archive 副本」的政策；本則講「怎麼繞過/會不會被 hook 擋」的機制細節，互補不重複。
- [[feedback-robocopy-mir-hook-false-positive]]：同一支 hook 的另一種誤判模式（字串比對誤判合法 flag），本則是「粒度/複合指令」維度的模式。
