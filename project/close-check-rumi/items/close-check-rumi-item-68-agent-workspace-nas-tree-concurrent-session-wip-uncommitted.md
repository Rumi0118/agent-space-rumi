# item 68：`agent-workspace` NAS working tree 有其他 session 併發進行中的未提交異動，三層同步無法在不碰他人工作下收乾淨

來源：`/close-check-rumi` 本輪（2026-10-06，project-systematize 抽取規劃待辦那個 session）步驟 2（四 repo 三層同步）。

## 現象

四個 repo 中，`agent-framework`（NAS 領先上游 2 commit，已 `git push`，`beb3aa9..ec362d3`）、`agent-knowledge`、`agent-space-rumi` 都已三層收斂一致且乾淨；本機 clone 的 `agent-workspace`、`agent-space-rumi` 已 `fetch` + `merge --ff-only` 對齊 NAS（`8aa708f`／`795b1f5`）。

唯獨 NAS 端 `/home/jenkins/agent-workspace` working tree（HEAD `8aa708f`，與上游一致）有未提交異動，且在本步驟執行期間（17:02 → 17:06）**內容還在增加**：

```
 M asset-maintain/project-running-maintain/STATE.md              （17:06 才出現）
 M asset-maintain/project-running-maintain/items/todo-slides-project-run.md （17:06 才出現）
 M synocam/synocam-web-ui-autotest/runtime/items/INDEX.md        （mtime 16:59:31）
 M synocam/synocam-web-ui-autotest/runtime/items/test_0006-2026-0916-fc600-fisheye-data-required.md
 M synocam/synocam-web-ui-autotest/runtime/items/test_0006-2026-0923-dc400-stream-settings-target-equals-current-resolution.md
?? asset-maintain/project-running-maintain/items/todo-align-plan-qa-failure-handling-with-spec.md （17:06 才出現）
?? asset-maintain/project-running-maintain/items/todo-unify-tier-terminology-to-spec.md （17:06 才出現）
?? asset-maintain/token-saving/source/SOURCE1.md、SOURCE2.md、SOURCE3.md （mtime 15:32）
```

這些都不是本 session 產生的（本 session 只動 `asset-maintain/agent-workspace-maintain`、`00-SNQ-wiki/inbox` 且皆已 commit+push）。

## 為什麼 agent 不能直接處理

`close-check-rumi` 步驟 2 的一般規則是「NAS 端有未提交異動 → 原生 commit + push」，但這批異動明顯屬於**另一個（或多個）正在進行中的 session**：`project-running-maintain` 與 `synocam` 兩組檔案的 mtime 都在數分鐘內、且在本步驟執行期間持續新增新檔，代表作者尚未完成。現在代為 commit 會：

1. 把半成品（尤其 `synocam` runtime items、`INDEX.md` 與其 test item 是否一致尚未驗證）發布上游，且 commit 訊息無法正確描述作者意圖；
2. 讓原作者 session 之後的 `git add`／`commit` 看到非預期的 HEAD 變化，可能造成其 `pull --rebase` 衝突（已有多筆既有踩雷：別碰其他 session 進行中的工作）。

`asset-maintain/token-saving/source/SOURCE1-3.md` 是未追蹤、mtime 15:32 的素材檔，不確定是否為進行中任務的輸入資料或應否入版控，無法單憑檔案判斷歸屬。因此依「不強制覆蓋／不夾帶他人內容」原則，本輪不 commit 這批異動，agent-workspace 的 NAS working tree 本輪標記為「HEAD 三層一致、工作區非乾淨（他人 WIP）」。

## 建議下一步

1. 下次 `/close-check-rumi` 或任何 session 啟動時，先 `git status --porcelain` 看這批檔案是否仍在、mtime 是否已靜止超過數小時。若是，且 `git log`／相關 STATE 能對應出作者與用途，就用原生 ssh 只以明確 pathspec 分組 commit（`asset-maintain/project-running-maintain/**`、`synocam/synocam-web-ui-autotest/runtime/items/**` 各一個 commit）後 `git push`。
2. `asset-maintain/token-saving/source/` 先確認是否為 `token-saving` 專案素材（對照該專案 `STATE.md`／README）；是 → 一併 commit；不是或不確定 → 依 `archive-move` 流程搬到 `agent-space-rumi/archived`，不直接刪除。
3. 若作者 session 已結束仍有未提交內容，才由接手的 close-check-rumi 代為提交；提交前務必以 `git diff --stat -- <path>` 核對範圍。

相關：[[close-check-rumi-item-62-local-clone-live-mid-merge-collision-with-concurrent-session]]、[[close-check-rumi-item-63-concurrency-guard-needed]]

## 後續進度（2026-10-06 17:11，同日第二次 `/close-check-rumi`）

- `asset-maintain/project-running-maintain/**`：原作者 session 已自行提交（`d39b061`），不再屬於未提交異動。
- `asset-maintain/token-saving/source/SOURCE1-3.md`：確認為該專案已完成項目（`archive/done-synthesize-token-saving-target.md`）引用的原始輸入，mtime 靜止 1.5 小時以上，專案其餘檔案早已提交，本輪已用明確 pathspec 提交並推送（`d2531fb`）。
- `synocam/synocam-web-ui-autotest/runtime/items/` 三個檔案：mtime 仍在更新（最新 17:09:10），仍是進行中的工作，本輪不提交。上方「建議下一步」第 1 點對這三個檔案仍然適用。
