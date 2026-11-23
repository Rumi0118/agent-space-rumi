# agent-framework 7 條舊分支已 bundle 結案；branch-absorb「0/0＝100%」為空洞結果、另一台機器可能把已刪分支推回

## 現象

2026-11-23 /close-check-rumi 步驟 3（Part A step 9）：

1. agent-framework 的 `_sync-asset-archive-9dd15a5`、`backup/pre-sync-20261102-110252`、`-20261102-140700`、`-20261103-015241`、`-20261103-063331`、`-20261105-164024`、`-20261109-111500` 吸收率 2%～87%（未達 100%），已用 `git-delete-branches -Bundle` 存成 `/home/jenkins/git-bundles/agent-framework/` 下的 bundle 後三層刪除，路徑與 sha：
   - `_sync-asset-archive-9dd15a5-9dd15a5b2d85.bundle`
   - `backup__pre-sync-20261102-110252-af4b1bea2a32.bundle`
   - `backup__pre-sync-20261102-140700-4f455e16cd95.bundle`
   - `backup__pre-sync-20261103-015241-f20bcab2400c.bundle`
   - `backup__pre-sync-20261103-063331-06c0e37c9341.bundle`
   - `backup__pre-sync-20261105-164024-5187b873d3d3.bundle`
   - `backup__pre-sync-20261109-111500-89cdd805bfe4.bundle`
   另有 `keep/dangling-*`（9 條）與 `wip/local-queue-max-minutes-20261102` 在 git-sync-branches 中顯示 `NOT_SYNCED` 且三層 sha 皆空（只剩名稱、無實體），`wip/...` 吸收 100%（0/0）並已刪除。
2. `branch-absorb.py` 對只含 `backup:` 快照 commit 的分支回報「100% lines=0/0」，這是空洞結果、不代表已吸收。我曾據此刪除 `agent-workspace` 的 `backup/pre-sync-20261123-064350`（內容是他人 synocam 檔案），發現後用 sha `e8e76f48` 從本機物件庫重建並三層同步回 SYNCED（對應既有待辦 `close-check-rumi-item-2026112*-...agent-workspace-backup-064350`）。
3. 同一輪另有 NAS 上其他機器（git queue 顯示 `10202-DT-007`）同時在跑 git 操作；我曾刪除後的分支在下一次 `git-sync-branches` 又出現三層 SYNCED，推測是另一台機器的 clone 仍持有並重新推送，尚未證實。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-framework branch --list keep/dangling-* wip/*
still-true-if: empty
```

## 為什麼 agent 不能直接處理

bundle 內 87% 等未吸收部分是否有價值需原作者確認；`branch-absorb.py` 的 0/0 判斷缺陷屬 git-fix 腳本維護，需改腳本（agent 在收尾無人裁示下不改共用 skill 腳本）；另一台機器的 clone 是否持有舊分支，本機無法查證。

## 建議下一步

1. git-fix 維護者修 `skill/git-fix/script/branch-absorb.py`：total=0（只有 backup:/sync: 快照 commit）時輸出 `N/A（快照，需人工）`，不得印 100%，並讓 `git-delete-branches` 對 0/0 分支一律拒絕。
2. 在 `10202-DT-007` 等其他機器上執行 `/close-check-rumi`（或 `git-sync-branches -PruneStale`）確認舊分支已被清掉；若仍重現再追查是誰推回。
3. 作者確認 bundle 內容無價值後再清 bundle。
