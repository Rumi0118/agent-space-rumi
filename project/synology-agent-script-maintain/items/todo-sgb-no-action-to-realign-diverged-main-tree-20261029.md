---
status: todo
priority: high
original_date: 2026-10-29
source: /project-run 2026-10-29（git-sync-upload-ahead v1.4.0 收尾發布時撞到）
---

# 【高優先權】NAS 主樹與上游分岔（帶已被上游改寫取代的 commit）時，沒有現成 backend 動作能對齊，只能卡著

## 現象

2026-10-29 另一個 agent 在 `project-run` 項目上直接在 NAS 主樹 commit，上游 secret 掃描擋下後改寫了歷史（上游 `113718a`、`f986954` 取代主樹的 `75825fc`、`3c55a02`、`0e2bfdd`）。NAS 主樹 HEAD `0e2bfdd` 對上游 `nas-rev-sync` 為 ahead 3 / behind 4。`merge-ff` 只收快轉所以不能用；backend 沒有「確認這些 commit 的內容已被上游取代後把主樹對齊上游」的動作。結果 wrapper 的 `git-sync-upload-ahead` 一律以 `NOT PUSHED TO UPSTREAM` 拒絕，要等人處理。

## 根因與要補的機制

- 主樹被當成會直接 commit 的地方，但沒有機制阻止或事後收拾；SPEC §2.4 不准丟棄他人變更，所以需要一個「先證明內容已在上游、才對齊」的動作，而不是 reset。
- 發布前沒有在本機掃 secret 字樣，commit 被上游擋下才改寫歷史，是這次分岔的起因（見 `[[todo-sgb-wrapper-trusts-origin-as-upstream-20261029]]` 同批 item）。

## 建議下一步

在 backend 現有動作內補：主樹 HEAD 的每個不在上游的 commit，其 tree 內容都能在上游找到（逐檔比對）才允許把主樹對齊上游，否則停下列出差異；先做 `-DryRun`。走 `/project-run` 前先過 simply-check。

## 處理前要先過 simply-check

使用者 2026-10-29 指示：處理本項之前，要先經 `/home/jenkins/agent-framework/commands/simply-check.md`（`/simply-check`）檢查：由 fresh 唯讀 subagent 回答「本項提的每個限制或機制是否都指向 SPEC 章節或使用者原話、且不能用刪除、合併或『不檢查』註明來取代」。`no` 的部分先刪掉或補出處，不新增機制補償（`[[simply-check]]` Fixing a no）。檢查結果記進本 item 的 Session Log，再走 `/project-run`。
