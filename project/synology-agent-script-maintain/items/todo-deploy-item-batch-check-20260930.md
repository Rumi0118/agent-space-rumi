# 2026-09-30 新增待辦：`deploy-item.ps1 -Op check` 缺少批次模式，`/framework-verify`／`/space-verify` 部署層檢查逐項獨立呼叫 PowerShell

**狀態**：待辦（僅記錄，未實作）
**發現場景**：`/close-check-rumi` 第十一次執行，步驟 3／步驟 4

## 現象

`agent-framework/skills/framework-lifecycle/script/deploy-item.ps1` 的 `-Op check` 目前一次只接受單一 `-ItemId`。`/framework-verify`／`/space-verify` 的部署層檢查邏輯對 manifest（`install-items.json`）內每個項目各自獨立呼叫一次（`agent-framework` 13 項＋`agent-space-rumi` 6 項＝19 次獨立 PowerShell 呼叫），每次呼叫都各自付出一次 PowerShell 程序啟動＋參數組裝的固定開銷。

## 為什麼是「不需要 LLM 介入的固定動作」

檢查邏輯本身是機械化的（讀 manifest → 對每個 item 比對 junction/檔案內容 → 回報狀態），只是目前用「呼叫端逐項迴圈呼叫單項版腳本」實作，不是判斷力問題，是純粹的效能/呼叫次數最佳化空間。

## 建議下一步

- 讓 `deploy-item.ps1 -Op check` 支援一次傳入多個 `-ItemId`（或改為預設「不帶 `-ItemId` 時檢查整份 manifest」），回傳每個項目各自的狀態，呼叫端（`space-verify.md`／`framework-verify.md` 背後委派的 SKILL 方法）改成單次呼叫取代現行迴圈。
- 這屬於資產維護（script 本身的介面調整），依現行治理規範應走 `/asset-set` → `execute-division`／`execute-item`，不可直接 Edit `agent-framework` 下的治理資產；本項僅記錄觀察，不代為執行修改。

## 追加（2026-10-24，/close-check-rumi）

- 又一次復發：發布 agent-framework 後，仍要逐個 id 迴圈跑 `deploy-item.ps1 -Op check`，非 OK 再跑 `-Op create`，另外還要用 `git show` 寫入 commands 副本。這次 python 讀 manifest 沒指定 `encoding='utf-8'`，在 cp950 下中斷，迴圈整輪沒跑，重跑才完成。一次檢查整份 manifest 的介面仍有需要。
