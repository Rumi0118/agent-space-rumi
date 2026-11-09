# 2026-11-09 git-fix：agent-framework 6 條衝突分支以 bundle 關閉，3 條進行中分支保留

## 現象

2026-11-09 /close-check-rumi 步驟 3 用 `/git-fix` Part A step 9 處理 agent-framework 的分支（`branch-absorb.py` 吸收率在括號內），每條都用 `git merge-tree --write-tree master <b>` 測過，全部和較新的 master 衝突，所以用 `git-delete-branches -Bundle` 關閉。bundle 已驗證可還原，三層的分支都已刪除：

| 分支 | 吸收率 | 衝突數 | tip | bundle |
|---|---|---|---|---|
| backup/pre-sync-20261102-110252 | 2% | 2 | af4b1bea2a32 | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261102-110252-af4b1bea2a32.bundle` |
| backup/pre-sync-20261102-140700 | 93% | 11 | 4f455e16cd95 | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261102-140700-4f455e16cd95.bundle` |
| backup/pre-sync-20261103-015241 | 93% | 7 | f20bcab2400c | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261103-015241-f20bcab2400c.bundle` |
| backup/pre-sync-20261103-063331 | 94% | 7 | 06c0e37c9341 | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261103-063331-06c0e37c9341.bundle` |
| backup/pre-sync-20261105-164024 | 94% | 7 | 5187b873d3d3 | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261105-164024-5187b873d3d3.bundle` |
| pr-range-evidence | 93% | 9 | f501dff8ab92 | `/home/jenkins/git-bundles/agent-framework/pr-range-evidence-f501dff8ab92.bundle` |

`110252` 的兩個 commit 分別是 `af4b1bea`（WIP delegate.sh）和 `26e42f21`（local-queue v0.8.4）。另外用 `git fetch --prune` 清掉了失效的追蹤 ref `origin/backup/pre-sync-20261105-084126-clone`（NAS 與上游都已經沒有這條分支），清掉後 `git-sync-branches` 回報 missing 0。

下列分支屬於進行中的工作，三層都已同步（`missing_count=0`、`mismatch_count=0`），保留未關閉：

- agent-framework `backup/pre-sync-20261109-111500`（26%，今天 11:00 建立，含 `16cec1d`／`89cdd80` project-run 的修改，很可能是並行 session 的工作）
- agent-framework `wip/local-queue-max-minutes-20261102`（87%，`600b49e2` WIP local-queue `--max-minutes`，和 master 有 18 處衝突）
- agent-space-rumi `backup/pre-sync-20261109-112000`（10401-DT-010 在 11:08 建立的快照，內容已被 master `4429c6e` 吸收）

另外，這次發布用的 `synology-git-backend sync-upload-ahead -Force` 被 permission-lifecycle hook 擋下；改成不加 `-Force` 後發布成功（agent-space-rumi `919f1c4`）。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework branch -a --list *wip/local-queue-max-minutes-20261102*
still-true-if: nonempty
check: git -C C:/Users/Synology/.claude/agent-framework branch -a --list *backup/pre-sync-20261109-111500*
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

bundle 裡的 commit 和 master 後來的修改是同一批行，手動合併可能把較新的內容蓋回舊版，需要有人判斷哪些舊內容還有價值。保留的三條分支不是本 session 的工作，可能還有別的 session 在寫，直接關閉可能丟失對方的進度。

## 建議下一步

1. 如果需要 bundle 裡的內容，在 scratch repo 跑 `git fetch <bundle> <branch>:<branch>`，再用 `git diff master...<branch>` 挑出要的部分，走 /asset-set + /execute-division 併入；確認不需要後，把 bundle 移到 NAS 的封存區。`110252` 的 `26e42f21` local-queue v0.8.4 要先對照目前 local-queue 的版本。
2. `backup/pre-sync-20261109-111500`：等建立它的 session 結束後，用 `branch-absorb.py` 再量一次。如果 100% 吸收，就用 `git-delete-branches` 刪除；不是的話，把 `16cec1d`／`89cdd80` cherry-pick 到 master，或走 bundle。
3. `wip/local-queue-max-minutes-20261102` 已閒置一週。確認 `--max-minutes` 功能還要不要做：要做就 rebase 到 master 繼續；不做就 `git-delete-branches -Bundle`。
4. `backup/pre-sync-20261109-112000` 已吸收；10401-DT-010 的 close-check-rumi 跑完後，下一輪 git-fix 會判定 100%，可以直接刪除。

相關：[[close-check-rumi-item-20261105-190000-f4b1-framework-four-unmerged-branches-closed-as-bundles]]、[[close-check-rumi-item-20261106-011500-c4d2-gitfix-unabsorbed-wip-branches]]
