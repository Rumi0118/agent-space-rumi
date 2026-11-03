# 分支收斂：缺三層刪分支與 bundle 備份 action

- 建立：2026-11-03；完成：2026-11-03
- 類型：缺 action（原本只能 `archive/<b>` 改名，分支數持續增加；agent 被 hook 擋強制刪分支指令，沒有三層刪除路徑）
- 使用者要求：「現在有很多分支，依照 simply-check 的方向，也是要讓他收斂」

## 內容

- backend v2.31.0：`bundle-branch`（`name@sha`，寫 `/home/jenkins/git-bundles/<repo>/` 並用 `git bundle verify` + 還原到暫存 bare repo 比對 sha）、`retire-branch`（NAS + upstream 不強制刪除，tip 必須等於 sha，拒絕 checked-out 與 master/main）。測試 `tests/bundle-retire.tests.ps1` live GREEN。
- wrapper v1.7.0：`git-delete-branches -Branches a,b [-Bundle]`，三層刪除；`git-sync-upload-ahead` 不再開 `backup/pre-sync-*`／`backup/pre-rebase-*`（它本來就拒絕未發布的他人內容，被對齊掉的都已發布）。測試 `tests/git-archive-snapshot.tests.ps1 -Only D` 與 `tests/git-sync-upload-ahead.tests.ps1` GREEN。
- `git-archive-branches`、`archive-branch` 保留但 git-fix 不再使用。

## 2026-11-03 實跑收斂結果

分支數（含 master）：agent-framework 51→9、agent-knowledge 5→1、agent-workspace 46→9、agent-space-rumi 71→12（四 repo 的 branch 三層：missing 0；agent-workspace master 的 upstream 與 clone/NAS 不同 tip，非本次分支，留給 git-fix 處理）。

已吸收（100%）直接刪除：framework 40、knowledge 4、workspace 34、space-rumi 54。

衝突／未吸收分支先存 bundle（NAS，`git bundle verify` + 還原驗證）再刪，路徑 `/home/jenkins/git-bundles/<repo>/<branch 的 / 換成 __>-<sha12>.bundle`：framework 19 條、workspace 12 條、space-rumi 16 條（目錄內全部檔案即清單）。

保留（進行中或 2026-11-02 起的未合併分支）：
- agent-framework：`backup/pre-rebase-20261102-140525`（recent unmerged 87% 2026-11-02）
- agent-framework：`backup/pre-sync-20261102-110252`（recent unmerged 2% 2026-11-02）
- agent-framework：`backup/pre-sync-20261102-140700`（recent unmerged 87% 2026-11-02）
- agent-framework：`backup/pre-sync-20261103-015241`（recent unmerged 99% 2026-11-03）
- agent-framework：`backup/pre-sync-20261103-063331`（recent unmerged 99% 2026-11-03）
- agent-framework：`pr-range-evidence`（worktree）
- agent-framework：`rc2-pub2`（worktree）
- agent-framework：`wip/local-queue-max-minutes-20261102`（recent unmerged 81% 2026-11-02）
- agent-workspace：`backup/local-merge-d2c3028a`（recent unmerged 98% 2026-11-02）
- agent-workspace：`backup/pre-merge-20261102`（recent unmerged 98% 2026-11-02）
- agent-workspace：`backup/pre-rebase-20261102-194128`（recent unmerged 92% 2026-11-03）
- agent-workspace：`backup/pre-sync-20261102-184237`（recent unmerged 99% 2026-11-03）
- agent-workspace：`backup/pre-sync-20261102-194152`（recent unmerged 92% 2026-11-03）
- agent-workspace：`backup/pre-sync-20261102-194715`（recent unmerged 97% 2026-11-03）
- agent-workspace：`backup/pre-sync-20261102-close`（recent unmerged 91% 2026-11-02）
- agent-workspace：`backup/pre-sync-20261103-013500`（recent unmerged 78% 2026-11-03）
- agent-space-rumi：`backup/pre-align-20261103`（recent unmerged 97% 2026-11-03）
- agent-space-rumi：`backup/pre-rebase-20261102-031132`（recent unmerged 50% 2026-11-02）
- agent-space-rumi：`backup/pre-rebase-20261103-014728`（recent unmerged 96% 2026-11-03）
- agent-space-rumi：`backup/pre-rebase-20261103-020225`（recent unmerged 28% 2026-11-03）
- agent-space-rumi：`backup/pre-rebase-20261103-020252`（recent unmerged 28% 2026-11-03）
- agent-space-rumi：`backup/pre-rebase-20261103-062738`（recent unmerged 94% 2026-11-03）
- agent-space-rumi：`backup/pre-sync-20261102-close`（recent unmerged 2% 2026-11-02）
- agent-space-rumi：`backup/pre-sync-20261103-014801`（recent unmerged 96% 2026-11-03）
- agent-space-rumi：`backup/pre-sync-20261103-062918`（recent unmerged 94% 2026-11-03）
- agent-space-rumi：`backup/pre-sync-20261103-094914`（recent unmerged 0% 2026-11-03）
- agent-space-rumi：`pub-reclaim`（recent unmerged 97% 2026-11-03）
