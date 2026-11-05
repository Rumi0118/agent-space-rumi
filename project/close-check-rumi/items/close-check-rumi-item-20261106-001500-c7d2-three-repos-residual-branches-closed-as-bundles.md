# 2026-11-06 /close-check-rumi 步驟 3：三個 repo 的 52 條殘留分支以 bundle 封存後三層刪除

## 現象

2026-11-06 步驟 3 依 git-fix Part A step 9 對三個 repo 跑 `git-sync-branches -PruneStale` 與 `git-delete-branches -Bundle`：每條分支的 NAS tip 先存成 bundle、取回驗證可還原，才在三層刪除。三層現況：四個 repo 都只剩 master，`missing_count=0`、`mismatch_count=0`。agent-framework 的 `_sync-asset-archive-9dd15a5`、`backup/pre-align-20261105`、`backup/pre-sync-20261105-164024`、`wip/local-queue-max-minutes-20261102` 由前一輪（[[close-check-rumi-item-20261105-190000-f4b1-framework-four-unmerged-branches-closed-as-bundles]]）先刪過；本輪中途這四條被別的 session 刪掉又從不可達 commit 重建，才重新封存，所以 bundle 的 tip sha 與 f4b1 項目所列不同（`_sync-asset-archive` 為 a9aecd355d5c，`pre-align` 為 0123a90d5162）。

agent-framework（14 條）：
- `backup/pre-rebase-20261102-140525` tip `71ae5f21fe79` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-rebase-20261102-140525-71ae5f21fe79.bundle`
- `backup/pre-sync-20261009-023033` tip `0eec85c4e4c6` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261009-023033-0eec85c4e4c6.bundle`
- `backup/pre-sync-20261025-182957` tip `245a7538a94c` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261025-182957-245a7538a94c.bundle`
- `backup/pre-sync-20261028-064601` tip `f556e2d577f1` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261028-064601-f556e2d577f1.bundle`
- `backup/pre-sync-20261028-065958` tip `0227ada1d125` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261028-065958-0227ada1d125.bundle`
- `backup/pre-sync-20261102-110252` tip `af4b1bea2a32` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261102-110252-af4b1bea2a32.bundle`
- `backup/pre-sync-20261102-140700` tip `4f455e16cd95` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261102-140700-4f455e16cd95.bundle`
- `backup/pre-sync-20261103-015241` tip `f20bcab2400c` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261103-015241-f20bcab2400c.bundle`
- `backup/pre-sync-20261103-063331` tip `06c0e37c9341` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261103-063331-06c0e37c9341.bundle`
- `pr-range-evidence` tip `f501dff8ab92` -> `/home/jenkins/git-bundles/agent-framework/pr-range-evidence-f501dff8ab92.bundle`
- `_sync-asset-archive-9dd15a5` tip `a9aecd355d5c` -> `/home/jenkins/git-bundles/agent-framework/_sync-asset-archive-9dd15a5-a9aecd355d5c.bundle`
- `backup/pre-align-20261105` tip `0123a90d5162` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-align-20261105-0123a90d5162.bundle`
- `backup/pre-sync-20261105-164024` tip `5187b873d3d3` -> `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261105-164024-5187b873d3d3.bundle`
- `wip/local-queue-max-minutes-20261102` tip `600b49e280fb` -> `/home/jenkins/git-bundles/agent-framework/wip__local-queue-max-minutes-20261102-600b49e280fb.bundle`

agent-workspace（6 條）：
- `backup/local-merge-d2c3028a` tip `d2c3028ac348` -> `/home/jenkins/git-bundles/agent-workspace/backup__local-merge-d2c3028a-d2c3028ac348.bundle`
- `backup/pre-merge-20261102` tip `1386f0e85fe1` -> `/home/jenkins/git-bundles/agent-workspace/backup__pre-merge-20261102-1386f0e85fe1.bundle`
- `backup/pre-rebase-20261102-194128` tip `22fedcb9b989` -> `/home/jenkins/git-bundles/agent-workspace/backup__pre-rebase-20261102-194128-22fedcb9b989.bundle`
- `backup/pre-sync-20261102-194152` tip `d12ee29fce34` -> `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-194152-d12ee29fce34.bundle`
- `backup/pre-sync-20261102-close` tip `9c0099683f9b` -> `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-close-9c0099683f9b.bundle`
- `backup/pre-sync-20261103-013500` tip `168a92edae76` -> `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261103-013500-168a92edae76.bundle`

