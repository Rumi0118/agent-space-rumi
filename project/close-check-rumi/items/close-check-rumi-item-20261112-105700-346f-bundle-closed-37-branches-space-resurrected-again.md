# 2026-11-12 以 bundle 關閉 37 條分支；agent-space-rumi 的 15 條當場又被推回三層

- 建立：2026-11-12（/close-check-rumi 步驟 3／6）
- 類型：機制缺口＋他 session 併發
- 關聯：[[close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale]]、synology-agent-script-maintain `items/todo-prunestale-resurrects-bundled-branches-20261112.md`、[[close-check-rumi-item-20261112-104621-2110-aw-clone-dirtied-by-live-split-all]]

## 現象

- 步驟 3 用 `branch-absorb.py` 量測後：
  - 吸收率 100% 的分支以 `git-delete-branches` 刪除（framework 12、knowledge 1、space 38、workspace 20；failed 0）。
  - 吸收率低於 100% 的 37 條以 `git-delete-branches -Bundle` 關閉（framework 5、space 15、workspace 17；deleted 37、failed 0）。每條 bundle 都經 wrapper 驗證可還原後才刪除，清單如下。
- 10:53 以不帶 `-PruneStale` 的 `git-sync-branches` 複查時，agent-space-rumi 剩 20 條分支（`missing_count` 3、`mismatch_count` 1）。
  - 上表 space 的 15 條全部以同 sha 回到三層，另有 4 條已 100% 吸收、已刪的分支也回來：`backup/pre-sync-20261015-110310`、`backup/pre-sync-20261029-035039`、`backup/pre-sync-20261029-114923`、`-squashed`。
  - clone 的 reflog（例如 `pub-reclaim@{2026-11-12 10:53:07}: fetch ... storing head`）顯示是從上游重新抓回來的。也就是說，刪除之後有另一端把它們推回了上游。
  - 同一時段另一台機器（使用者 `Synology`）也在跑 /close-check-rumi，見 item 2110。
- 另有 3 條無法同步：
  - `cnt-header` 與 `sgb-fetch-ref-identity` 被本機殘留 worktree `C:/Users/rumilu/AppData/Local/Temp/sgbwt3`、`sgbwt` 佔用（`fetch-from-nas-failed: refusing to fetch into branch ... checked out`）。
  - `sgb-publish-clean-clone` 上游缺。
- framework、knowledge 最終 `branch_count` 1、`missing_count` 0、`mismatch_count` 0。workspace 見 item 2110 與本輪另一筆 workspace clone item。

