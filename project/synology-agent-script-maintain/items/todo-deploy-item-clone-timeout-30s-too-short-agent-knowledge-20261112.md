# deploy-item 的 clone 項目網路逾時預設 30 秒，agent-knowledge fetch 每次逾時後要手動加大重跑

- 建立：2026-11-12（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：低

## 現象

2026-11-11 `/framework-install` 處理 `type: clone` 項目 `agent-knowledge-clone`（狀態 `OUT_OF_DATE`）時，`deploy-item.ps1 -Op create -ItemId agent-knowledge-clone` 以預設 `DEPLOY_CLONE_TIMEOUT_SEC=30` 執行，fetch 逾時被判 `UNREACHABLE`（`REFUSED`）。手動改為下列固定步驟後才成功快轉：

1. `DEPLOY_CLONE_TIMEOUT_SEC=180 powershell -NoProfile -File deploy-item.ps1 -Op create -ItemId agent-knowledge-clone`
2. 重跑 `-Op check` 確認 `OK`

wiki repo 內容量大，經 relay fetch 常超過 30 秒；同機的 SessionStart `wiki-pull` 能成功，表示網路可達，只是逾時太短。

## 為什麼 agent 不能直接處理

逾時預設值與重試策略寫在 agent-framework `framework-lifecycle` 的 `deploy-item.ps1`（治理資產），收尾中不能自行修改；每次手動加大環境變數只是繞過。

## 建議下一步

`deploy-item.ps1` 的 clone 項目：逾時後以加倍逾時（例如 30→120→300 秒）自動重試一次再判 `UNREACHABLE`，或讓 manifest 項目可帶 `timeout_sec` 覆蓋值（`agent-knowledge-clone` 設 180）。`/framework-install` 文件同步說明。參照 [[todo-deploy-item-check-all-manifest-items-20261029]]。
