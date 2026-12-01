# 本機 .trash/20261201 存放 agent-space-rumi clone 搬出的 local-queue 執行輸出，等待清除

## 現象

2026-12-01 /close-check-rumi 步驟 3（機器 10401-DT-010）依 `/git-fix` Part A 步驟 6，把 agent-space-rumi 本機 clone 的 10 個未追蹤路徑搬到 `C:\ClaudeCode\tmp\.trash\20261201\asr-delegate\`，搬完後 clone 才能對齊 `origin/master`（`14884553`）。這些路徑全部在 `project/synology-agent-script-maintain/delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split*`，是 local-queue split 的執行輸出（`out/`、`prl-run.log`、`review.tsv`、`-c1`..`-c15` 的 `prl-failure.txt` 等），最後修改時間 2026-12-01 10:16。對應 item 已由 `7e92e2b0 gitfix-final-check item: gate-qa PASS, archived as done` 結案，且其內容已在上游（clone 的 21 個領先 commit tree 與上游祖先 `31256108` 相同）。

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261201
still-true-if: contains asr-delegate
```

## 為什麼 agent 不能直接處理

hook 會擋 `rm -rf`，`/git-fix` 規定 runtime 輸出只能搬到 `.trash`，不能刪除；要等確認沒有 session 需要這些失敗紀錄後才清除。

## 建議下一步

確認 synology-agent-script-maintain 不再需要 gitfix-final-check split 的 `prl-failure.txt`（item 已 done）後，用 `synology-agent-script` 的 `archive-move` 處理 `C:\ClaudeCode\tmp\.trash\20261201\asr-delegate\`，或直接清除；清完後封存本 item。相關：[[close-check-rumi-item-20261127-005955-ed61-local-trash-20261127-pending-cleanup]]。
