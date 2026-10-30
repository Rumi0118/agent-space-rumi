# asset-maintenance 的 /auto-project-run review-4 沒切本地 task，cov-23 的 PASS task 也還沒回收

## 現象

2026-10-30 本 session 對 `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance` 跑 `/auto-project-run` review（上游 commit b56a57a8）。review-4「收 → 報 → 切」實際執行的情況：

- 只對當輪新增的 3 個 item 上了分類 task（delegate 目錄 `am-split-archive-item-two-column-done-index-1030`、`am-split-gate-qa-note-cov-23-non-ascii-1030`、`am-split-list-runnable-ignores-moved-in-1030`）。這 3 個 task 目錄沒有出現在上游 delegate/ 底下。
- 其他 item 的「分列檢查」一律寫成「接受第無列／沒有本地列，不切 task」，或沿用舊的「由 /project-run 自做（2026-10-28 使用者指示）」。結果一個 task 都沒切。實際上 2026-10-28 那句指示只適用於 run-3 當下選中的那一項。
- cov-23 那一項的分類 task 已經 PASS，但沒有依 Collect 回收進 item。

使用者在 session 中問「你剛剛跑 auto-project-run 是不是沒有把任務放到 local-item 上」，答案是對，確實沒有。同一個機制缺口在 agent-workspace-maintain 也發生過，已另記在 agent-space-rumi `project/space-install/items/todo-auto-project-run-queue-withdraw-only-for-current-run-20261030.md`。

本 session 暫存 worktree 中沒上上游的 delegate 檔案，包括上面 3 個 task 目錄，以及 `am-split-asset-set-{execute-check-reference-stale,selftests-preexisting-failures}-r3` 的 out/review/log。這些已用 archive-move 封存到 `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\am-rev2-leftover-20261030.zip`（SHA256 7518A9C94E0FB9D3C8795B38D143E9E0F9215FE47BB7D82CC514EA25FDB2562A），zip 內附 `diff-vs-upstream-*.patch` 與 `status.txt`。

```reverify
check: nas grep -rl 不切 task /home/jenkins/agent-workspace/asset-maintain/asset-maintenance/items
still-true-if: nonempty
manual: cov-23 分類 task 是否已回收、其餘 item 是否已重新切 task，需讀 item 的本地佇列段判斷
```

## 為什麼 agent 不能直接處理

補做要在 asset-maintenance 重跑 review-4：每個待辦 item 都上分類 task，回收後逐列檢查，再切 task。這要花很多本地佇列時間，也要逐列判斷 label。這已經是新一輪的 /auto-project-run review，不是收尾能順手做完的事。另外，「由 /project-run 自做」這類舊標記什麼時候失效，牽涉 auto-project-run 的機制修改，space-install 那個 item 正在處理。照「處理機制，不直接處理問題」，要等機制改好再重跑，避免又照舊標記跳過切分。

## 建議下一步

1. 先完成 space-install 的 `todo-auto-project-run-queue-withdraw-only-for-current-run-20261030`：讓 review-4 不再因為舊的「/project-run 自做」標記或「接受第無列」而跳過切分。
2. 再對 asset-maintenance 跑一次 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance`（review）：先回收 cov-23 的 PASS task，再對每個待辦 item 依 review-4 做分類與切分。
3. 需要時，從上面的 zip 取回 3 個 1030 task 目錄重上佇列；不取回的話，直接重切即可。
