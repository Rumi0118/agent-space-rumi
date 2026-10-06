# item 73：`agent-workspace` NAS working tree 第三度有併發 session 未提交異動；本輪 `pull --rebase --autostash` 造成一次 stash 衝突（已手動復原）

來源：`/close-check-rumi` 2026-10-06 步驟 2（本 session 為 execute-item-tdd-maintain 投影片對應整理）。與 [[close-check-rumi-item-68-agent-workspace-nas-tree-concurrent-session-wip-uncommitted]]、[[close-check-rumi-item-70-agent-workspace-nas-tree-concurrent-wip-second-recurrence]] 同型，第三次出現。

## 現象

- `agent-framework`（`2edeb2d`）、`agent-knowledge`（`1a6f6a7`）、`agent-space-rumi`（`830af21`）NAS／上游一致且乾淨；本機 clone 的 agent-framework、agent-space-rumi 已 `merge --ff-only` 對齊。
- `agent-workspace` NAS 工作樹有約 10 筆其他 session 的未提交異動（`agent-workspace-maintain`、`project-running-maintain`〔含 `git mv` 做到一半的 `todo-slides-project-run.md`→`archive/done-slides-project-run.md`〕、`synocam-web-ui-autotest/runtime/items`），且 NAS 本地落後上游 16 commit。
- 本 session 只提交自己的一個檔案（`asset-maintain/execute-item-tdd-maintain/STATE.md`，`9a12269` 已 push，三層一致）。
- 為了 rebase 用了 `git pull --rebase --autostash`，stash 還原時 `project-running-maintain/STATE.md` 與上游同段落衝突（雙方都是新增列）。已手動保留雙方內容、移除衝突標記、`git reset` 取消 index、`stash drop`。其餘 9 筆異動原樣還原為未提交狀態。

## 為什麼 agent 不能直接處理

- 這批異動屬另一個仍在進行的 session，內容可能是半成品（有進行到一半的 `git mv`），代為 commit 會把中間狀態固化進歷史。
- 衝突解法（保留雙方新增列）是依內容判斷的，擁有該檔的 session 可能有不同意圖。

## 建議下一步

1. 負責 `project-running-maintain`／`agent-workspace-maintain`／`synocam-web-ui-autotest` 的 session 完成後自行 commit+push；驗證 `project-running-maintain/STATE.md` 已完成索引表含「/project-run 運作方式」投影片與 `/project-run 完成後收尾步驟…` 等列、且無衝突標記。
2. 收尾流程改進：NAS 端工作樹有他人 WIP 時，優先用「只 commit 自己的路徑、`git pull --rebase` 前不 autostash（先 `git fetch` 後用 `git merge-base` 判斷，必要時等對方完成）」，避免觸碰別人的未提交檔案。可併入 item 68/70 的結構性對策一起處理。
