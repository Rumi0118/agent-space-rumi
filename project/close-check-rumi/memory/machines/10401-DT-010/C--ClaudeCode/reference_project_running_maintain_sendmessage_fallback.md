---
name: reference-project-running-maintain-sendmessage-fallback
description: "Canonical collector for \"SendMessage 不可達/QA subagent resume 失敗\" 這類觀察在 project-running-maintain 專案，不要在本機 MEMORY 重複記"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 853b307a-2647-46d4-adc6-ffafc15de1c1
  modified: 2026-09-29T06:21:01.395Z
---

`SendMessage` 對舊 QA subagent（無論是計畫審核輪次或 Step 4 執行後審核）resume 失敗、必須改建新 Agent 並手動重嵌前情脈絡——這整類觀察的權威收集地是 `project-running-maintain` 專案（`STATE.md` + `items/*.md`），不是本機 MEMORY。

**2026-09-29 路徑更正**：這個專案的遠端實際存放位置已從 `/home/jenkins/claude-skills/02-project/repeatable/asset-maintain/project-running-maintain` 遷移至 `/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`（已實測 `list`/`read`/`write`/`publish` 皆在新路徑成功）。`claude-skills` 底下的舊目錄可能仍未刪除，但已非 canonical 位置，之後一律以 `agent-workspace` 這份為準，同一批遷移的另一案例見 [[reference_asset_storage_path_synology-agent-script-maintain]]。

已有記錄包含：
- `items/done-sendmessage-fallback.md` — 現象與初次判定
- `items/todo-sendmessage-fallback-design-limitation-deferred.md` — 已判定為技術限制（新 Agent 無真實記憶，只能靠讀檔重建），暫緩修復，並量化過 token 成本代價
- `STATE.md` 對應表格行

**Why**：`close-session-check` 的 intent 2（token-saving observation）跑到這類觀察時，容易誤判「本機 MEMORY 查無」就直接新增一則 feedback memory——但這類觀察其實已經有專案級收集器在管，本機再記一次是重複勞動且會跟專案內容脫節（專案那邊後續更新，本機這則不會跟著更新）。

**How to apply**：任何一次 close-session-check／`/project-run` 中若又遇到「`SendMessage` 不可達」的觀察，先去 `project-running-maintain` 查有沒有已記錄，通常答案是有——直接跳過本機記錄，若有新細節（新的量化數字、新的觸發情境）才去補那邊的 `items/*.md`，不要在本機另開一份。
