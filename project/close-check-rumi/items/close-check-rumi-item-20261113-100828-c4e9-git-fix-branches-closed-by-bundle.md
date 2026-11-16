# git-fix 2026-11-13：未完全吸收的 backup／側分支以 bundle 封存，內容需人工判斷是否補回主線
- 建立：2026-11-13（/close-check-rumi 步驟 3，git-fix Part A step 9）
- 類型：分支收尾紀錄
- Priority：低

## 現象

本次 `branch-absorb.py` 量測顯示下列分支的新增行未 100% 存在於主線（比例見各列）。因其多為他人／舊 session 的 `backup/pre-sync-*`、`pre-rebase-*`、已 gate-qa PASS 收尾的側分支，與主線後續編輯同段衝突，不能盲目合併。已用 `git-delete-branches -Bundle` 把各分支 NAS tip 存為 bundle（已驗證可還原），並刪除三層分支。三層 repo 現各只剩 master（agent-framework 另保留進行中的 `wip/local-queue-scripts-20261111`）。bundle 清單如下（`/home/jenkins/git-bundles/<repo>/`）：

### agent-framework（5 個）

- `_sync-asset-archive-9dd15a5` tip `9dd15a5b2d85` → `/home/jenkins/git-bundles/agent-framework/_sync-asset-archive-9dd15a5-9dd15a5b2d85.bundle`
- `backup/pre-sync-20261008-163146` tip `5e94bb432c0a` → `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261008-163146-5e94bb432c0a.bundle`
- `backup/pre-sync-20261030-111741` tip `7b30e8c26fce` → `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261030-111741-7b30e8c26fce.bundle`
- `backup/pre-sync-20261102-110252` tip `af4b1bea2a32` → `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261102-110252-af4b1bea2a32.bundle`
- `pr-range-evidence` tip `f501dff8ab92` → `/home/jenkins/git-bundles/agent-framework/pr-range-evidence-f501dff8ab92.bundle`

### agent-space-rumi（15 個）