| repo | branch | sha12 | bundle |
|---|---|---|---|
| agent-framework | `_sync-asset-archive-9dd15a5` | `9dd15a5b2d85` | `/home/jenkins/git-bundles/agent-framework/_sync-asset-archive-9dd15a5-9dd15a5b2d85.bundle` |
| agent-framework | `backup/pre-sync-20261008-163146` | `5e94bb432c0a` | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261008-163146-5e94bb432c0a.bundle` |
| agent-framework | `backup/pre-sync-20261030-111741` | `7b30e8c26fce` | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261030-111741-7b30e8c26fce.bundle` |
| agent-framework | `backup/pre-sync-20261102-110252` | `af4b1bea2a32` | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261102-110252-af4b1bea2a32.bundle` |
| agent-framework | `pr-range-evidence` | `f501dff8ab92` | `/home/jenkins/git-bundles/agent-framework/pr-range-evidence-f501dff8ab92.bundle` |
| agent-space-rumi | `backup-sgb-read-ref-run-20261021` | `b1fce74e6386` | `/home/jenkins/git-bundles/agent-space-rumi/backup-sgb-read-ref-run-20261021-b1fce74e6386.bundle` |
| agent-space-rumi | `backup/pre-align-20261103` | `89c09c6f270c` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-align-20261103-89c09c6f270c.bundle` |
| agent-space-rumi | `backup/pre-item51-option3-reset-20261004-121135` | `310bc50e82f7` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7.bundle` |
| agent-space-rumi | `backup/pre-rebase-20261029-1400` | `96204e6755b6` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261029-1400-96204e6755b6.bundle` |
| agent-space-rumi | `backup/pre-rebase-20261102-031132` | `d3420a43a930` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261102-031132-d3420a43a930.bundle` |
| agent-space-rumi | `backup/pre-sync-20261021-175919` | `f011d58435bf` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261021-175919-f011d58435bf.bundle` |
| agent-space-rumi | `backup/pre-sync-20261022-close-check` | `965f0cb155f8` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261022-close-check-965f0cb155f8.bundle` |
| agent-space-rumi | `backup/pre-sync-20261023-1` | `9ba60447f46b` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261023-1-9ba60447f46b.bundle` |
| agent-space-rumi | `backup/pre-sync-20261027-1730` | `c9d452a65080` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261027-1730-c9d452a65080.bundle` |
| agent-space-rumi | `backup/pre-sync-20261028-134900` | `225838d61c13` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261028-134900-225838d61c13.bundle` |
| agent-space-rumi | `backup/pre-sync-20261103-094914` | `0fe56fb90633` | `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261103-094914-0fe56fb90633.bundle` |
| agent-space-rumi | `cnt-header` | `90c923c1b079` | `/home/jenkins/git-bundles/agent-space-rumi/cnt-header-90c923c1b079.bundle` |
| agent-space-rumi | `pub-reclaim` | `70e335a82030` | `/home/jenkins/git-bundles/agent-space-rumi/pub-reclaim-70e335a82030.bundle` |
| agent-space-rumi | `sgb-fetch-ref-identity` | `01bdaf18f4b2` | `/home/jenkins/git-bundles/agent-space-rumi/sgb-fetch-ref-identity-01bdaf18f4b2.bundle` |
| agent-space-rumi | `sgb-publish-clean-clone` | `b8da0d50c052` | `/home/jenkins/git-bundles/agent-space-rumi/sgb-publish-clean-clone-b8da0d50c052.bundle` |
| agent-workspace | `backup-pre-sync-20261015` | `d7348148faf3` | `/home/jenkins/git-bundles/agent-workspace/backup-pre-sync-20261015-d7348148faf3.bundle` |
| agent-workspace | `backup/local-merge-d2c3028a` | `d2c3028ac348` | `/home/jenkins/git-bundles/agent-workspace/backup__local-merge-d2c3028a-d2c3028ac348.bundle` |
| agent-workspace | `backup/pre-rebase-20261101-143300` | `6c73d969c002` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-rebase-20261101-143300-6c73d969c002.bundle` |
| agent-workspace | `backup/pre-rebase-20261102-194128` | `22fedcb9b989` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-rebase-20261102-194128-22fedcb9b989.bundle` |
| agent-workspace | `backup/pre-sync-20261015-110310` | `470aa483ae9b` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261015-110310-470aa483ae9b.bundle` |
| agent-workspace | `backup/pre-sync-20261028-062745` | `7bb4e58da698` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-062745-7bb4e58da698.bundle` |
| agent-workspace | `backup/pre-sync-20261028-075640` | `636131a8be8b` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-075640-636131a8be8b.bundle` |
| agent-workspace | `backup/pre-sync-20261028-081556` | `51bf2ed8c821` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-081556-51bf2ed8c821.bundle` |
| agent-workspace | `backup/pre-sync-20261028-100453` | `b6cf8115f28b` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-100453-b6cf8115f28b.bundle` |
| agent-workspace | `backup/pre-sync-20261029-015806` | `e165115a1f31` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-015806-e165115a1f31.bundle` |
| agent-workspace | `backup/pre-sync-20261029-231500` | `e38909f95349` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-231500-e38909f95349.bundle` |
| agent-workspace | `backup/pre-sync-20261029-apr` | `41f465a088e6` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-apr-41f465a088e6.bundle` |
| agent-workspace | `backup/pre-sync-20261102-110252` | `7a2ee34fa4d0` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-110252-7a2ee34fa4d0.bundle` |
| agent-workspace | `backup/pre-sync-20261102-194152` | `d12ee29fce34` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-194152-d12ee29fce34.bundle` |
| agent-workspace | `backup/pre-sync-20261102-close` | `9c0099683f9b` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-close-9c0099683f9b.bundle` |
| agent-workspace | `backup/pre-sync-20261103-013500` | `168a92edae76` | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261103-013500-168a92edae76.bundle` |
| agent-workspace | `trash/20261102-ts-review-pub` | `b2e56ded02f0` | `/home/jenkins/git-bundles/agent-workspace/trash__20261102-ts-review-pub-b2e56ded02f0.bundle` |

```reverify
check: git -C C:/Users/rumilu/.claude/agent-space-rumi branch --list pub-reclaim cnt-header backup/pre-item51-option3-reset-20261004-121135
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 再刪一次也會再被推回來。另一台機器的 /close-check-rumi 正在同一時段跑 `git-sync-branches -PruneStale`，會依還原規則把這些分支推回上游。要讓刪除收斂，得先修 wrapper：有同 sha bundle 時不還原。修 wrapper 屬於 synology-agent-script-maintain 的機制修改，已開 item，收尾流程不能就地改。
- `sgbwt`／`sgbwt3` 兩個 worktree 是其他 session 的 sgb 測試留下的。無法確認是否已廢棄，所以不移除。

## 建議下一步

1. 先完成 synology-agent-script-maintain `todo-prunestale-resurrects-bundled-branches-20261112.md`：`-PruneStale` 遇到已有同 sha bundle 的分支時，只刪 tracking ref、不還原。
2. 修好並部署到各機器後，在沒有其他 /close-check-rumi 或 /git-fix 併發時，對 agent-space-rumi 重跑 `/git-fix` Part A step 9。上表 space 的 15 條已有 bundle，可直接用 `git-delete-branches`（不必再 `-Bundle`）刪除；另外 4 條已 100% 吸收的也一起刪。
3. 確認 `C:/Users/rumilu/AppData/Local/Temp/sgbwt`、`sgbwt3` 已無人使用後，執行 `git -C ~/.claude/agent-space-rumi worktree remove <path>`，再同步 `cnt-header`、`sgb-fetch-ref-identity`。
