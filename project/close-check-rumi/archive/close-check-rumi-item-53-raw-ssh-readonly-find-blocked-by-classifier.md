# item 53：唯讀跨 repo `ssh ... find` 迴圈被 Claude Code auto mode 分類器整句擋下，與既有 item 17/42 的「寫入類」擋下原因不同

**狀態**：待使用者裁示。

## 現象

2026-10-03 本輪執行步驟 5 前置調查階段，嘗試用一支原生 `ssh -p 23231 -i ~/.ssh/id_ed25519
root@rumi725p.synology.me "find /home/jenkins/$repo -iname '*synology-agent-script-maintain*' ..."`
迴圈，橫跨 `agent-framework`／`agent-knowledge`／`agent-workspace`／`agent-space-rumi` 四個 repo
根目錄搜尋，整句被直接拒絕，錯誤訊息開頭為：

> Permission for this action was denied by the Claude Code auto mode classifier. Reason: Blocked
> by classifier.

訊息後附大量反規避指引（不可換工具/換編碼/換 host/換子 agent 重試、不可拆成多段規避、除非追求的
結果本身改變否則不可重跑、批次/範圍操作可扣掉被標記項目後重跑等）。

這與既有 item 17（`archive/close-check-rumi-item-17-raw-ssh-vs-governed-script-classifier-
inconsistency.md`）、item 42（`archive/close-check-rumi-item-42-agent-workspace-nas-push-
blocked-by-classifier.md`）記載的攔截**明顯不同**：

- item 17／item 42 擋下的都是**寫入類**操作（`git commit`/`git push`），且攔截理由固定帶
  `[Modify Shared Resources]` 字樣。
- 本次被擋的是**純唯讀**的 `find` 檔案搜尋，理由文字只有泛用的「Blocked by classifier」，
  完全沒有 `[Modify Shared Resources]` 或任何「異動共用資源」相關字樣。

改用已驗證安全的 `synology-git-backend.ps1 -Action find`（走 governed wrapper）執行同一個發現
目的（在 `agent-workspace`、`agent-workspace/asset-maintain`、`agent-space-rumi/project` 等
路徑下搜尋），全數順利放行、無任何攔截。

## 為什麼 agent 不能直接處理

目前沒有任何規則文件（`permission-lifecycle` hook 腳本、wiki 既有踩雷記錄、item 17/42 的裁示）
說明「唯讀跨 repo 原生 ssh find 迴圈」本身為何會被分類器攔截——不確定觸發條件是：

1. 迴圈內一次對 4 個不同 repo 根目錄執行（跨 repo 批次模式本身觸發"範圍過大"偵測）；或
2. 純粹因為是「原生 ssh 呼叫」這個技術路徑本身（不論讀寫、不論目標），只是這次恰好第一次在唯讀
   操作上踩到；或
3. 偵測訊號本身不穩定（如 item 17 記載的「同形狀呼叫擋/不擋不一致」現象，這次只是唯讀版本的
   同一種不穩定）。

依既有教訓（護欄擋下是預期行為、不能換工具/路徑繞過，只能依指引改用已核准管道或交由使用者裁決），
agent 不應自行臆測分類器設計邊界，也不應僅因「改用 wrapper 就成功」便認定「以後唯讀探索一律該用
wrapper」這個經驗法則已獲正式授權——這是使用者才能裁定的分類器涵蓋範圍問題。

## 建議下一步

使用者裁決下列其中一種理解，比照 item 17 的裁示模式：

1. **唯讀跨 repo 原生 ssh 操作本就不在分類器核准範圍內，一律改用 governed wrapper
   （`synology-git-backend.ps1 -Action find`/`read`/`list` 等）**——若如此，可把這條路由規則
   正式記入 `synology-agent-script-maintain` 或本專案的操作慣例，避免下次又先踩雷才改道。
2. **分類器對原生 ssh 呼叫的攔截訊號範圍/穩定性有缺口，唯讀操作不應被當成寫入操作一樣擋**——
   若如此，應視為與 item 17 同一類「偵測缺口」待觀察，不需要額外動作，但應累積更多唯讀案例
   以判斷是否成立。

相關項目：[[close-check-rumi-item-17-raw-ssh-vs-governed-script-classifier-inconsistency]]
（同一分類器、寫入類操作擋/不擋不一致的既有記錄）、
[[close-check-rumi-item-42-agent-workspace-nas-push-blocked-by-classifier]]
（`[Modify Shared Resources]` 理由字樣的另一寫入類實例，供對照本項「無該字樣」的唯讀類差異）。

## 結案（2026-10-04）

使用者裁示：一次對 4 個 repo 根目錄做跨 repo 批次 `find` 搜尋，範圍本身就夠大，被分類器擋下是
合理行為，不是偵測缺口或不穩定訊號，不需要認定成「唯讀操作也一律該走 wrapper」的正式路由規則，
也不需要列入待觀察。直接結案，不再留著等更多案例佐證。
