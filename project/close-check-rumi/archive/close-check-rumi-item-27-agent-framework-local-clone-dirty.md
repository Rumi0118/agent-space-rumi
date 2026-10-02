# item 27：agent-framework 本機 clone 呈 DIRTY，混雜 staged/unstaged 異動

> 遷移自 `agent-workspace/asset-maintain/close-check-rumi/items/todo-agent-framework-local-clone-dirty-20260930.md`（記錄日期 2026-09-30），依 [[close-check-rumi-item-19-todo-storage-location-split]] 使用者裁示「待辦記錄只保留本專案這一個位置」搬遷至此，內容逐字保留、未摘要簡化。

## 現象

`agent-framework` 本機 clone（`C:\Users\User\.claude\agent-framework`）呈 `DIRTY`，混雜已 staged
（`commands/project-run.md`、`skills/project-run/README.md`、`skills/project-run/SKILL.md`、
`skills/project-run/tests/self/self-test-asset-set-compliance.ps1`）與未 staged（
`commands/framework-install.md`、`commands/framework-verify.md`、`skills/asset-set/README.md`、
`skills/framework-lifecycle/README.md`）两批修改；origin 落後 3 個 commit。

關聯項目：另一台機器（`C:\Users\Synology\.claude\agent-framework`）同時也因 `DIRTY` 被拒絕，記錄於
`agent-workspace` 側原 `[[todo-framework-install-dirty-wiki-save-conflict]]`（
`asset-maintain/agent-workspace-maintain/items/`），兩者 dirty 內容檔案清單不同，確認是兩個獨立
dirty 狀態，非重複記錄（該關聯項目本身屬於 `agent-workspace-maintain` 專案範圍，不隨本項目搬遷）。

## 為什麼 agent 不能直接處理

`/framework-install` 流程規則明文規定 `DIRTY` 狀態必須拒絕執行、不可代為修復或猜測是否該
commit/stash/discard。

## 建議下一步

使用者確認這批修改來源與意圖，決定 commit/stash/捨棄；確認乾淨後重跑 `/framework-verify` 應回到
`OUT_OF_DATE`，再跑 `/framework-install`。

## 2026-10-02 補充（本輪，`/close-check-rumi` 步驟 3）：同一本機 clone 再次呈現 DIRTY，異動檔案已換一批

本輪執行步驟 3 對 `agent-framework` 跑 `sync-status.ps1 -ClonePath 'C:\Users\User\.claude\agent-framework'`
（註：直接帶字面路徑；透過 bash 呼叫時若用雙引號包住含 `$env:USERPROFILE` 的字串會被 bash 自己展開成
空字串，導致誤判 `NOT_INSTALLED`，已改用字面路徑避開，和 item 34/STATE.md 2026-10-02 當輪記錄的
`sync-status.ps1`/`$env:` 呼叫陷阱屬同一類坑），結果仍為 `DIRTY`，origin 仍落後 3 個 commit（本次 NAS
領先的 3 個 commit 內容與落後數和本項目原始記錄相同，疑似尚未被處理；但實際修改檔案清單已不同）：

```
 M skills/project-run/README.md
 M skills/project-run/SKILL.md
 M skills/project-run/USER-PROMPT.md
 D skills/project-run/notes/commands-step2.3-inspection.md
 D skills/project-run/tests/self/cov-project-run-bullets.txt
?? skills/project-run/README.md.basehash
?? skills/project-run/SKILL.md.basehash
?? skills/project-run/USER-PROMPT.md.basehash
```

與原始記錄（`commands/project-run.md`、`tests/self/self-test-asset-set-compliance.ps1` 等）相比，檔名
完全不同，但同樣集中在 `skills/project-run/` 底下，判斷是同一條「project-run 文件持續被另一 session
或人工編輯中」的進行中工作線，只是編輯到了不同階段/不同檔案，非新的獨立問題。依 `/framework-install`
規則（`DIRTY` → 拒絕執行，回報原因，不動 clone 或任何部署目標）執行 `/framework-install` 確認其正確拒絕，
未嘗試 commit/stash/捨棄這批改動，也未動 NAS 端對應 3 個落後 commit 的其餘同步。

結論與原始記錄相同：需使用者確認這批 `project-run` 文件改動的意圖與時機後，才能決定 commit/stash/捨棄，
agent 不自行判斷，維持停下回報。

## 2026-10-03 補充（本輪，`/close-check-rumi` 步驟 5 回顧處理既有 `items/` backlog）：確認已收斂乾淨，結案移至 archive/

本輪直接核對 `C:\Users\User\.claude\agent-framework` 現況：`git status --porcelain=2 --branch`
顯示 `branch.ab +0 -0`，`git status --porcelain` 輸出為空（完全乾淨），HEAD 為 `e2b7567`，其後
還有 `agent-folder-index-systematize` 等多筆後續 commit，確認上一輪補充記載的 `project-run/`
文件批次異動（README.md/SKILL.md/USER-PROMPT.md 等）已於中間某次 commit 收斂完成並推送，
目前工作區與 `origin/master` 完全一致、無任何未提交/未追蹤內容殘留。原始「DIRTY 需使用者裁示
commit/stash/捨棄」的情境已不存在，本項結案移至 archive/。
