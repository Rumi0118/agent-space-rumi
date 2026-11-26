# agent-framework：11/02～11/23 的 backup／keep/dangling／wip 分支多數未被完全吸收，未能結案

## 現象

2026-11-23 /close-check-rumi 步驟 3：agent-framework clone 仍保留下列分支（三層皆已同步），`branch-absorb.py` 吸收率 2%～98%：`_sync-asset-archive-9dd15a5`(65%)、`backup/pre-sync-20261102-110252`(2%)、`20261102-140700`(87%)、`20261103-015241`(83%)、`20261103-063331`(85%)、`20261105-164024`(59%)、`20261109-111500`(73%)、`20261123-144330-clone`(9%，含 df9c766「framework-lifecycle: DEAD_JUNCTION takeover … v0.14.5」)、9 個 `keep/dangling-*`(46%～98%)、`wip/local-queue-max-minutes-20261102`(81%)。另 `pr-range-evidence` 因被 `C:/ClaudeCode/work-af` worktree 檢出而無法由 sync 抓取。

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261123-144330-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這些是他人 session／他機未發布的 framework 內容，未吸收部分是否仍有價值（例如 v0.14.5 的 DEAD_JUNCTION takeover 改動是否已被後續版本取代）要原作者或使用者判斷；強行刪除會丟失未併入的 commit。

## 建議下一步

逐條用 `git log master..<branch>` 與 `git show --stat` 比對，內容已被取代者以 `git-delete-branches -Bundle` 結案；仍有價值者（先看 `backup/pre-sync-20261123-144330-clone` 的 df9c766）以正規流程併入 framework 並走 gate。
