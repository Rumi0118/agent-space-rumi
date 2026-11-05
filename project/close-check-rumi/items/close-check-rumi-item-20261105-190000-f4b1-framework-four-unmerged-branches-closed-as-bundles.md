# agent-framework 四個未完全併入 master 的分支已封成 bundle，內容仍待人工判斷是否要撿回

## 現象

2026-11-05 的 /close-check-rumi 步驟 3（git-fix Part A 步驟 9）收斂 agent-framework 分支。以 `branch-absorb.py` 量測，下列四個分支都低於 100% 併入 master，且與較新的 master 改動有衝突，不能直接合併。依規則以 `git-delete-branches -Bundle` 關閉：先存成 NAS 上的 bundle、取回驗證可還原，三層才刪除分支。

| 分支 | 併入率 | NAS bundle |
|---|---|---|
| `_sync-asset-archive-9dd15a5` | 67% | `/home/jenkins/git-bundles/agent-framework/_sync-asset-archive-9dd15a5-9dd15a5b2d85.bundle` |
| `backup/pre-align-20261105` | 93% | `/home/jenkins/git-bundles/agent-framework/backup__pre-align-20261105-c0e27943986f.bundle` |
| `backup/pre-sync-20261105-164024` | 94% | `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261105-164024-5187b873d3d3.bundle` |
| `wip/local-queue-max-minutes-20261102` | 87% | `/home/jenkins/git-bundles/agent-framework/wip__local-queue-max-minutes-20261102-600b49e280fb.bundle` |

四個 repo 現在每一層都只剩 master，三層 HEAD 相同。另外 agent-workspace 的 `backup/pre-sync-20261105-100416` 也已刪除（已併入，沒有 bundle）。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-framework
still-true-if: contains wip__local-queue-max-minutes-20261102-600b49e280fb.bundle
```

## 為什麼 agent 不能直接處理

缺的行是否為仍有價值的工作（例如 local-queue 的 max-minutes 設定）、還是已被後來的改動取代，需要原作者的意圖才能判斷。強行合併可能蓋掉 master 上較新的內容，所以只能封存並留下還原路徑。

## 建議下一步

由 local-queue 相關工作的負責人（或使用者）對 `wip/local-queue-max-minutes-20261102` 的 bundle 做 `git fetch <bundle>`，用 `git merge-tree --write-tree master FETCH_HEAD` 看衝突範圍，需要的部分以 cherry-pick 撿回 master。其餘三個是快照備份，確認沒有需要的內容後可把 bundle 一併清掉。

## 相關

舊 item 中以 branch 名稱存在與否做重驗的幾筆（`8551`、`5a3e`、`8d1c`、`e5f6`）被本輪重驗判為 RESOLVED，但那些分支可能已在更早的輪次以 bundle 封存而非併入，故本輪不自行封存，保留給使用者判斷。
