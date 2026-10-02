---
source: STATE.md
source_heading: "待辦 (sub-item: lines 134-137)"
original_date: n/a
status: todo
---

- [ ] **能用 backend action 就不要 raw ssh**：backend 已有 `find` / `grep` / `rev-parse` / `diff-paths` 唯讀動作，
  正是為了取代 raw ssh。2026-08-30 有 session 做了 5 次 raw ssh，其中 2 次因 bash 引號解析失敗
  （`(` 未跳脫、`&&`／`||` 混用）。真的需要多行 remote script 時，不要逐步修引號——
  直接 `ssh host "echo <base64> | base64 -d | bash"`，實測逐步修連兩次失敗、base64 一次就過。

  **追記（2026-10-02，`/close-check-rumi` 執行過程中新發現一個更強的理由）**：這次不是「raw ssh 比較麻煩」
  的風格偏好問題，而是**裸接 `ssh`/`scp`（即使只是唯讀 `ls`）會被 Claude Code auto-mode 權限分類器以
  `[Credential Exploration]` 理由直接擋下**，同一組 identity 參數改經 `synology-git-backend` 的
  `list`/`read`/`find`/`grep` action 執行則不會被擋。也就是說「能用 backend action 就不要 raw ssh」
  現在不只是效率/可靠性建議，而是**實際會被硬性擋下**的執行路徑；本次已改走 `synology-git-backend`
  完成所需的遠端讀取，無需進一步裁示。
