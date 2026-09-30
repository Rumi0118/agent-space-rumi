---
description: 對 agent-space-rumi 執行單一 idempotent Install：clone/pull 同步 clone，補建缺少的部署 junction/檔案，完成後重新 check 確認——在全新機器上（agent-space-rumi 尚未 clone 過）也可以直接當第一步跑
argument-hint: （無需參數；只有 CONFLICT/SOURCE_MISSING 需要停下來取得使用者明確同意才能手動加 -Force，其餘狀態一律由腳本直接覆蓋，不停下來問）
---

執行本 repo 內 **`install/script/bootstrap-install.ps1`**，帶下列參數覆蓋預設值（其餘沿用腳本預設，含 `-RemoteUrl`、`-Branch`、`-HomeRoot`）：

- `-ClonePath` = `$env:USERPROFILE\.claude\agent-space-rumi`
- `-ManifestPath` = `$env:USERPROFILE\.claude\agent-space-rumi\install\manifest\install-items.json`

腳本內部行為完全對應 SKILL `framework-lifecycle` 的 `## Install flow`（clone/pull/refuse 分流 -> 逐項 check/create -> 最終重新 check 回報），差別只在於把原本要靠人工逐步呼叫 `sync-status.ps1`/`deploy-item.ps1` 的步驟收斂成一次腳本呼叫，不需要在每次要求安裝/驗證時重新手動拆解步驟。**不重複、也不修改共用的 `deploy-item.ps1`/`sync-status.ps1` 本身邏輯**，腳本只是呼叫它們並串起分流。

## 執行

直接跑這個腳本，不需要先跑過 `/space-verify`（腳本內部第一步就是 clone-or-check-sync-status）：

```
powershell -NoProfile -File "$env:USERPROFILE\.claude\agent-space-rumi\install\script\bootstrap-install.ps1"
```

若 `$env:USERPROFILE\.claude\agent-space-rumi` 完全不存在（全新機器），腳本會先自動 clone，再繼續走部署檢查；若已存在，直接走 sync-status 分流（`DIRTY`/`UNREACHABLE` 會拒絕並中止，不動任何部署目標）。

## 回報

把腳本的完整 stdout 如實回報給使用者，包含：

- 是否有走到 clone/pull，以及其輸出
- 同步狀態被拒絕的原因（若中止於此）
- 每個 manifest 項目的最終狀態一覽（`<id>: OK` 或 `<id>: <check前狀態> -> <check後狀態>`）
- 是否有 `CONFLICT`/`SOURCE_MISSING` 項目卡住需要使用者裁示（此時不可自行加 `-Force` 重跑）
- 最後一行 `RESULT: OK` / `RESULT: PARTIAL` / 其他拒絕原因

不自行改寫、精簡或省略腳本輸出後再摘要——原始輸出就是回報內容本身。
