# 本地 agent-framework clone 的 5 個孤兒檔在 stash 後又出現（內容與 stash 位元組相同）

## 現象
- 2026-10-22 稍早 `/framework-install` 前，本地 `~/.claude/agent-framework` 有 5 個未提交檔（`commands/gate-qa.md`、`skills/gate/SKILL.md`、`skills/gate/tests/self/self-test-no-names-unmet-requirement.ps1`、`skills/project-run/SKILL.md`、`skills/project-run/tests/self/self-test-contract-review-and-nonoverlap-stop.ps1`），已 `git stash`（stash 說明「orphaned uncommitted 5 files before framework-install 2026-10-22」），並另存 patch `~/.claude/agent-framework-orphan-5files-20261022.patch`。
- 同日 12:56:56（五檔 mtime 相差不到 10 ms，在本次收尾步驟 2 對 NAS 與本地做 `merge --ff-only` 的同一時段）這 5 個檔又以 staged＋modified（`MM`）出現，內容與 stash@{0} 逐檔 `git diff --quiet` 相同。寫入者不明（repo 沒有 git hook，也沒有 merge／autostash 設定）。
- 收尾時確認內容與 stash 相同、已有兩份保存後，執行 `git reset` 與 `git checkout --` 還原這 5 檔，工作樹轉乾淨（HEAD `5742004`）。若現象再現，代表有程序反覆還原這批檔案。

```reverify
manual: git stash list is not in the check whitelist
```

## 為什麼 agent 不能直接處理
- 找出是哪個程序在 12:56:56 寫入需要觀察再次發生的當下（程序清單、hook 紀錄）；本 session 事後只能看到結果。stash 內容是否該丟棄、或該由 NAS 端重做，屬於內容取捨，需要使用者決定。

## 建議下一步
1. 下次開機或收尾若再看到 framework 本地 clone 出現同樣 5 檔，立刻查 `~/.claude/hooks/background-git-pull` 的 log 與同時段執行的程序，確認是否為還原 stash 的機制。
2. 確認 stash@{0} 與 patch 檔的內容已全含在上游（`git diff origin/master stash@{0} -- <檔>`）後，`git stash drop` 並刪除 patch 檔。

## 2026-10-25 /auto-project-run 合併

以下 item 併入本項，已封存為 merged-；本項處理時一併涵蓋：

- [merged-close-check-rumi-item-20261021-102000-d5f1-aw-wip-local-diverged-framework-dirty-install-refused.md](../archive/merged-close-check-rumi-item-20261021-102000-d5f1-aw-wip-local-diverged-framework-dirty-install-refused.md)：本機 af clone 同一批 5 檔未提交改動使 install 被拒；aw 部分已由 d3f1 承接、NAS 部分已消失
- [merged-close-check-rumi-item-20261021-105500-f1a2-local-fw-dirty-gate-and-project-run-edits.md](../archive/merged-close-check-rumi-item-20261021-105500-f1a2-local-fw-dirty-gate-and-project-run-edits.md)：本機 af clone gate／project-run 未提交改動、落後 1 commit
- [merged-close-check-rumi-item-20261021-122500-b6f3-fw-check-gate-ready-published-fw-dirty-install-refused.md](../archive/merged-close-check-rumi-item-20261021-122500-b6f3-fw-check-gate-ready-published-fw-dirty-install-refused.md)：本機 af clone 同一批 5 檔未提交改動擋住 install；aw 部分已由 d3f1 承接

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261022-130700-d1a7-local-fw-orphan-5files-reappear-identical-to-stash.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-d1a7 | delegate/ccr-cls-d1a7/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-d1a7` 已上本地佇列，回收前不要自行製作。
