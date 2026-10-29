# `/framework-verify`／`/space-verify` 的「逐項 check」缺批次腳本，每次由 agent 手拼 shell 迴圈

**狀態**：待辦
**記錄日期**：2026-10-29
**來源**：`/close-check-rumi` 步驟 1 Intent 2（不需 LLM 介入的固定動作），依「Session 收尾要求」第 1 點立刻記錄；本項只記錄動作存在，動手實作需另行裁示。

## 現象

`/framework-verify`、`/framework-install` 步驟 4、`/space-verify` 的部署層檢查都寫成「對 manifest 每個項目執行 `deploy-item.ps1 -Op check -ItemId <id>`」，但 `deploy-item.ps1` 一次只接受一個 `-ItemId`，沒有「全部」模式。本 session 的 `/framework-install` 跑了三輪，每輪都要重寫同一串：

1. 用 `powershell -Command` 讀 `manifest/install-items.json`，把每個 `id` 印出來（還要處理 `items` 陣列包一層與否、`tr -d '\r'`）。
2. 對 46 個 id 各啟動一次 `powershell -File deploy-item.ps1 -Op check -ItemId <id>`（46 次 PowerShell 冷啟動，三輪約 140 次，每輪耗時數十秒），只取每次輸出的最後一行。
3. 過濾出非 `OK` 的項目。

`/space-verify` 還要另外帶 `-ManifestPath`、`-ClonePath` 覆蓋值；結果只有「非 OK 清單」才有用，卻要自己處理。

## 為什麼 agent 不能直接處理

這是機械、可重複的固定流程，不需要 LLM 判斷，但目前沒有對應腳本，所以每次都得由 agent 逐步拼指令。新增腳本或給 `deploy-item.ps1` 增加批次模式，屬於 agent-framework 的 `framework-lifecycle` 與 agent-space-rumi 部署腳本（治理資產）的修改，需另行裁示後由維護者實作；agent 在收尾中不能自行改治理資產。

## 建議下一步

給 `deploy-item.ps1` 加 `-Op check-all`（或獨立的 `check-all.ps1`），在單一 PowerShell 行程內讀 manifest、逐項呼叫既有的 check 函式，輸出 `<id>: <state>` 一行一項，另輸出一行摘要（總數、非 `OK` 數、各狀態計數）；沿用 `-ManifestPath`／`-ClonePath`／`-HomeRoot` 參數，這樣 `/framework-verify`、`/space-verify` 與兩者的 install 重驗都能各呼叫一次。順帶讓摘要把 `skill-setup` 這類「有 `SETUP_STALE` 但已知會 `REFUSED`」的項目獨立列出，避免和真正需要補建的項目混在一起。
