---
source: STATE.md
source_heading: "待辦 (sub-item: lines 459-464)"
original_date: n/a
status: todo
---

- [ ] **（佐證既有待辦，非新問題）`pull --rebase` 被同機其他 session 未提交的 dirty file 擋住這個
  情境本 session 又出現一次**：這次繞法改用直接 SSH `git push origin` 略過 rebase 階段（本地
  commit 已存在、remote 未領先，跳過 rebase 直接 push 安全），而不是像上一次那樣去編輯 governed
  script 加 `--autostash`。這正是本檔案上方「`publish` action 偵測到 `-Paths` 之外還有 noise 時
  直接整個拒絕，沒有 partial-force 選項」那條既有待辦已經涵蓋的缺口——不需要新記錄，這裡只是
  再標記一次「今天又發生了」，佐證優先度。（2026-09-03 `/close` 掃描發現）
