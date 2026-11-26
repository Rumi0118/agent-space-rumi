# 2026-11-27 git-fix 收掉的分支：bundle 路徑清單，供原作者取回未併入的內容

## 現象

2026-11-27 /close-check-rumi 步驟 3（10202-DT-005）把四個 repo 都收到只剩 master，三層 HEAD 相同：
- agent-framework：85c3a10
- agent-knowledge：471700b
- agent-workspace：e4e909b
- agent-space-rumi：8c18484

`git-sync-branches` 回報 `branch_count=1 missing=0 mismatch=0`（agent-workspace 本機沒有 clone，以 NAS `branch-heads` 確認）。

下列分支有未併入 master 的內容，用 `git-delete-branches -Bundle`（或 backend `bundle-branch` + `retire-branch`）存成 bundle 後才刪除，bundle 都放在 NAS `/home/jenkins/git-bundles/<repo>/`：

- agent-framework
  - `backup__pre-sync-20261126-162701-b218009ab9bf.bundle`（本機 `__pycache__` 快照）
- agent-knowledge
  - `backup__pre-sync-20261123-065320-clone-cb2214ae35c7.bundle`
  - `backup__sync-local-clone-20261125113514-5204c8c21414.bundle`
  - `backup__sync-local-clone-20261125114221-05d4581e3c1a.bundle`
  - `pyr-tmp-597aea345017.bundle`
- agent-workspace
  - `backup__pre-sync-20261125-081942-clone-0edb00648de5.bundle`
  - `backup__pre-sync-20261125-125332-ca31a0ae02ad.bundle`
  - `backup__pre-sync-20261126-031419-92663bbc694e.bundle`
  - `backup__pre-sync-20261126-065108-clone-bce91741f6ba.bundle`
  - `backup__pre-sync-20261126-145004-c14f0d0aee8d.bundle`
  - `backup__pre-sync-20261126-162550-204316cf71db.bundle`
- agent-space-rumi
  - `backup__pre-sync-20261118-180806-clone-acadeaca7353.bundle`
  - `backup__pre-sync-20261119-023042-clone-d1f4faa3ebd5.bundle`
  - `backup__pre-sync-20261119-051111-clone-caedd541a13c.bundle`
  - `backup__pre-sync-20261124-075348-clone-b1a8decede49.bundle`

以下分支直接刪除、沒有存 bundle，因為檔案內容和 master 相同：
- agent-knowledge：`backup/pre-sync-20261126-162954-clone`、`backup/pre-sync-20261126-163015-clone`、`backup/sync-local-clone-20261125145335`、`backup/sync-local-clone-20261125160409`
- agent-workspace：`pre-merge-tmp`

其他副本：
- agent-knowledge 他人 WIP（`claude-allow-click`、`public/`）的本機 tar 副本在 `C:\ClaudeCode\tmp\.trash\20261126\agent-knowledge-20261126-163015`。
- agent-space-rumi 四個分支另有一份 zip：`\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\space-rumi-branch-bundles-20261127.zip`（SHA256 3CFF3C6E…B104DADD4）。

```reverify
manual: 判斷依據是各 bundle 內容是否已被原作者取回併入 master，需逐一 fetch bundle 比對作者 session 的狀態，無法機械判定
```

## 為什麼 agent 不能直接處理

這些分支的 commit 和 master 後來的修改衝突，或者屬於其他 session、歸屬不明。依 git-fix Part A 步驟 9，這類內容不手動併入，以免蓋掉較新的內容；只能存成 bundle 結案，由原作者判斷要不要取回。

## 建議下一步

1. 原作者 session 需要取回時，先抓下 bundle：`git fetch <bundle 路徑> <分支名>:restore/<分支名>`。
2. 對 master 執行 `git merge-tree --write-tree master restore/<分支名>` 確認是否衝突，再 cherry-pick 需要的 commit 到 master。
3. 全部確認不需要的 bundle，可從 NAS `git-bundles/` 移到 archive。
4. `__pycache__` 快照的 bundle（agent-framework 162701、agent-workspace 162550 的 pycache 部分）沒有保留價值，可以直接移除。

相關：[[close-check-rumi-item-20261127-101500-b1a1-backup-branches-from-1126-run-and-old-unabsorbed]]
