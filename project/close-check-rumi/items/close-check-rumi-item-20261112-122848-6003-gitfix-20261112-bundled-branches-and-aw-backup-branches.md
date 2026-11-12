# git-fix 2026-11-12：framework 5 支與 space-rumi 15 支未完全吸收分支已改存 bundle；agent-workspace 無本機 clone、NAS 既有 backup 分支未處理

## 現象

2026-11-12 /close-check-rumi 步驟 3 依 git-fix Part A 步驟 9 處理分支。下列分支內容未被 master 完全吸收（吸收率如括號），依規則先存 `git-delete-branches -Bundle`（NAS 端 `/home/jenkins/git-bundles/<repo>/`，已驗證可還原）再三層刪除；輸出證據在 `C:\ClaudeCode\tmp\bundle-close-20261112\fw.txt`、`sr.txt`（兩者 ok=true，framework deleted 5／failed 0，space-rumi deleted 15／failed 0）。

agent-framework（`/home/jenkins/git-bundles/agent-framework/`）：
- `_sync-asset-archive-9dd15a5`（67%）→ `_sync-asset-archive-9dd15a5-9dd15a5b2d85.bundle`
- `backup/pre-sync-20261008-163146`（22%）→ `backup__pre-sync-20261008-163146-5e94bb432c0a.bundle`
- `pr-range-evidence`（93%）→ `pr-range-evidence-f501dff8ab92.bundle`
- `backup/pre-sync-20261030-111741`（97%）→ `backup__pre-sync-20261030-111741-7b30e8c26fce.bundle`
- `backup/pre-sync-20261102-110252`（2%）→ `backup__pre-sync-20261102-110252-af4b1bea2a32.bundle`

agent-space-rumi（`/home/jenkins/git-bundles/agent-space-rumi/`，檔名＝分支名 `/`→`__` ＋ `-<sha12>.bundle`）：
`backup/pre-item51-option3-reset-20261004-121135`(89%)、`backup-sgb-read-ref-run-20261021`(86%)、`backup/pre-sync-20261021-175919`(76%)、`backup/pre-sync-20261022-close-check`(86%)、`cnt-header`(89%)、`sgb-fetch-ref-identity`(92%)、`sgb-publish-clean-clone`(93%)、`backup/pre-sync-20261023-1`(88%)、`backup/pre-sync-20261027-1730`(97%)、`backup/pre-sync-20261028-134900`(99%)、`backup/pre-rebase-20261029-1400`(99%)、`backup/pre-rebase-20261102-031132`(50%)、`backup/pre-align-20261103`(97%)、`backup/pre-sync-20261103-094914`(0%)、`pub-reclaim`(97%)。各 bundle 完整路徑在 `sr.txt` 的 `bundle` 欄位。

另：
- agent-workspace 沒有本機 clone，`git-sync-branches` 需要 clone，本輪未處理它 NAS 上既有的 `backup-pre-sync-20261015`、`backup/local-merge-d2c3028a`、`backup/pre-rebase-20261101-143300` 等分支。
- 既有 item `close-check-rumi-item-20261105-203000-9a7c-...` 指的 `backup/pre-sync-20261105-084126-clone` 現已不在 clone（reverify 回 RESOLVED），但該 item 同時問「4 個差異檔是否併入上游」與 tarball 雜湊，需價值裁示，故保留未封存。

```reverify
manual: bundle 檔存在於 NAS /home/jenkins/git-bundles/agent-framework 與 agent-space-rumi 即仍成立；需用 synology-agent-script 或 backend 列出該目錄確認；agent-workspace 部分另需 clone 後跑 git-sync-branches 看 branch_count
```

## 為什麼 agent 不能直接處理

這些分支的未吸收行是否仍有價值（是否要還原 bundle 並手工併入較新的 master）需要人對照當前設計判斷；自動併入可能還原較新的改動，故依規則只存 bundle。agent-workspace 沒有 clone，git-fix 的分支同步動作做不了，而建 clone 屬環境變更，收尾中不擅自進行。

## 建議下一步

1. 吸收率低者（framework 的 22%／2%／67%、space-rumi 的 0%／50%／76%）依序抽查：`git clone <bundle>` 到暫存目錄，`branch-absorb.py` 看缺哪些行，有價值的走 /asset-set + /execute-division 併入，無價值者可刪 bundle。
2. 在本機 clone agent-workspace 後，對它跑 git-fix Part A 步驟 9，把 NAS 上既有 backup 分支依吸收率清掉或存 bundle。
3. 9a7c 那筆由使用者裁示後封存。
