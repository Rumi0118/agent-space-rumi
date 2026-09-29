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
