---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 結果形狀與呼叫端問題（requested_paths、temp worktree、merge-ff、wrapper）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- FileMap 模式 `requested_paths` 為空白串接字串；`push-files` 的 `requested_paths`。
- `sync-upload-ahead -TempWorktree` 留下發布前內容的暫存樹；`merge-ff` 髒樹檢查早於 noop 判斷。
- 其他以雙引號組遠端命令的地方可能有 PS5.1 引號被吃掉的問題（逐一盤點）。
- F7：`nas-rev-sync` 在 stub backend 下的 `counts_known`；F2：wrapper `Invoke-Backend` 對非 0 exit 直接 throw。
- wiki-save／ingest／lint 的 `-Paths` 部分已在 [[todo-sgb-spec-callers-alignment-20261020]]。
