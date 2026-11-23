# 兩個 session 同時跑 /close-check-rumi，對同一批分支互相刪除與復原

## 現象

2026-11-23 14:30–15:05，本機有兩個 session 同時執行 `/close-check-rumi`：顧問 `local_756bddd7` 和 Multi-run item deadlock `local_9bc1de85`。

1. 顧問先以 `git-delete-branches -Bundle` 收掉 agent-framework 的 17 條分支：`_sync-asset-archive-9dd15a5`、6 條 `backup/pre-sync-2026110x`、9 條 `keep/dangling-*`、`pr-range-evidence`。bundle 都在 `/home/jenkins/git-bundles/agent-framework/<分支名，/ 換成 __>-<sha12>.bundle`，例如：
   - `keep__dangling-dfca7d1-dfca7d1*.bundle`
   - `backup__pre-sync-20261102-110252-af4b1bea2a32.bundle`
2. 之後執行 `git-sync-branches -PruneStale`。clone 殘留的 `origin/*` 追蹤 ref 讓這些分支被復原成 SYNCED，同一個 bug 見 [[close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale]]。
3. 另一個 session 依自己量到的吸收度寫了 [[close-check-rumi-item-20261123-170100-5e2d-af-backup-branches-unabsorbed-keep-dangling-and-wip]]，判定這些分支要保留。顧問此時又重刪了一部分（14:59–15:01），發現另一個 session 存在後才停手。
4. 2026-11-23 15:09 查 NAS 上 agent-framework 的分支，只剩 `master` 和 `backup/pre-sync-20261123-144330-clone`。所以 5e2d 列出的分支多數已經不在分支上，只能從上述 bundle 取回。

```reverify
check: nas git -C /home/jenkins/agent-framework branch --list keep/dangling-dfca7d1
still-true-if: empty
```

## 為什麼 agent 不能直接處理

- `/close-check-rumi` 和 `/git-fix` 都沒有「同一時間只能有一個執行」的鎖。兩個 session 各自判斷同一批分支，結果互相抵消。要不要加鎖、鎖放在哪裡，是 command 設計上的取捨。
- 5e2d 寫的是「保留分支、由原作者判斷」，現在分支已改存成 bundle。要不要從 bundle 還原，需要對照該 item 的判斷。

## 建議下一步

1. 處理 5e2d 時，從 bundle 取回內容，不要找分支：`git fetch <bundle 路徑> <分支名>:<分支名>`。bundle 清單用 synology-agent-script 列 `/home/jenkins/git-bundles/agent-framework/`。
2. 給 `/close-check-rumi` 或 `/git-fix` 加執行鎖，例如在 NAS 上建一個帶 session id 和時間的 lock 檔，逾時就失效。這要另開 item，走 Contract／gate。
3. 修好 ea9b 的 PruneStale 復原 bug：wrapper 刪分支時，也要刪掉 clone 的 `origin/<b>` 追蹤 ref。
