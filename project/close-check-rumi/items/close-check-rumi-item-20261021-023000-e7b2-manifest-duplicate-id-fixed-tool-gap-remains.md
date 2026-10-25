# 部署工具不會攔截 install manifest 的重複 id（本輪已改 manifest，工具缺口仍在）

## 現象
1. 本輪 `/space-verify` 與 `/space-install` 中，`deploy-item.ps1 -Op check -ItemId auto-project-run` 因 manifest 有兩筆同 id（skill 與 command）而 `ParameterBindingException`（Object[] 無法轉成 String），`bootstrap-install.ps1` 第 138 行中止；`auto-project-run` skill 的 junction 從未部署（`JUNCTION_MISSING`）。與既有 [[merged-close-check-rumi-item-20261020-233844-5e1a-space-manifest-duplicate-id-auto-project-run]] 同一現象。
2. 本輪已把 command 項目改名為 `auto-project-run-command`（agent-space-rumi `9b6d09f`，只改這一行 id），重跑 bootstrap：`auto-project-run: JUNCTION_MISSING -> OK`、`RESULT: OK`。
3. 沒有任何檢查在 manifest 被推送前攔重複 id，下次新增同名 skill/command 會再發生。
4. 重驗方式見下方 block。

## 為什麼 agent 不能直接處理
1. 攔截重複 id 要改共用的 `agent-framework` `deploy-item.ps1`／`sync-status.ps1`（或 bootstrap 的 manifest 讀取），屬共享治理檔，沒有授權不能動；space-install 命令也明訂不修改共用腳本邏輯。
2. 本輪的 id 改名只在 agent-space-rumi 自己的 manifest，已能解當下卡點，但不是機制修正。

## 建議下一步
- 在 `deploy-item.ps1` 或 manifest 驗證（可併入 `/gate-maintain` 類檢查）加入「同 manifest 內 id 必須唯一，重複即 fail-closed 並指出兩筆位置」；或要求 skill/command 項目 id 一律帶後綴。
- 既有 item `...5e1a-space-manifest-duplicate-id-auto-project-run` 的症狀已因 `9b6d09f` 消除，但機制缺口仍開著，建議由使用者決定合併或保留一項。

```reverify
manual: tool gap (no duplicate-id guard) cannot be re-verified mechanically without changing shared scripts
```

## 2026-10-25 /auto-project-run 合併

以下 item 併入本項，已封存為 merged-；本項處理時一併涵蓋：

- [merged-close-check-rumi-item-20261020-233844-5e1a-space-manifest-duplicate-id-auto-project-run.md](../archive/merged-close-check-rumi-item-20261020-233844-5e1a-space-manifest-duplicate-id-auto-project-run.md)：space manifest auto-project-run 重複 id（已修，工具缺口由本項承接）

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261021-023000-e7b2-manifest-duplicate-id-fixed-tool-gap-remains.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-e7b2 | delegate/ccr-cls-e7b2/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-e7b2` 已上本地佇列，回收前不要自行製作。
