# 2026-11-19 步驟 3：/git-fix 把 agent-space-rumi 3 條、agent-framework 4 條分支以 bundle 關閉，分支收斂到 master 加已記錄的備份

## 現象

`/close-check-rumi` 步驟 3（/git-fix Part A step 9）對下列 7 條分支量吸收率，結果都未達 100%，所以用 `git-delete-branches -Bundle` 關閉。bundle 在 NAS 驗證可還原後，三層都刪除這些分支。

| repo | 分支 | bundle |
|---|---|---|
| agent-space-rumi | `backup/pre-item51-option3-reset-20261004-121135` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7.bundle` |
| agent-space-rumi | `backup/pre-sync-20261029-142546` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261029-142546-ef1621ddc730.bundle` |
| agent-space-rumi | `backup/pre-sync-20261103-002519` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261103-002519-83aadf63b5a5.bundle` |
| agent-framework | `keep/dangling-a6c865c` | `/home/jenkins/git-bundles/agent-framework/keep__dangling-a6c865c-a6c865cecfd2.bundle` |
| agent-framework | `keep/dangling-ce8a096` | `/home/jenkins/git-bundles/agent-framework/keep__dangling-ce8a096-ce8a0965e92e.bundle` |
| agent-framework | `pr-range-evidence` | `/home/jenkins/git-bundles/agent-framework/pr-range-evidence-f501dff8ab92.bundle` |
| agent-framework | `wip/local-queue-max-minutes-20261102` | `/home/jenkins/git-bundles/agent-framework/wip__local-queue-max-minutes-20261102-600b49e280fb.bundle` |

- agent-space-rumi 的 3 條：[[close-check-rumi-item-20261119-021603-3dbd-gitfix-10206-bundles-and-concurrent-resurrected-branches]] 記錄它們被多機並行收尾推回三層。本輪再次關閉，同名 bundle 已存在，sha 相同。
- agent-framework 的 4 條：同樣是 3dbd 記錄過已 bundle、又被推回的分支。`wip/local-queue-max-minutes-20261102` 在 11-10、11-18、11-19 都已有同 tip（600b49e280fb）的 bundle，本輪判定不是進行中，予以關閉。
- 分支數變化：
  - agent-framework：5 → 1（三層 HEAD 3c5903a）。
  - agent-knowledge：2 → 1（227ffb3）。
  - agent-space-rumi：11 → 2（master 加 [[close-check-rumi-item-20261119-022354-bbc2-space-backup-180806-clone-sgb-fetch-head-race-fix]] 的備份分支）。
  - agent-workspace：保留 master 加 2 條 11-18 的 `-clone` 備份，見 3dbd 與 [[close-check-rumi-item-20261119-021500-7b3e-aw-clone-dirty-by-live-asset-maintenance-session]]。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi rev-parse --verify -q refs/remotes/origin/backup/pre-sync-20261103-002519
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

這 7 條分支的內容只留在 bundle 裡，任何一條要不要撿回來，屬於原作者或使用者的判斷。如果多台機器又同時跑收尾，這些分支可能再被推回（根因見 [[close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale]]），要等共用 wrapper 修好才能根除。

## 建議下一步

1. 需要某條分支的內容時，在 NAS 用 `git bundle verify` 和 `git fetch <bundle> <分支>:<分支>` 還原，比對後再決定。
2. 下次 /git-fix 若又看到這些分支名，先確認 ea9b 是否已修，不要重複 bundle。
3. 本 item 只是紀錄，原作者確認不需要後即可封存。reverify 檢查 origin 上是否還有 `backup/pre-sync-20261103-002519`：沒有＝本紀錄的關閉狀態仍成立；若它被推回，reverify 會轉 RESOLVED，那時要依建議 2 判斷，不可當成已解決直接封存。
