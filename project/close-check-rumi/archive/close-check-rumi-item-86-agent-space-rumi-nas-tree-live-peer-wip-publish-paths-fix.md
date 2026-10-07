# item 86：agent-space-rumi NAS working tree 有 live peer 的未提交 WIP（synology-git-backend publish-paths 修復進行中），步驟 2 未將其納入 commit

來源：`/close-check-rumi` 2026-10-07 步驟 2，三層同步時觀察。

## 現象

HEAD／origin／本機 clone 已一致於 `cccdef0`，但 NAS working tree 仍有 3 筆非本 session 的異動，檔案 mtime 為 2026-10-07 18:38（距檢查僅約 1 分鐘）：
- `project/synology-agent-script-maintain/items/todo-publish-paths-no-recursive-nested-dir-20260908.md` 已 staged 刪除
- `project/synology-agent-script-maintain/archive/done-publish-paths-no-recursive-nested-dir-20260908.md` 未追蹤（新增）
- `skill/synology-git-backend/tests/publish-dir-prefix-nested.tests.ps1` 未追蹤（新增測試）
內容顯示另一個 session 正在修 publish -Paths 目錄前綴不遞迴問題並封存該待辦。

## 為什麼 agent 不能直接處理

這是 live peer 進行中的工作（測試檔剛寫入、待辦剛搬移）；代為 commit 會夾帶尚未完成的測試或半個搬移，且是 [[close-check-rumi-item-82-step2-committed-live-peer-and-test-run-files-per-literal-rule]] 已記錄的錯誤做法。本 session 的 commit 因此改用暫存 index 只提交自己的 6 個路徑（`cccdef0`），未碰這 3 筆。

## 建議下一步

由該 peer session 完成後自行 commit＋push。下次 `/close-check-rumi` 步驟 2 若這 3 筆仍在且 mtime 已久遠（無活動），再依「NAS 端未提交異動」原則原生 commit＋push；若測試檔內容未完成，先請使用者裁示。
