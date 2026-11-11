# live session 在 framework／workspace clone 留有未發布內容，git-fix 未對齊

## 現象

2026-11-11 /close-check-rumi 步驟 3（git-fix Part A）時，session「Auto project run maintenance」（local_64c461bc-1bc5-4913-a0c6-3e31bdb4fc76，isRunning=true）仍在下列 clone 上 commit：

- agent-framework clone：HEAD 領先 origin/master（98d4fa9、e3e9c23），NAS／上游在 a576777。
- agent-workspace clone：HEAD 86a8adb 相對 NAS e7afcfc 已 diverged，另有 51 個未提交檔。

NAS working tree 與上游四 repo 皆已對齊且乾淨；只有這兩個 clone 未對齊。`git-sync-branches` 對 framework、workspace 各回 mismatch 1（master）。

```reverify
check: git -C C:/Users/User/.claude/agent-framework log origin/master..HEAD --oneline
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

該 session 執行中、持續寫入同一份 clone。此時做 `git-snapshot-backup -Align` 或 `checkout -B` 會把它正在寫的工作樹重設，造成它下一步 commit 失敗或內容遺失；無法判斷它的 commit 是否已完成可發布。

## 建議下一步

等該 session 結束後：framework clone 的領先 commit 由該 session 以 `git-sync-upload-ahead` 發布；workspace clone 先 `git-snapshot-backup -Align` 備份 51 個未提交檔到 `backup/pre-sync-<ts>-clone`，再把 86a8adb 以後的自有 commit rebase 到 origin/master 後 `git-sync-upload-ahead`。完成後重跑 `/git-fix` 確認 `git-sync-branches` mismatch 0。
