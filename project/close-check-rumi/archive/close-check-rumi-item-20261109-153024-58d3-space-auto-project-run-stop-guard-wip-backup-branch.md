# agent-space-rumi 他人未提交的 auto-project-run run-mode stop guard WIP 已備份到 backup/pre-sync-20261109-072125-clone，待原 session 併回

## 現象

2026-11-09 /close-check-rumi 步驟 3（/git-fix Part A）時，本機 agent-space-rumi clone（10202-DT-007）落後上游（742608a 對 096831c），並有另一個 session 的 11 個未提交異動，最後修改時間在 15:05–15:12（執行時間 15:20）。依 git-fix 第 4 步，已用 wrapper `git-snapshot-backup -Align` 備份到 `backup/pre-sync-20261109-072125-clone`（ffc2e374df20f80f51085d251c99f6a442977c63，parent 742608a）。這份備份已推上 NAS 和上游，兩邊都核對過。檔案副本在 `C:\ClaudeCode\tmp\.trash\20261109\agent-space-rumi-20261109-072125`。之後 clone 用 `git-sync-ff` 對齊到 096831c。備份的檔案如下：

- M commands/auto-project-run.md
- M install/manifest/hooks-to-ensure.json
- M install/tests/ensure-hooks.tests.ps1
- M project/space-install/STATE.md
- A project/space-install/items/todo-auto-project-run-run-mode-stop-guard-hook-20261109.md
- M skill/auto-project-run/README.md
- M skill/auto-project-run/SKILL.md
- M skill/auto-project-run/USER-PROMPT.md
- A skill/auto-project-run/hooks/hook-stop-auto-run-guard.ps1
- M skill/auto-project-run/tests/command_refs_test.py
- A skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1

歸屬：內容是 auto-project-run 的 run-mode Stop guard hook，對應 space-install 專案的 item `todo-auto-project-run-run-mode-stop-guard-hook-20261109.md`（這份 item 本身也只在備份分支上）。這個分支是進行中的工作，git-fix 第 9 步沒有關閉它。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch --list backup/pre-sync-20261109-072125-clone
still-true-if: contains backup/pre-sync-20261109-072125-clone
```

## 為什麼 agent 不能直接處理

這是另一個仍在進行中的 session 的未完成工作。內容是否完成、要不要發布，只有原 session 或使用者能判斷，收尾 session 不能代為發布到 master。

## 建議下一步

1. 原 session（或使用者）在 agent-space-rumi 執行 `git checkout -b wip/auto-project-run-stop-guard origin/master`，再執行 `git checkout backup/pre-sync-20261109-072125-clone -- .`，或直接 `git cherry-pick ffc2e37`。之後檢查與 096831c 之後的 master 有沒有衝突，`project/space-install/STATE.md` 最可能衝突。
2. 跑 `skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1` 和 `install/tests/ensure-hooks.tests.ps1`，綠燈後走 asset-set＋execute-division 發布。
3. 發布後用 wrapper `git-delete-branches -Branches backup/pre-sync-20261109-072125-clone` 在三層刪掉這個分支。