agent-space-rumi（32 條）：
- `backup-pre-align-20261007` tip `ec6c073ee1e8` -> `/home/jenkins/git-bundles/agent-space-rumi/backup-pre-align-20261007-ec6c073ee1e8.bundle`
- `backup/pre-align-20261103` tip `89c09c6f270c` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-align-20261103-89c09c6f270c.bundle`
- `backup/pre-item51-option3-reset-20261004-121135` tip `310bc50e82f7` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7.bundle`
- `backup/pre-rebase-20261029-023239` tip `45a48cda3297` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261029-023239-45a48cda3297.bundle`
- `backup/pre-rebase-20261029-024416` tip `d59133c6c4c4` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261029-024416-d59133c6c4c4.bundle`
- `backup/pre-rebase-20261029-025256` tip `95c7afd2a74b` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261029-025256-95c7afd2a74b.bundle`
- `backup/pre-rebase-20261102-031132` tip `d3420a43a930` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261102-031132-d3420a43a930.bundle`
- `backup/pre-rebase-20261103-014728` tip `619abe6916f2` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261103-014728-619abe6916f2.bundle`
- `backup/pre-rebase-20261103-020225` tip `eaf98bbc993e` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261103-020225-eaf98bbc993e.bundle`
- `backup/pre-rebase-20261103-020252` tip `eaf98bbc993e` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261103-020252-eaf98bbc993e.bundle`
- `backup/pre-rebase-20261103-062738` tip `4fed37178770` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261103-062738-4fed37178770.bundle`
- `backup/pre-sync-20261004-close-item38` tip `d4bc30592976` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261004-close-item38-d4bc30592976.bundle`
- `backup/pre-sync-20261005-103255` tip `7edfe462042a` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261005-103255-7edfe462042a.bundle`
- `backup/pre-sync-20261006-021953` tip `d1e281ee5183` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261006-021953-d1e281ee5183.bundle`
- `backup/pre-sync-20261006-095428` tip `706f7dce21a5` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261006-095428-706f7dce21a5.bundle`
- `backup/pre-sync-20261006-095622-2` tip `731ca2d9c415` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261006-095622-2-731ca2d9c415.bundle`
- `backup/pre-sync-20261008-025656` tip `62314d20ca62` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261008-025656-62314d20ca62.bundle`
- `backup/pre-sync-20261008-101321` tip `27cb9319ae0f` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261008-101321-27cb9319ae0f.bundle`
- `backup/pre-sync-20261008-1810` tip `599cd3f619be` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261008-1810-599cd3f619be.bundle`
- `backup/pre-sync-20261008-202338` tip `c9358a350a90` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261008-202338-c9358a350a90.bundle`
- `backup/pre-sync-20261009-023033` tip `b3bfc36ce893` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261009-023033-b3bfc36ce893.bundle`
- `backup/pre-sync-20261010-032504` tip `62d1f66fa068` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261010-032504-62d1f66fa068.bundle`
- `backup/pre-sync-20261014-112600` tip `a17b53ebfdf4` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261014-112600-a17b53ebfdf4.bundle`
- `backup/pre-sync-20261028-104445` tip `def7a1a46533` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261028-104445-def7a1a46533.bundle`
- `backup/pre-sync-20261029-014619` tip `f8e40b554d4c` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261029-014619-f8e40b554d4c.bundle`
- `backup/pre-sync-20261029-023410` tip `4496980cae10` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261029-023410-4496980cae10.bundle`
- `backup/pre-sync-20261029-local-cd4f2cd` tip `cd4f2cd92ea6` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261029-local-cd4f2cd-cd4f2cd92ea6.bundle`
- `backup/pre-sync-20261102-close` tip `8e99db8a4a58` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261102-close-8e99db8a4a58.bundle`
- `backup/pre-sync-20261103-014801` tip `ead2737fad1d` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261103-014801-ead2737fad1d.bundle`
- `backup/pre-sync-20261103-062918` tip `5a84d10d7a8c` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261103-062918-5a84d10d7a8c.bundle`
- `backup/pre-sync-20261103-094914` tip `0fe56fb90633` -> `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261103-094914-0fe56fb90633.bundle`
- `pub-reclaim` tip `70e335a82030` -> `/home/jenkins/git-bundles/agent-space-rumi/pub-reclaim-70e335a82030.bundle`

```reverify
check: nas ls /home/jenkins/git-bundles/agent-framework
still-true-if: contains wip__local-queue-max-minutes-20261102-600b49e280fb.bundle
check: nas ls /home/jenkins/git-bundles/agent-workspace
still-true-if: contains backup__local-merge-d2c3028a-d2c3028ac348.bundle
check: nas ls /home/jenkins/git-bundles/agent-space-rumi
still-true-if: contains backup-pre-align-20261007-ec6c073ee1e8.bundle
```

## 為什麼 agent 不能直接處理

這些分支的內容與後來 master 的同一行有衝突或已部分吸收（吸收率都低於 100%），硬合併可能把較新的內容改回去；哪些內容值得救回需要看過原作者意圖的人判斷。git-fix 規定這種情況只能 bundle 封存、不得自行合併。

## 建議下一步

1. 需要某條分支內容時：`git clone` 或 `git fetch` 對應 bundle 到暫存 repo，用 `git diff master <branch>` 看差異，再走 /asset-set + /execute-division 併入。
2. 確認沒有需要救回的內容後，這些 bundle 可由使用者決定保留期限；沒有急迫性。
3. 前一輪 f4b1 項目內的 sha 與本輪不同，f4b1 的 reverify 仍成立（檔名同），不需修改。
