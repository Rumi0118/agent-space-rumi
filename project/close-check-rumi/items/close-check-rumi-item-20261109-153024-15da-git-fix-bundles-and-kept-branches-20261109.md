# 2026-11-09 git-fix 以 bundle 關閉 3 條快照分支，agent-framework 另保留 16 條既有分支

## 現象

2026-11-09 /close-check-rumi 步驟 3 跑 git-fix Part A 第 9 步，用 `branch-absorb.py` 量測後做了以下處理：

- 已全部併入 master，直接刪除（三層）：agent-space-rumi `backup/pre-sync-20261109-053523-clone`（dd68f4f，4 個檔案的 blob 都與 master 相同）。
- 以 `git-delete-branches -Bundle` 關閉（bundle 已核對可還原）：
  - agent-space-rumi `backup/pre-sync-20261109-044831-clone`（c485e59）→ `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261109-044831-clone-c485e59bdf9d.bundle`。內容是 synology-agent-script.ps1 與 git-sync-upload-ahead.tests.ps1 的中間版本，是本機 session 修二進位上傳時留下的，已被 v1.7.1（ef10066）取代。
  - agent-framework `backup/pre-sync-20261109-044818-clone`（1f22b5e）→ `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261109-044818-clone-1f22b5e388df.bundle`。與 master 的差異只在 `skills/local-queue/tests/run-all.sh`，忽略 CR 後為 +10/−4 行。
  - agent-framework `backup/pre-sync-20261109-045447-clone`（54ec79d）→ `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261109-045447-clone-54ec79d7dd52.bundle`。與 master 的差異只在 `skills/local-queue/tests/run-all.sh`，忽略 CR 後為 +1/−1 行。
- 未處理、保留：agent-framework 另有 16 條分支（backup/pre-sync-20261102-140700、20261103-015241、20261103-063331、20261105-164024、20261109-111500、keep/dangling-* 9 條、pr-range-evidence、wip/local-queue-max-minutes-20261102）。吸收率在 38%–94% 之間，都是本輪之前就存在的，由既有 item 追蹤：[[close-check-rumi-item-20261105-190000-f4b1-framework-four-unmerged-branches-closed-as-bundles]]、[[close-check-rumi-item-20261105-203000-9a7c-framework-wip-backup-branches-and-ts-subagent-notes]] 等。
- agent-workspace 本機沒有 clone，所以這次沒跑 `git-sync-branches`，只核對了 NAS 與上游的 master（都是 50c7c699）。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-framework
still-true-if: contains backup__pre-sync-20261109-045447-clone
```

## 為什麼 agent 不能直接處理

run-all.sh 的差異行是否該併入 local-queue 測試，要看 local-queue 的設計意圖，而且 local-queue 是 governed asset，修改要走 asset-set＋execute-division。16 條既有分支各有待裁決的 item，收尾 session 不能代為決定。

## 建議下一步

1. 在 agent-framework 執行 `git fetch <bundle> <branch>:tmp/x` 取回兩個 framework bundle，再用 `git diff --ignore-cr-at-eol origin/master tmp/x -- skills/local-queue/tests/run-all.sh` 檢查差異行。有用的走 /asset-set＋/execute-division 併入 local-queue，沒用的就刪掉 bundle。
2. agent-space-rumi 那個 bundle 已被 v1.7.1 取代，可直接刪除。
3. 16 條既有分支依各自的 item 裁決，再用 `git-delete-branches`（必要時加 `-Bundle`）關閉。
