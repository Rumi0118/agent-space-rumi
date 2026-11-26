# 2026-11-19 10206-DT-016 /git-fix：agent-framework 17 條分支以 bundle 關閉；agent-space-rumi 9 條因多機並行收尾又復活、未重刪

## 現象

2026-11-19 10206-DT-016 /close-check-rumi 步驟 3（/git-fix Part A step 9）結果：

- **agent-framework**：以下 17 條分支吸收率未達 100%，`git merge-tree` 和較新的 master 衝突，所以用 `git-delete-branches -Bundle` 關閉。bundle 已驗證可還原，三層都已刪除。
  - bundle 目錄：`/home/jenkins/git-bundles/agent-framework/`。
  - 檔名：`_sync-asset-archive-9dd15a5-9dd15a5b2d85`、`backup__pre-sync-20261102-110252-af4b1bea2a32`、`backup__pre-sync-20261102-140700-4f455e16cd95`、`backup__pre-sync-20261103-015241-f20bcab2400c`、`backup__pre-sync-20261103-063331-06c0e37c9341`、`backup__pre-sync-20261105-164024-5187b873d3d3`、`backup__pre-sync-20261109-111500-89cdd805bfe4`、`keep__dangling-172189d-172189df6870`、`keep__dangling-2b94075-2b9407563e2c`、`keep__dangling-53d6d89-53d6d8926f62`、`keep__dangling-5b7b834-5b7b83493ae6`、`keep__dangling-7d914ae-7d914ae39787`、`keep__dangling-82b862f-82b862fb0af4`、`keep__dangling-a6c865c-a6c865cecfd2`、`keep__dangling-ce8a096-ce8a0965e92e`、`keep__dangling-dfca7d1-dfca7d1b3f21`、`pr-range-evidence-f501dff8ab92`（副檔名皆為 `.bundle`）。
  - 保留分支：`wip/local-queue-max-minutes-20261102`。這條分支 11-10 與 11-18 都已用 bundle 關閉過，又出現在三層，可能也是被其他機器推回的。本輪把它視為可能進行中，沒有關閉。
  - 三層 HEAD 都是 3c5903a。
- **agent-space-rumi**：已刪除 6 條 100% 吸收的分支，另把 3 條分支用 bundle 關閉（`/home/jenkins/git-bundles/agent-space-rumi/`）：`backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7`、`backup__pre-sync-20261029-142546-ef1621ddc730`、`backup__pre-sync-20261103-002519-83aadf63b5a5`。
  - 同一時段，10202-DT-007（02:00–02:05 的 commit 6066b32、9cb6e66、7219927）與 10401-DT-010（02:12 的 6f15280）也在跑 /close-check-rumi。其中一台的 clone 仍保有舊分支，`git-sync-branches` 把這 9 條全部推回 NAS 與上游，另外還新增了 `backup/pre-sync-20261118-180806-clone`。
  - 本輪結束時 space 有 11 條分支（master 加 10 條 backup），`missing=0`、`mismatch=0`。三層 HEAD 是 6f15280。
- **agent-workspace**：`backup/pre-sync-20261118-085910-clone`（7bc1864）與 `backup/pre-sync-20261118-180031-clone`（472aa2f）都是其他機器 11-18 當天建立的，本輪視為進行中保留。三層 HEAD 是 14c4bec。
- 副作用：d5e8 項的 reverify 寫的是「分支不存在才算現象成立」，所以分支復活後，reverify.py 會把 d5e8 誤判為 RESOLVED。本輪沒有封存 d5e8。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch -a --list *backup/pre-sync-20261103-002519*
still-true-if: contains backup/pre-sync-20261103-002519
```

## 為什麼 agent 不能直接處理

多台機器同時跑收尾時，各自的 clone 會把對方剛刪掉的分支再推回去。如果這裡再刪一次，只會和其他機器互相覆蓋，無法收斂。根因是 `git-sync-branches -PruneStale` 的還原規則有缺口（見 [[close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale]]），要改共用 wrapper，必須走 synology-agent-script-maintain 的 item 與測試流程。至於保留的 wip 分支與 aw 的 -clone 分支是否真的仍在進行中，要由建立它們的 session 或使用者確認。

## 建議下一步

1. 先修 ea9b 指出的缺口：`-PruneStale` 在還原分支前，先查 `/home/jenkins/git-bundles/<repo>/` 是否已有同 tip 的 bundle，有就不還原。修好後找一台機器單獨跑一次 `/git-fix`，不要和其他機器同時跑，用 `-Bundle` 收掉 space 的 10 條 backup 分支。
2. 確認 `wip/local-queue-max-minutes-20261102` 沒有人在做之後，依 git-fix step 9 用 `-Bundle` 關閉。11-18 已有同 tip（600b49e280fb）的 bundle。
3. 確認 aw 的兩條 `-clone` 分支的原 session 已結束後，量測吸收率並依 step 9 收尾。
4. 修改 d5e8 的 reverify block，改成檢查 bundle 是否存在，避免分支復活時被誤判為 RESOLVED。
