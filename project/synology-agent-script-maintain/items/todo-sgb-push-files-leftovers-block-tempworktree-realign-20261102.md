# 【高優先權】push-files 傳進 NAS 主樹的檔變成未提交的 tracked／untracked 修改後，主樹分岔時沒有任何 action 能發布或收回

> 來源：2026-11-02 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance`（review 模式）連續兩輪 review-6 BLOCKED。前身 [done-sgb-no-action-to-realign-diverged-main-tree-20261029](../archive/done-sgb-no-action-to-realign-diverged-main-tree-20261029/item.md) 已用 `realign-main-tree`（v2.27.0）補上「對齊分岔主樹」，但它的 Contract 把該項「2026-11-02 再次撞到」段落的三點建議列為範圍外，本項接手這三點。

## 現象

- agent-workspace NAS 主樹：HEAD `e1a166ec`，對上游 ahead 24（peer 未推 commit）／behind 85。
- 第一輪 review 用 `push-files` 把 asset-maintenance 的 66 檔傳進主樹（push-files 只上傳不 commit）：7 個 tracked 檔變 ` M`，59 個 `??`。
- 之後各條路都走不通：
  - `publish -Paths`：peer 雜訊 `NOISE_REFUSED`；就算放行，commit 也會疊在 24 個 peer commit 上，push 會被拒或把別人的 commit 一起推出去。
  - `sync-upload-ahead -TempWorktree`：overlap 檢查（`synology-git-backend.ps1` 約 2103-2110 行）把「主樹裡內容和本次上傳完全相同的路徑」也當成重疊而拒絕。
  - `write` 把 HEAD 版本寫回：upload guard `UPLOAD_BASE_STALE`（上游在 HEAD 之後改過該檔）；填不實的 `-BaseCommit` 屬繞過，不做。
  - `realign-main-tree`（v2.27.0，2026-11-02 第二輪實測）：`PRECONDITION_REFUSED`，主樹有 dirty tracked 檔，其中 7 個是上述 asset-maintenance 檔，另 7 個是 synocam-web-ui-autotest 別人的未提交檔。
- 結果：asset-maintenance 的 review 寫入一直無法發布，該專案 run 模式無法開跑。

## 推測的機制缺口

1. `push-files` 在主樹分岔或有別人的 dirty 檔時照樣上傳，留下無法 commit 的修改；沒有事前拒絕，也沒有自動改走 TempWorktree。
2. TempWorktree 的 overlap 檢查沒有「主樹路徑內容與本次上傳的內容相同就放行」的例外，所以呼叫端自己先前 push-files 留下的檔會擋住自己。
3. 沒有「只收回呼叫端自己上傳的路徑」的 action（tracked 檔回到 HEAD、HEAD 不存在的檔刪除，其他路徑不動），所以無法先清掉自己的殘留再走 TempWorktree 或 `realign-main-tree`。

## 讓問題不再出現的方向

依上面三點擇一或組合補機制，依 Synology-git-backend-SPEC 決定。任一點補上後，用 asset-maintenance 這 66 檔（本機複本 `C:/tmp/apr-am/e2/asset-maintain/asset-maintenance`，對照表 `C:/tmp/apr-am/gen/fm.json`）當實例驗證能發布，而且不動到 peer 的 24 個 commit 和 synocam 的未提交檔。

## 受影響

- `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance`：2026-11-02 review 寫入（STATE.md、7 個 tracked item、2 個 archive 檔、15 個 delegate 資料夾等）未發布。
