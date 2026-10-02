# item 19：`/close-check-rumi` 步驟 6 待辦記錄地點分裂為兩個 repo/路徑，且雙方互不知情

## 現象

`/close-check-rumi` command 文字步驟 6 寫「記錄到 `project/close-check-rumi` 的待辦事項」，但這個路徑
字面上未指名是哪個 repo。本次執行中發現：另一個並發 session 依 `asset-maintain/<project>/items/
todo-<slug>.md` 既有慣例（見 memory `reference-asset-maintain-todo-location`），把它解讀為
`agent-workspace` repo 下的 `asset-maintain/close-check-rumi/`，已建立四筆項目（commit `e973ca8`/
`8d8299d`）；同時本專案（`agent-space-rumi/project/close-check-rumi/`）這邊也持續有多個 session
（本專案 STATE.md 記載的「第 1～11 次執行」）各自建立 item 1～18，兩邊互不知道對方存在，直到我這次
執行時透過 `synology-git-backend -Action read` 主動探查 `agent-workspace/asset-maintain/
close-check-rumi/items/todo-project-path-ambiguity-two-locations-20260930.md` 才發現——這份檔案
本身就是 `agent-workspace` 那邊的 session 已經先行記錄了「兩邊分裂」這件事，但它只記在
`agent-workspace` 側，本專案（`agent-space-rumi`）側完全沒有對應記錄，之後任何只查本專案 STATE.md
的 session（包含本專案自己前 11 次執行的所有 session）都看不到這個發現。

## 為什麼 agent 不能直接處理

- 這是 command 文字本身的歧義（步驟 6 沒有指名 repo、也沒有先確認該路徑是否已有既有慣例），不是單一
  session 執行時的操作錯誤，agent 不該自行認定「正確答案是哪一個」並片面搬動、合併或刪除另一個
  location 已發布的內容。
- `agent-workspace/asset-maintain/close-check-rumi/` 那邊部分項目仍處於「已寫入遠端工作區、未
  commit」的中間態（依對方自己記錄，卡在 Auto Mode classifier 的 `-IgnoreNoise` 封鎖），貿然合併
  或搬移有蓋掉對方未完成工作的風險。
- 是否要統一到單一位置、統一到哪一個位置（`agent-workspace/asset-maintain/close-check-rumi/` 還是
  `agent-space-rumi/project/close-check-rumi/`），兩邊命名慣例、索引格式都不同（前者是
  `todo-<slug>-<date>.md` 平鋪、後者是 `close-check-rumi-item-N-<slug>.md` 編號＋`STATE.md` 索引
  表），需要使用者裁示合併方向與最終 command 文字修正，不是 agent 單方面能決定的治理問題。

## 建議下一步

使用者決定以下兩者之一，並回饋給 command 維護者：
(a) 保留兩個位置並存，日後每次 `/close-check-rumi` 步驟 6 執行前，兩邊都先檢查一次是否有內容；
(b) 擇一（建議沿用本專案既有、內容量已明顯較大的 `agent-space-rumi/project/close-check-rumi/`
編號慣例）作為唯一正確位置，把 `agent-workspace/asset-maintain/close-check-rumi/` 現有四筆項目
人工搬遷合併過去（搬遷時需注意保留原始 `commit e973ca8`/`8d8299d` 的作者意圖，不可摘要簡化），
並修改 `commands/close-check-rumi.md` 步驟 6 的文字，明確寫出完整路徑（含 repo 名稱），避免未來
再次分岔。

與 [[close-check-rumi-item-13-stale-script-maintain-path]] 性質類似（都是 command 文字裡的路徑
指示與實際現況不符），但本項是「兩個並存的有效位置」而非「單一位置已過期不存在」，處理方式不同，
分開追蹤。

## 2026-10-01 已解決：統一到本專案（方案 b）

使用者裁示採方案 (b)：待辦記錄只保留 `agent-space-rumi/project/close-check-rumi/` 這一個位置。
處理內容：

- `agent-workspace/asset-maintain/close-check-rumi/` 現有 7 筆項目（含 README.md、STATE.md 本身）
  已逐字搬遷至本專案，不可摘要簡化：
  [[close-check-rumi-item-27-agent-framework-local-clone-dirty]]、
  [[close-check-rumi-item-28-agent-knowledge-commit-coauthor-stale]]、
  [[close-check-rumi-item-29-agent-space-rumi-diverged-concurrent-session]]、
  [[close-check-rumi-item-30-agent-workspace-concurrent-session-dirty-publish]]、
  [[close-check-rumi-item-31-bash-automode-classifier-outage]]、
  [[close-check-rumi-item-32-syncstatus-ignorepatterns-msys-flaky]]（原 6 筆待辦項目，編號
  27~32）。
- 第 7 筆原始項目 `todo-project-path-ambiguity-two-locations-20260930.md`（`agent-workspace` 側對
  本項分裂現象自己的獨立記錄）內容與本項目（item 19）現象完全重疊，不另開新編號，其「建議下一步」
  描述的兩個選項與使用者本次實際裁示（選項 b）一致，吸收併入本節作為對應記錄，原檔不再保留。
- `agent-workspace/asset-maintain/close-check-rumi/` 整個目錄（README.md、STATE.md、
  `items/` 7 個檔案）**尚未移除**：`remove-commit` 動作被 Claude Code 自動模式權限分類器擋下
  （`Blocked by classifier`），需要使用者一次性授權或親自執行，詳見新增的
  [[close-check-rumi-item-33-remove-workspace-dup-blocked]]。
- `commands/close-check-rumi.md` 待辦分類記錄段落（現行版本實際位於「## 5. 待辦分類記錄」，而非
  本項目與使用者裁示原文所稱的「步驟 6」——command 檔在本項目記錄之後又經歷一次步驟順序調整，
  待辦記錄與回報的先後對調，現行步驟 5 才是對應待辦記錄的段落，已依現行檔案內容為準修正，非機械
  套用舊版步驟編號字面）已補上完整路徑 `agent-space-rumi/project/close-check-rumi`（含 repo
  名稱），避免未來再次分岔。

本項目核心問題（待辦記錄位置統一、command 文字修正）已結案；剩餘「刪除 agent-workspace 側重複
目錄」這個收尾清理動作改記錄於 item 33，待使用者裁示後處理。
