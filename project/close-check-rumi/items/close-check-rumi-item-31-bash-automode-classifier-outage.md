# item 31：Bash 工具因 auto-mode 權限分類器暫時性中斷，擋下 `/space-verify` 的 sync-status.ps1 執行

> 遷移自 `agent-workspace/asset-maintain/close-check-rumi/items/todo-bash-automode-classifier-outage-sync-status-20261001.md`（記錄日期 2026-10-01），依 [[close-check-rumi-item-19-todo-storage-location-split]] 使用者裁示「待辦記錄只保留本專案這一個位置」搬遷至此，內容逐字保留、未摘要簡化。

## 現象

本次 `/close-check-rumi` 執行流程中，先前（本 session 內、本次六步版本執行之前）嘗試透過 Bash
工具執行 `script/sync-status.ps1` 做 `/space-verify` 時，工具回報「claude-sonnet-5 is
temporarily unavailable, so auto mode cannot determine the safety of Bash right now. Wait a
moment and then try this action again.」而直接拒絕執行，非腳本邏輯或參數錯誤。本次六步流程重跑
`/space-verify` 時未再復現，`sync-status.ps1` 與後續 `deploy-item.ps1` 皆正常回報 `OK`。

## 為什麼 agent 不能直接處理

這是 auto-mode 權限分類器本身的暫時性服務中斷（分類器用來判斷 Bash 呼叫是否安全的後端模型暫時
不可用），屬於基礎設施層級問題，agent 端沒有繞過或修復分類器狀態的手段，只能等待或重試。

## 建議下一步

純屬觀察紀錄，無需使用者動作；若未來頻繁復現，可考慮在對應 SKILL/command 文件補一句「遇到此訊息
屬暫時性基礎設施問題，重試即可」的操作提示，避免每次都要重新判斷是否為真正的錯誤。
