---
source: /close-check-rumi 步驟 1 Intent 2（2026-10-08）
status: todo
---

# 待辦：以 manifest 逐項跑 `deploy-item.ps1 -Op check` 並對 MISMATCH 自動 create 的固定動作包成 script

- 現象：本 session 兩次手寫 loop（每個 manifest item 跑 check，再對 MISMATCH 跑 create 後重 check），無 LLM 判斷。framework 與 space 兩個 manifest 皆適用。
- 為何固定動作：輸入是 manifest 路徑，輸出是各 item 狀態表，唯一分支是 `CONFLICT` 不得加 `-Force`。
- 建議下一步：包成 `script/check-all-items.ps1 -ManifestPath -ClonePath [-Fix]`，由使用者裁示後再實作（本項只記錄，未動手）。
