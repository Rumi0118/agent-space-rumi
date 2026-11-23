# agent-framework：backup/pre-sync-20261123-144330-clone 已以 bundle 結案，v0.14.5 改動未完成、待作者修完再發布

## 現象

2026-11-23 /git-fix Part A 第 9 步：agent-framework 的 `backup/pre-sync-20261123-144330-clone`（tip `df9c7667`，作者 rumilu，2026-11-20 16:25，單一 commit `df9c766 framework-lifecycle: DEAD_JUNCTION takeover, self-replace consent via temp copy, interfering settings report-only docs (v0.14.5; wiki-pull hook 0.2.1)`）三層 SYNCED，`branch-absorb.py` 吸收率 9%（5/52 行，gone-files=3）。

- 此 commit 本身只動 11 檔（+230/-14，`git diff --stat master...<branch>`）；先前記載的「41 檔」是兩點 diff，混入 master 後來的改動。master 的 framework-lifecycle 仍是 v0.14.4，v0.14.5 從未發布。
- `git merge-tree --write-tree master <branch>` 無衝突（`da98d6af`）。
- 在暫存 worktree 把 df9c766 cherry-pick 到 master `a408ca8c` 後，跑該 commit 自帶的三個測試：`env-anomaly-docs.ps1` PASS；`deploy-junction-dead.ps1` FAIL（`expected DEAD_JUNCTION, got: JUNCTION_MISMATCH`）；`deploy-self-replace.ps1` FAIL（`output must contain REFUSED and consent` / `must contain 'self-replace: running from temp copy'`）。在分支原 tip `df9c766` 上重跑，兩個 FAIL 都一樣，可見是工作本身沒完成，不是合併造成的。
- 因工作未完成，不發布；以 wrapper `git-delete-branches -Bundle` 結案：bundle 已驗證可還原，之後才三層刪除分支。輸出：`{"name":"backup/pre-sync-20261123-144330-clone","state":"RETIRED","sha":"df9c76674ac41f4c0beca6b78592482a67326a4a","bundle":"/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261123-144330-clone-df9c76674ac4.bundle"}`；缺漏行數 47/52。

```reverify
check: grep -c DEAD_JUNCTION C:/Users/rumilu/.claude/agent-framework/skills/framework-lifecycle/script/deploy-item.ps1
still-true-if: contains 0
```

## 為什麼 agent 不能直接處理

df9c766 自帶的測試在自己的 tip 就失敗：DEAD_JUNCTION 判斷沒生效，self-replace 也沒走 temp copy。要修就得補完 framework-lifecycle 的設計，而這屬於 framework 的正規開發（gate），不在 git-fix 版本對齊的範圍內。

## 建議下一步

framework-lifecycle 維護 session 先從 bundle 取回：`git fetch <bundle 下載到本機的路徑> df9c76674ac41f4c0beca6b78592482a67326a4a:refs/heads/wip/fl-dead-junction-20261123`（bundle 在 NAS `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261123-144330-clone-df9c76674ac4.bundle`）。把 df9c766 cherry-pick 到最新 master 上，修 `deploy-item.ps1` 直到 `tests/self/deploy-junction-dead.ps1` 和 `deploy-self-replace.ps1` 都 PASS，再走 gate 發布 v0.14.5。
