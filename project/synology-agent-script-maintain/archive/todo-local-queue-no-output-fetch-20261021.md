# local-queue：queue.py 沒有取回「產出」sheet 的指令，Worker 跑完後結果只能手動從 Mac mini/表單撈

## 現象

```reverify
manual: 在 agent-framework skills/local-queue/script/queue.py 看 subcommand 清單是否仍只有 init/add/pull/work、沒有取回產出的指令
```

2026-10-21 缺口 5 實跑（ts-inv-meta／ts-inv-links／ts-inv-hashes 三個 task 全 PASS）後，queue.py 只有 `init`、`add`、`pull`（只拉輸入）、`work`，沒有把「產出」sheet 結果拉回本機的固定動作；本次驗收是手動 ssh Mac mini 讀 `~/local-queue/work/ts-inv-*` 再獨立 rc 重驗。

## 為什麼 agent 不能直接處理

要改 agent-framework 的 local-queue（治理資產），須走 /asset-set + /execute-division；且 owner item 已存在於 agent-workspace token-saving：`todo-worker-git-persistence-without-operator`（缺口 1），此處只記錄固定動作存在，不重複開機制 item。

## 建議下一步

依 token-saving `todo-local-autonomous-run.md`「2026-10-21 缺口 5 結論」的順序：先處理缺口 1（`[[todo-worker-git-persistence-without-operator]]`），屆時一併加 `queue.py fetch`（拉產出 sheet 到本機目錄）。

## 2026-10-22 補充（結案）

現象已不成立：agent-framework local-queue v0.3.0（token-saving converge item 第 2 步，commit c556839）`queue.py` 已有 `pull <task-id> <dest-dir> --output`，可把「產出」sheet 的結果拉回本機；`/local-item` 回收即用此路徑。另有 `list --item`、`purge --item`、`cancel`。
