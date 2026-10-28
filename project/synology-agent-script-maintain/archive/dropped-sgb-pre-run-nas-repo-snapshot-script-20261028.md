# project-run 開始前沒有固定動作對 NAS 三個 repo 取 git status / git log -1 快照，Contract 指定的前後比對缺證據

## 現象

（2026-10-28，收尾掃描 Intent 2：不需要 LLM 介入的固定動作，只記錄動作存在，不在本次動手）：`todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025` 的 Contract 標準 13 要求「NAS 端 `git status`／`git log -1` 前後比對」，但該 run 開始前沒有人取快照，/gate-qa 第 1、2 輪的 qa-15.13 都因此答 no，是第 2 輪非收斂停止的原因之一（見該 item 的 Handoff 紀錄）。事後兩次讀取不能證明 run 期間 NAS `agent-framework` HEAD 的移動不是本 run 造成。

## 方向

寫一支腳本（建在 `synology-git-backend` 的唯讀 `status`、`rev-parse` 或 `nas-rev-sync` 之上，不新增 backend action）：對 agent-framework、agent-knowledge、agent-workspace、agent-space-rumi 四個 NAS repo 各輸出 `git status --porcelain` 與 `git log -1 --format=%H`，附時間戳記，寫成一個檔供 run 開始時、結束時各取一次並機械比對差異。腳本只讀，不寫 NAS。由 `/project-run` 在 `start` 標記前呼叫，輸出貼進 item 的 Session Log；之後 qa-15.13 型的標準可直接引用這兩份快照。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:9; items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md:45, :1126 (Handoff step 1) | deviation: The new snapshot script, its required call from `/project-run` before `start`, and the fourth repo (agent-space-rumi) have no SPEC section or user ruling. The Handoff says to take the snapshot at run start with existing read-only actions (`nas-rev-sync`/`status`), which replaces the new script.

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：本輪 simply-check（見上方答案行）判定本項要求的限制或機制沒有 SPEC 章節或使用者原話出處，可由刪除或「未檢查」註記取代。使用者裁示（2026-10-28，AskUserQuestion 原文選項）：「全部封存 dropped（建議）」。
