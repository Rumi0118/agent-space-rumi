---
status: todo
priority: high
original_date: 2026-10-29
source: /project-run 2026-10-29（另一個 agent 的 commit 被上游 secret 掃描擋下）
---

# 【高優先權】發布前沒有本機 secret 字樣檢查，commit 被上游擋下後才改寫歷史，造成主樹分岔

## 現象

另一個 agent 的 `project-run` commit 含 secret-like 字樣，上游掃描擋下，該 agent 連改 3 次 commit 重寫歷史（`3c55a02`、`0e2bfdd` 等），NAS 主樹因此與上游分岔（見 `[[todo-sgb-no-action-to-realign-diverged-main-tree-20261029]]`）。

## 根因與要補的機制

- PREFLIGHT（SPEC §3）沒有「上傳內容是否會被上游掃描擋下」的檢查，錯誤到了 push 才發生，且發生在已經 commit 的主樹上。
- 該在 `sync-upload-ahead`／wrapper 的上傳前，對要上傳的內容跑與上游相同的 secret 規則（先查上游掃描器實際用什麼規則），命中就在上傳前停下並列出行號，不 commit、不 push。

## 建議下一步

先查上游 secret 掃描的規則來源；能取得才做，取不到就只記錄、不憑猜測寫規則（不新增沒有出處的限制）。走 `/project-run` 前先過 simply-check。

## 處理前要先過 simply-check

使用者 2026-10-29 指示：處理本項之前，要先經 `/home/jenkins/agent-framework/commands/simply-check.md`（`/simply-check`）檢查：由 fresh 唯讀 subagent 回答「本項提的每個限制或機制是否都指向 SPEC 章節或使用者原話、且不能用刪除、合併或『不檢查』註明來取代」。`no` 的部分先刪掉或補出處，不新增機制補償（`[[simply-check]]` Fixing a no）。檢查結果記進本 item 的 Session Log，再走 `/project-run`。
