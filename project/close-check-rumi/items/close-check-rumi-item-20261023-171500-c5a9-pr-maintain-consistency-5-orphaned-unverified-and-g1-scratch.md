# 2026-10-23 收尾：project-running-maintain 一致性檢查 5 個 ORPHANED 未對遠端驗證；C:/ClaudeCode/g1 暫存目錄待清

## 現象
1. 本 session 結案 `todo-gate-maintain-no-self-added-limits-question-20261023` 與 `todo-run-hands-work-to-user-instead-of-using-existing-tools-20261023`（agent-workspace `59b8d706`）時，`check-state-items-consistency.ps1` 前後各報 5 個 ORPHANED：`items/evidence-unblock-all-remaining`、`items/todo-backend-stale…`、`items/todo-contract-review-loop…`、`archive/20260828-contract-check-verification`、`archive/evidence-8dd877c`。檢查是對「由 `list` 輸出做的佔位鏡像」跑的，folder item 的 `item.md` 是佔位檔，判斷這 5 筆是鏡像造成的誤報，但**沒有對遠端真實目錄驗證**。兩個 item 的處理紀錄寫了「無本 run 造成的 ORPHANED／DANGLING」，依據就是這個未驗證的判斷。
2. 本機暫存 `C:/ClaudeCode/g1`（`pub3`、`p1`、`m7`、`fw2` 等）仍留有本 run 的暫存資料；其內容已發布到 agent-framework `0f5c8c8`／agent-workspace `59b8d706`，無額外價值，但體積未量、尚未封存或清除。

```reverify
manual: 第 1 點要在 NAS 上對 project-running-maintain 真實目錄跑一致性檢查；第 2 點要看本機目錄是否還在
```

## 為什麼 agent 不能直接處理
- 一致性腳本需要本機有完整專案目錄；agent-workspace 本機 clone 分岔且落後（見 [[close-check-rumi-item-20261023-120000-4d6c-local-aw-clone-diverged-dirty-13-ahead-593-behind-backup-0023]]），不能拿來跑，NAS 工作區又不能用 wrapper 之外的路徑直接寫，本輪收尾沒有可用的真實副本。
- g1 內有 `fw2` 暫存 clone 與背景程序（`botam16ee`）殘留，是否仍被其他 session 引用無法百分之百確認，依規則不直接刪，要走 `archive-move`。

## 建議下一步
1. 在 NAS 端（唯讀）對 `agent-workspace/asset-maintain/project-running-maintain` 跑 `check-state-items-consistency.ps1 -ProjectPath <目錄>`，確認 5 筆是否為真實 ORPHANED；若是，與本 run 無關，另開 item；若不是，item 處理紀錄第 11 行的敘述可保留。
2. 確認無人引用後，用 `archive-move` 把 `C:/ClaudeCode/g1` 壓縮搬到 NAS 分享，核對雜湊後清空本機。
