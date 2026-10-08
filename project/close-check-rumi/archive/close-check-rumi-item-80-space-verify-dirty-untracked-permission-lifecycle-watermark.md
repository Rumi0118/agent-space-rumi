# item 80：`/space-verify` 因未追蹤的 `skill/permission-lifecycle/watermark.json` 判 DIRTY，該檔是 runtime 產物但未被 .gitignore 涵蓋

來源：`/close-check-rumi` 2026-10-07 步驟 4。

## 現象

- `sync-status.ps1`（帶 `-IgnorePatterns '*.basehash'`、`publish-ignorenoise-audit.log`、`auto-sync-cache.json`）對 `agent-space-rumi` 本地 clone 回報 `DIRTY`。
- 唯一原因：`skill/permission-lifecycle/watermark.json`（內容 `{"count":53,"date":"2026-10-07"}`，14:48 由 permission-lifecycle 的 hook 寫入）是未追蹤檔。repo 的 `.gitignore` 已列 `deny-log.jsonl`、`execution-log.jsonl` 等同目錄的 runtime 檔，但沒有列 `watermark.json`。
- 部署層檢查：manifest 7 項全部 OK；`agent-framework` 同步 `OK`、26/26 部署項 OK。`/space-install` 無法解決此 DIRTY（它是工作樹未追蹤檔，不是部署落差），所以本輪沒有執行。
- 之後每個 session 只要 permission hook 跑過，`/space-verify` 都會長期誤判 DIRTY。

## 為什麼 agent 不能直接處理

- 修法有兩條：在 `.gitignore` 加 `skill/permission-lifecycle/watermark.json`，或在 `/space-verify` command 的 `-IgnorePatterns` 補上這個路徑。前者改 repo 根檔案，後者改 command 定義，兩者都是治理資產／共用慣例，須走 `/asset-set` + `/execute-division`，並由使用者選擇。

## 建議下一步

1. 建議採 `.gitignore`（與同目錄其他 runtime 檔一致），並確認 `watermark.json` 確實不需要版控（它由步驟 6 `/permissions-organize` 更新，是每日計數）。
2. 用治理流程發布後重跑 `/space-verify`，應為 `OK`。
