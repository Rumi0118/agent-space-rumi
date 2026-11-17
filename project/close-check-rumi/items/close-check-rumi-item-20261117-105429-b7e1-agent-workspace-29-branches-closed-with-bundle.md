# 2026-11-17 步驟 3：agent-workspace 的 29 條殘留分支已以 bundle 關閉（供日後需要時還原）

## 現象

`/close-check-rumi` 步驟 3 對 agent-workspace 做 git-fix Part A step 9：本機 clone、NAS、上游共有 29 條 master 以外的分支（多為 `backup/pre-sync-*`）。`branch-absorb.py` 量得 13 條已 100% 併入 master；其餘比例 0～99%，其內容與 master 後續編輯同行衝突或屬舊備份，手動合併可能回退較新內容，故全部（含 100% 者）用 `git-delete-branches -Bundle` 關閉：每條 NAS tip 存成 bundle、驗證可還原後才在三層刪除（deleted_count=29、failed_count=0）。之後 `git-sync-branches -PruneStale` 回報 branch_count=1（僅 master）、missing_count=0、mismatch_count=0。NAS 另有 `backup__pre-merge-20261102-1386f0e85fe1.bundle`、`backup__pre-sync-20261102-close-9c0099683f9b.bundle` 兩個列於下表（前一輪已存在或本輪產生，bundle 檔均在）。

| 分支 | NAS tip(前12碼) | 已併入 master 比例(%) | bundle |
|---|---|---|---|
| `backup-pre-sync-20261015` | d7348148faf3 | 85 | `/home/jenkins/git-bundles/agent-workspace/backup-pre-sync-20261015-d7348148faf3.bundle` |
| `backup/local-merge-d2c3028a` | d2c3028ac348 | 98 | `/home/jenkins/git-bundles/agent-workspace/backup__local-merge-d2c3028a-d2c3028ac348.bundle` |
| `backup/pre-merge-20261102` | 1386f0e85fe1 | 未量(不在 absorb 輸出) | `/home/jenkins/git-bundles/agent-workspace/backup__pre-merge-20261102-1386f0e85fe1.bundle` |
| `backup/pre-rebase-20261101-143300` | 6c73d969c002 | 99 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-rebase-20261101-143300-6c73d969c002.bundle` |
| `backup/pre-rebase-20261102-194128` | 22fedcb9b989 | 90 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-rebase-20261102-194128-22fedcb9b989.bundle` |
| `backup/pre-sync-20261015-110310` | 470aa483ae9b | 0 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261015-110310-470aa483ae9b.bundle` |
| `backup/pre-sync-20261015-182231` | db370d2656db | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261015-182231-db370d2656db.bundle` |
| `backup/pre-sync-20261023-close` | b47c9b64c1cd | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261023-close-b47c9b64c1cd.bundle` |
| `backup/pre-sync-20261028-062745` | 7bb4e58da698 | 99 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-062745-7bb4e58da698.bundle` |
| `backup/pre-sync-20261028-075640` | 636131a8be8b | 75 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-075640-636131a8be8b.bundle` |
| `backup/pre-sync-20261028-080013` | 3f6cba88506b | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-080013-3f6cba88506b.bundle` |
| `backup/pre-sync-20261028-081556` | 51bf2ed8c821 | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-081556-51bf2ed8c821.bundle` |
| `backup/pre-sync-20261028-100453` | b6cf8115f28b | 99 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261028-100453-b6cf8115f28b.bundle` |
| `backup/pre-sync-20261029-015806` | e165115a1f31 | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-015806-e165115a1f31.bundle` |
| `backup/pre-sync-20261029-231500` | e38909f95349 | 98 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-231500-e38909f95349.bundle` |
| `backup/pre-sync-20261029-apr` | 41f465a088e6 | 94 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261029-apr-41f465a088e6.bundle` |
| `backup/pre-sync-20261102-110252` | 7a2ee34fa4d0 | 72 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-110252-7a2ee34fa4d0.bundle` |
| `backup/pre-sync-20261102-184237` | 57974f8933dd | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-184237-57974f8933dd.bundle` |
| `backup/pre-sync-20261102-194152` | d12ee29fce34 | 90 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-194152-d12ee29fce34.bundle` |
| `backup/pre-sync-20261102-194715` | 77ccc3e399ba | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-194715-77ccc3e399ba.bundle` |
| `backup/pre-sync-20261102-close` | 9c0099683f9b | 98 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261102-close-9c0099683f9b.bundle` |
| `backup/pre-sync-20261103-013500` | 168a92edae76 | 37 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261103-013500-168a92edae76.bundle` |
| `backup/pre-sync-20261103-014349` | 33abf9a380f5 | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261103-014349-33abf9a380f5.bundle` |
| `backup/pre-sync-20261105-163543` | 18732818fb69 | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261105-163543-18732818fb69.bundle` |
| `backup/pre-sync-20261111-101257` | b182118dc82d | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261111-101257-b182118dc82d.bundle` |
| `backup/pre-sync-20261111-103750-clone` | e998c4b930f5 | 99 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261111-103750-clone-e998c4b930f5.bundle` |
| `backup/pre-sync-20261112-020336-clone` | 41bd111a320a | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261112-020336-clone-41bd111a320a.bundle` |
| `backup/pre-sync-20261116-084744-clone` | 3de2817e5a0b | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261116-084744-clone-3de2817e5a0b.bundle` |
| `backup/pre-sync-20261117-023226-clone` | 17766fb17b4e | 100 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261117-023226-clone-17766fb17b4e.bundle` |
| `trash/20261102-ts-review-pub` | b2e56ded02f0 | 99 | `/home/jenkins/git-bundles/agent-workspace/trash__20261102-ts-review-pub-b2e56ded02f0.bundle` |

```reverify
manual: 用 `synology-git-backend -Action list -RemoteRoot /home/jenkins/git-bundles/agent-workspace` 確認上表 bundle 仍在；全部在且無人需要還原其中內容時，現象不成立（此為保存紀錄，不可機械判定「無人需要」）。
```

## 為什麼 agent 不能直接處理

比例低於 100% 的分支含有 master 沒有的行；是否有仍需要的內容（例如 `backup/pre-sync-20261103-013500` 37%、`backup/pre-sync-20261015-110310` 0%）要由熟悉該內容的原作者 session 判斷，agent 不能憑行數猜測價值，也不能手動合併而回退 master 的較新編輯。

## 建議下一步

1. 需要某條內容時：把對應 bundle 用 `git fetch <bundle> <分支名>:restore/<名稱>` 取回，再 `git merge-tree --write-tree master restore/<名稱>` 評估，cherry-pick 需要的 commit 到 master。
2. 確認都不需要後，可由使用者另案 `archive-move` 把 `/home/jenkins/git-bundles/agent-workspace/` 封存。
3. 證據：`git-delete-branches` 輸出 deleted_count=29 failed_count=0；`git-sync-branches -PruneStale` 輸出 branch_count=1 missing_count=0 mismatch_count=0。
4. 同輪另有 agent-framework 的一個分支以 `-Bundle` 收掉：`/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261117-023132-clone-aa549ae12621.bundle`（分支 `backup/pre-sync-20261117-023132-clone`，對應 item `close-check-rumi-item-20261117-103644-9cc9-af-backup-pre-sync-20261117-023132-clone-user-prompt.md`，該 item 內所指分支現已不在三層，需要內容時從此 bundle 還原）。
