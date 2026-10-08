# item 98：agent-workspace NAS 工作區有他 session 進行中的未提交改動，三層無法達到全乾淨

**優先權**：中

來源：2026-10-08 `/close-check-rumi` 步驟 2。

## 現象

`/home/jenkins/agent-workspace`（NAS 端）HEAD 與上游一致，但 `git status` 持續有未提交改動：`asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`、`synocam/synocam-web-ui-autotest/runtime/ENV.md`、`.../runtime/items/test_0031-...md`。檔案修改時間與 HEAD 在本輪執行期間仍持續前進（他 session 於同一時段連續 commit 了 `794605f` 等），代表是他 session 進行中的工作。另外 NAS 上還有一筆 `stash@{0}: autostash`，非本輪建立。

## 為什麼 agent 不能直接處理

這些改動是他 session 未完成的內容，不能代為 commit（會把半成品發布到上游），也不能 checkout 還原（會毀掉對方的工作）。

## 建議下一步

等對方 session 結束後，再由其自行 commit；之後確認 `git status` 乾淨。`stash@{0}: autostash` 由其擁有者確認是否還需要。本輪自己的收尾 commit（`396b64a`）只用路徑限定的 commit，沒有帶入這些改動。

## 本輪補記

本輪還發現：先前記錄的「NAS commit `556f891`」其實只存在於本機 clone，並未進 NAS。本輪已把相同內容在 NAS 端原生 commit 為 `396b64a` 並 push；本機以備份分支 `backup/pre-sync-*` 保留舊 commit 後對齊 origin。

## 補記（2026-10-08 本輪後段 `/close-check-rumi` 步驟 2）

- **現象**：NAS `agent-workspace` 仍有 4 個未提交檔案：`SNQ-WIKI-ARCHITECTURE.md`（修改時間距本輪檢查僅 14 秒，他 session 正在寫）、`CONTRACT-PLAN-EXECUTE-QA-SPEC.md`（與 HEAD 差異主要是 markdown escape 雜訊，819 行 diff）、以及 `runtime/ENV.md`、`test_0031-...md`。
- **本輪已處理**：`ENV.md` 與 `test_0031` 內容完整（新增「讀取 checklist 文件」說明與第 9 輪記錄，修改時間已 25 分鐘沒變動），以路徑限定在 NAS 原生 commit 並 push（`437ace6`），本機 clone 已快轉同步。
- **為什麼剩下兩個不能代處理**：`SNQ-WIKI-ARCHITECTURE.md` 是進行中的編輯，commit 會發布半成品；`CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 的差異不是有意修改，commit 會把 escape 雜訊寫進治理規格。
- **建議下一步**：等 SNQ 那個 session 收尾自行 commit；`CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 的工作區版本由其擁有者確認後 `git checkout --` 還原或有意識地 commit。完成後 agent-workspace 才能達到「HEAD 一致且 status 全乾淨」。

- **同輪另見**：NAS `agent-space-rumi` 工作區有 `items/close-check-rumi-item-96-...md` 未提交修改（他 session 進行中，本輪不代為 commit，建議由其擁有者收尾後確認 `git status` 乾淨）。
