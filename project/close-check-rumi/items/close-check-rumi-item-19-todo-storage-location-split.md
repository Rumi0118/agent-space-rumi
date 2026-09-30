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
