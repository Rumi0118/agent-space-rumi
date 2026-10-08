# item 94：【預防方向】多 session 併發寫入共用 repo 造成 peer WIP／編號撞號／索引列重複的根本預防

**優先權**：高

來源：2026-10-08 逐條處理 items/ 時的「先想怎麼讓問題不要出現」步驟，彙整 item 47、57、60、61、62、63、68、70、73、75、77、79、81、82、89 的共同根因。

## 現象

共用的 agent-space-rumi／agent-workspace NAS working tree 沒有「誰正在寫」的訊號，各 session 都靠讀當下狀態自行決定動作，結果反覆出現：peer 未提交 WIP 被當成自己的、item 編號撞號、索引列重複、步驟 2 照字面把 live peer 檔案 commit 出去。

## 為什麼 agent 不能直接處理

涉及 `/close-check-rumi` 本體（governed asset）異動，需走 /asset-set + /execute-division 並由使用者裁示取捨。

## 建議下一步

預防方向（分層，由輕到重）：
1. **步驟 2 加跳過規則**：NAS 工作樹有未提交檔案且 mtime 在近 N 分鐘內、或 git log 近期有他機 commit，視為 live peer，只記錄不 commit（解 75/77/79/81/82/89）。
2. **編號改由時間戳＋短 hash 產生**（不再取 max+1），根除撞號（解 47/60/61/62）。
3. **索引列由腳本單點新增**（check-state-items-consistency.ps1 補 `--fix-orphan`，以檔名為鍵冪等），根除重複列。
4. **寫入前輕量鎖**（NAS 上 `.lock` 含 session id＋時間，逾時自動失效），即 item 63。
5. 所有 STATE.md 寫入固定 LF，避免 CRLF 假性全檔 diff。
建議先做 1～3（成本低、不需鎖機制），4 視效果再決定。
