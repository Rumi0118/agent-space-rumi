# 分支收斂：缺三層刪分支與 bundle 備份 action

- 建立：2026-11-03；完成：2026-11-03
- 類型：缺 action（原本只能 `archive/<b>` 改名，分支數持續增加；agent 被 hook 擋強制刪分支指令，沒有三層刪除路徑）
- 使用者要求：「現在有很多分支，依照 simply-check 的方向，也是要讓他收斂」

## 內容

- backend v2.31.0：`bundle-branch`（`name@sha`，寫 `/home/jenkins/git-bundles/<repo>/` 並用 `git bundle verify` + 還原到暫存 bare repo 比對 sha）、`retire-branch`（NAS + upstream 不強制刪除，tip 必須等於 sha，拒絕 checked-out 與 master/main）。測試 `tests/bundle-retire.tests.ps1` live GREEN。
- wrapper v1.7.0：`git-delete-branches -Branches a,b [-Bundle]`，三層刪除；`git-sync-upload-ahead` 不再開 `backup/pre-sync-*`／`backup/pre-rebase-*`（它本來就拒絕未發布的他人內容，被對齊掉的都已發布）。測試 `tests/git-archive-snapshot.tests.ps1 -Only D` 與 `tests/git-sync-upload-ahead.tests.ps1` GREEN。
- `git-archive-branches`、`archive-branch` 保留但 git-fix 不再使用。