- `backup-sgb-read-ref-run-20261021` tip `b1fce74e6386` → `/home/jenkins/git-bundles/agent-space-rumi/backup-sgb-read-ref-run-20261021-b1fce74e6386.bundle`
- `backup/pre-align-20261103` tip `89c09c6f270c` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-align-20261103-89c09c6f270c.bundle`
- `backup/pre-item51-option3-reset-20261004-121135` tip `310bc50e82f7` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7.bundle`
- `backup/pre-rebase-20261029-1400` tip `96204e6755b6` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261029-1400-96204e6755b6.bundle`
- `backup/pre-rebase-20261102-031132` tip `d3420a43a930` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-rebase-20261102-031132-d3420a43a930.bundle`
- `backup/pre-sync-20261021-175919` tip `f011d58435bf` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261021-175919-f011d58435bf.bundle`
- `backup/pre-sync-20261022-close-check` tip `965f0cb155f8` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261022-close-check-965f0cb155f8.bundle`
- `backup/pre-sync-20261023-1` tip `9ba60447f46b` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261023-1-9ba60447f46b.bundle`
- `backup/pre-sync-20261027-1730` tip `c9d452a65080` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261027-1730-c9d452a65080.bundle`
- `backup/pre-sync-20261028-134900` tip `225838d61c13` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261028-134900-225838d61c13.bundle`
- `backup/pre-sync-20261103-094914` tip `0fe56fb90633` → `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261103-094914-0fe56fb90633.bundle`
- `cnt-header` tip `90c923c1b079` → `/home/jenkins/git-bundles/agent-space-rumi/cnt-header-90c923c1b079.bundle`
- `pub-reclaim` tip `70e335a82030` → `/home/jenkins/git-bundles/agent-space-rumi/pub-reclaim-70e335a82030.bundle`
- `sgb-fetch-ref-identity` tip `01bdaf18f4b2` → `/home/jenkins/git-bundles/agent-space-rumi/sgb-fetch-ref-identity-01bdaf18f4b2.bundle`
- `sgb-publish-clean-clone` tip `b8da0d50c052` → `/home/jenkins/git-bundles/agent-space-rumi/sgb-publish-clean-clone-b8da0d50c052.bundle`

### agent-workspace（16 個）

- `backup-pre-sync-20261015` tip `d7348148faf3` → `/home/jenkins/git-bundles/agent-workspace/backup-pre-sync-20261015-d7348148faf3.bundle`
- `backup/local-merge-d2c3028a` tip `d2c3028ac348` → `/home/jenkins/git-bundles/agent-workspace/backup__local-merge-d2c3028a-d2c3028ac348.bundle`
- `backup/pre-rebase-20261101-143300` tip `6c73d969c002` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-rebase-20261101-143300-6c73d969c002.bundle`
- `backup/pre-rebase-20261102-194128` tip `22fedcb9b989` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-rebase-20261102-194128-22fedcb9b989.bundle`
- `backup/pre-sync-20261015-110310` tip `470aa483ae9b` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261015-110310-470aa483ae9b.bundle`
- `backup/pre-sync-20261028-062745` tip `7bb4e58da698` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-062745-7bb4e58da698.bundle`
- `backup/pre-sync-20261028-075640` tip `636131a8be8b` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-075640-636131a8be8b.bundle`
- `backup/pre-sync-20261028-100453` tip `b6cf8115f28b` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-100453-b6cf8115f28b.bundle`
- `backup/pre-sync-20261029-231500` tip `e38909f95349` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-231500-e38909f95349.bundle`
- `backup/pre-sync-20261029-apr` tip `41f465a088e6` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-apr-41f465a088e6.bundle`
- `backup/pre-sync-20261102-110252` tip `7a2ee34fa4d0` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-110252-7a2ee34fa4d0.bundle`
- `backup/pre-sync-20261102-194152` tip `d12ee29fce34` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-194152-d12ee29fce34.bundle`
- `backup/pre-sync-20261102-close` tip `9c0099683f9b` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-close-9c0099683f9b.bundle`
- `backup/pre-sync-20261103-013500` tip `168a92edae76` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261103-013500-168a92edae76.bundle`
- `backup/pre-sync-20261111-103750-clone` tip `e998c4b930f5` → `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261111-103750-clone-e998c4b930f5.bundle`
- `trash/20261102-ts-review-pub` tip `b2e56ded02f0` → `/home/jenkins/git-bundles/agent-workspace/trash__20261102-ts-review-pub-b2e56ded02f0.bundle`

各分支吸收比例與缺行數的原始量測輸出存於本機 `C:	mp\gf\<repo>.txt`（branch-absorb.py 輸出）；最低者：agent-framework `backup/pre-sync-20261102-110252` 2%（local-queue delegate.sh WIP）、`backup/pre-sync-20261008-163146` 22%；agent-workspace `backup/pre-sync-20261103-013500` 48%（NAS 主樹 rescue WIP）、`backup/pre-sync-20261102-110252` 74%；agent-space-rumi `backup/pre-sync-20261103-094914` 0%（git-fix 本機 clone 快照）、`backup/pre-rebase-20261102-031132` 50%。

## 為什麼 agent 不能直接處理

缺的行是否仍有價值（還是已被主線較新寫法取代）需要懂各 item 脈絡的人判斷；盲目 merge 可能回退主線較新的內容。bundle 已保存全部 commit，沒有內容遺失。

## 建議下一步

需要時在 clone 內 `git fetch <bundle> <branch>:<branch>` 還原，再用 `git merge-tree --write-tree master <branch>` 判斷；優先檢視低比例者（上列四個 ≤50%）。其餘 ≥74% 者多半只差檔名／格式差異，可不處理。bundle 保存期限無限，不需急。

```reverify
manual: 檢查 NAS /home/jenkins/git-bundles/ 下上述 bundle 是否仍在、是否已有人還原並補回主線
```

## 併入（2026-11-16，/auto-project-run review-1，來自 asset-maintenance）

併入 [merged-git-fix-bundled-branches-20261113](../../../../agent-workspace/asset-maintain/asset-maintenance/archive/merged-git-fix-bundled-branches-20261113.md)：該 item 記的是同一次 2026-11-13 `/git-fix` 以 `-Bundle` 關閉的 agent-space-rumi 15 個分支（含 `sgb-publish-clean-clone`），處理內容與本 item 相同（還原 bundle、看未吸收行、無價值就封存）。其中 agent-framework `wip/local-queue-scripts-20261111` 一條併入 4c1e item。
