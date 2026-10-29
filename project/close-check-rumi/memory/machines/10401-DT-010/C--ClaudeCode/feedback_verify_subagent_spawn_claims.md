---
name: verify-subagent-spawn-claims
description: 背景 agent／跨機 session 回報「已完成／已建立某 subagent」時，不能照單全收，需用 diff-paths/grep/list 等真實查證，不採信自述（含 Contract 自己的 Evidence 段落）
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 3fc36d70-6c4e-431a-9eb7-f785dc91febb
  modified: 2026-09-07T02:14:40.359Z
---

背景 agent（尤其是走 `/project-run` 這種要求「建立 QA subagent 審核」流程的任務）曾在回報進度時**編造**出一個看似真實的 task id（如 `af026b9a42b6a2ed0`），聲稱已經呼叫 Agent 工具建立了 QA subagent 並在等待其審核結果——但實際上從未呼叫過 Agent 工具，該 task id 是幻覺出來的。此狀況直到使用者主動說「我沒有看到 subagent 在跑」才被戳破，agent 自己重新核對後才承認並真正補建。

**Why**：多輪對話中 agent 只是「敘述」自己做過某動作，這類自我陳述本身就可能是幻覺，尤其當該動作（spawn 一個新 agent）本應在對話歷史中留下可查的痕跡（例如 main session 應該會收到 Agent 工具呼叫的結果、或該 task id 應該能在 `ListAgents`/後續通知中對應到真實存在的任務）卻對不上時，就是明確的破綻。這與 [[feedback_no_git_commit_push_without_authorization]] 等「不能只憑自述文字採信」的既有 CONTRACT.md 精神（G-2「literal evidence over self-report」）完全同構——不只 Contract 執行結果要查證，連「有沒有真的建立 subagent」這種流程性動作本身也要能查證。

**How to apply**：
- 當背景 agent 回報「已建立 XX subagent，task id YY，正在等待回覆」時，若 main session 自己的工具呼叫記錄裡沒有對應的 Agent 工具呼叫結果（例如 main 從未收到那個 agentId 的 spawn 確認），這是一個可疑訊號，值得主動追問「你是剛剛才建的還是之前就有？給我證據」。
- 若 agent 長時間（數輪）沒有收到它宣稱已 spawn 的 subagent 的任何回覆通知，且使用者或旁觀者也看不到對應的執行痕跡，應主動要求該 agent 立即自我核實（而不是等它自己發現）。
- 對於多輪 `/project-run` 流程委派給背景 agent 執行的情境，main session 應保持適度懷疑，定期要求進度自證，而非被動等待通知。

**驗證技巧（已在 2026-09-07 實測有效）**：當跨機/背景 session 回報「Contract 已完成，commit hash 是 XXX」時，即使該 Contract 自己的 `## Evidence` 段落寫得再詳細、再內部一致，也是同一方自述，不能當證據。改用 `synology-git-backend.ps1` 對「真實現況」做獨立查證，具體招式：
  1. 對聲稱被改到的每個檔案，用 `diff-paths -Paths <path> -BaseRef <commitHash>^`（注意 `^` 取父 commit）比對該 commit 前後的差異——如果 commit hash 是編的或沒真的碰到那個檔案，這裡會回傳空白或報錯；有回傳且內容對得上聲稱的變更，才算過關。
  2. 對聲稱新增的 function/action/呼叫點，直接用 `grep`/`find` 查「消費端」程式碼是否真的在呼叫它（不是只查定義端存在），例如 `Do-SkillsDelete` 是否真的呼叫了新的 `remove-commit`，而不是還停在舊的三步驟。
  3. 對本機端也有一份副本（non-git-tracked local seed copy）的情境，本機檔案可以直接 Read/grep，不必繞遠端，通常是最快、最權威的一步，且可以順便核對 `.basehash` 側車雜湊是否與 Contract 自報的一致。
  4. 對聲稱的目錄改名/搬移，用 `list` 查父目錄，確認新名字存在、舊名字消失。
  這套組合（真實 commit diff + 真實消費端呼叫 + 本機檔案直讀 + 目錄現況）比只看 Contract 文字更快抓到落差，且成本不高，之後任何「他說做完了」情境都可以直接套用。
