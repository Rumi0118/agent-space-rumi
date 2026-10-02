# item 28：agent-knowledge commit acd1b9c 掛名版本號過期，amend 被權限分類器擋下

**狀態**：已解決（2026-10-01，接受現狀不處理）。本項屬 cosmetic-only 問題——`Co-Authored-By`
欄位版本號過期不影響內容正確性，且 `--amend` 本身被權限分類器列為破壞性操作一律攔截、agent 無
合法繞過管道（不同於 item 26 的 baseline guard 可透過重新 `read` 刷新繞過，這裡攔截的是
`--amend` 這個 git 操作本身，沒有對應的安全替代手法）。採用建議下一步中「接受現狀不處理」選項
結案，不留追蹤動作。

> 遷移自 `agent-workspace/asset-maintain/close-check-rumi/items/todo-agent-knowledge-commit-coauthor-stale-20260930.md`（記錄日期 2026-09-30），依 [[close-check-rumi-item-19-todo-storage-location-split]] 使用者裁示「待辦記錄只保留本專案這一個位置」搬遷至此，內容逐字保留、未摘要簡化。

## 現象

commit `acd1b9c`（wiki-save 記錄踩雷）已 push，但 `Co-Authored-By` 寫 `Claude Opus 4.7`
（synology-git-backend publish 腳本自動附加的預設值），與當前生效掛名規則（`Claude Sonnet 5`）
不符；`git commit --amend` 被自動模式權限分類器以「Git Destructive」擋下。

## 為什麼 agent 不能直接處理

`--amend` 屬分類器判定的破壞性 git 操作，即使是剛推送、未被他人拉取的 commit 仍一律攔截，agent
無繞過管道。

## 建議下一步

使用者可自行在 NAS（`/home/jenkins/agent-knowledge`）執行 `git commit --amend` +
`git push --force-with-lease`；或接受現狀不處理；另建議檢查 synology-git-backend publish 腳本的
預設 co-author 版本字串是否該更新。
