---
source: /close-check-rumi 步驟 1 Intent 2（2026-10-08）
status: todo
---

# 待辦：以 manifest 逐項跑 `deploy-item.ps1 -Op check` 並對 MISMATCH 自動 create 的固定動作包成 script

- 現象：本 session 兩次手寫 loop（每個 manifest item 跑 check，再對 MISMATCH 跑 create 後重 check），無 LLM 判斷。framework 與 space 兩個 manifest 皆適用。
- 為何固定動作：輸入是 manifest 路徑，輸出是各 item 狀態表，唯一分支是 `CONFLICT` 不得加 `-Force`。
- 建議下一步：包成 `script/check-all-items.ps1 -ManifestPath -ClonePath [-Fix]`，由使用者裁示後再實作（本項只記錄，未動手）。

## 追加（2026-10-23，/auto-project-run 第 12 輪，步驟 4 使用者裁示）

- 問：要不要把「manifest 逐項 `deploy-item.ps1 -Op check`、MISMATCH 跑 create 再 check、CONFLICT 只回報不加強制旗標」包成 `check-all-items.ps1`？
- 使用者回答（逐字）：「做，放 agent-space-rumi 的 skill 底下（建議）」
- 本地佇列：本輪未切 task。介面要先讀 `deploy-item.ps1` 的實際輸出格式才能定 `check.sh` 的期望輸出，且「MISMATCH 自動 create」是會改動檔案的動作，依 local-queue 硬限制只能由 Claude 決定、腳本只能產出狀態表與建議動作；切法（例如腳本只出狀態表、修正只作用於呼叫端明列的 item）交給本項的 `/project-run` Plan 決定後再以 `/local-item` 切 task。

## 2026-10-27 移入紀錄

2026-10-27 `/auto-project-run`（synology-agent-script-maintain 第 13 輪）負責範圍檢查：本 item 修改的範圍屬於 `agent-space-rumi/project/space-install`，依使用者 2026-10-27 裁示，自 `agent-space-rumi/project/synology-agent-script-maintain/items/` 移入本專案。原文中的相對連結以原專案目錄 `agent-space-rumi/project/synology-agent-script-maintain/` 為基準。
