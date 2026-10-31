# agent-workspace NAS 主樹 ahead 22／behind 57：本輪已補發 4 份 wiki inbox 筆記，剩下的獨有 commit 與 peer WIP 仍擋住對齊

## 現象

2026-10-31 13:50 執行 `/close-check-rumi` 步驟 3，對 NAS `/home/jenkins/agent-workspace` 做 `git fetch origin` 後 `status -sb` 為 `[ahead 22, behind 57]`，接續 [[close-check-rumi-item-20261031-003513-2334-aw-nas-ahead19-behind49-token-saving-commits-and-synocam-wip]]：

- `git cherry origin/master HEAD` 仍有 17 筆 `+`（其餘 5 筆已與上游等價）。逐檔比對這些 commit 的內容：
  - token-saving 的 item／STATE 檔，上游多為被後續 commit 改過的版本（內容 DIFF，屬 rebase 後差異）。
  - `asset-maintain/token-saving/archive/done-python-bytecode-cache-left-in-worktrees-20261029.md`：上游仍是 `items/todo-python-bytecode-cache-left-in-worktrees-20261029.md`，封存這一步只在 NAS。
- 本輪已把原本只在 NAS 的 4 份 wiki inbox 筆記用 `sync-upload-ahead -TempWorktree` 發布到上游（commit `ca5a6a5a`）：
  `00-SNQ-wiki/inbox/session-20261030-111816-local-ai-delegate-setup-free-quota.md`、
  `session-20261030-183000-svs-cbr-fix-and-svs-console.md`、
  `session-20261030-011500-close-check-rumi.md`、
  `session-20261029-223900-framework-install-and-close-check.md`。
  前一輪 [[close-check-rumi-item-20261030-190155-c42b-aw-nas-ahead17-behind48-wiki-note-commit-4ba76421-unpushed]] 的「wiki 筆記未推送」部分因此已解決，但 NAS 與上游仍分岔。
- 工作區 peer WIP 仍在：`M synocam/synocam-web-ui-autotest/agent/DECISION.md`、`runtime/items/todo-phase4-fc600-fisheye-probe/{attribution.md,item.md}`，加上同目錄多個未追蹤檔與根目錄 `home/`。
- 本輪沒有對 NAS 工作區做 stash／checkout／reset／`pull --rebase`。

```reverify
check: nas git -C /home/jenkins/agent-workspace status -sb
still-true-if: contains ahead
```

## 為什麼 agent 不能直接處理

- 「他人併發未提交內容一律不碰」：synocam peer WIP 還在，不能 `pull --rebase`（autostash 會動到它們）。
- NAS 與上游分岔，把剩下的獨有 commit 疊到上游 57 筆之上可能衝突，且 token-saving 檔案上游已被改過，需要人判斷以哪一版為準。
- 兩個 session 何時結束，本 session 無從確認。

## 建議下一步

1. 確認 synocam fisheye probe 與 token-saving session 都已結束，並處理 peer WIP（保留的 commit、`ci.pid` 等殘留刪除、根目錄 `home/` 先看內容）。
2. 工作區乾淨後在 NAS 執行 `fetch`、`rebase origin/master`（內容 DIFF 的 token-saving 檔以上游版本為準，只保留 bytecode 封存這類上游沒有的變更）、`push`，之後 `status -sb` 不再顯示 ahead／behind。
3. 完成後，本 item 與 [[close-check-rumi-item-20261031-003513-2334-aw-nas-ahead19-behind49-token-saving-commits-and-synocam-wip]]、[[close-check-rumi-item-20261030-190155-c42b-aw-nas-ahead17-behind48-wiki-note-commit-4ba76421-unpushed]] 下一輪 reverify 會判為 RESOLVED，屆時一併封存。
