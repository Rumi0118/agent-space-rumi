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
