# agent-framework 仍留 17 條三層已同步但未收斂的分支；rumi 一條備份分支改以 bundle 封存；NAS 上游曾領先一個 commit

## 現象

2026-11-09 /close-check-rumi 步驟 3（git-fix Part A）結束時，四個 repo 的 clone、NAS、上游 HEAD 一致且皆乾淨：agent-framework f84483c、agent-knowledge d9141c8、agent-workspace 372173bb、agent-space-rumi 285037c。`git-sync-branches -PruneStale` 四個 repo 均 `missing_count=0`、`mismatch_count=0`。

未收斂的分支（三層都在，內容未全部進 master，歸屬需判斷，未關閉）：

- agent-framework 備份分支 6 條：`backup/pre-sync-20261102-110252`、`-20261102-140700`、`-20261103-015241`、`-20261103-063331`、`-20261105-164024`、`-20261109-111500`。
- agent-framework `keep/dangling-*` 9 條：172189d、2b94075、53d6d89、5b7b834、7d914ae、82b862f、a6c865c、ce8a096、dfca7d1（對應舊 item `...e5f6-framework-backup-pre-sync-20261030...` 與 `...5a3e...` 所列 commit）。
- agent-framework `pr-range-evidence`（f501dff）、`wip/local-queue-max-minutes-20261102`（600b49e）：進行中或證據用途，未量測、未動。
- 吸收率以 `python skills/git-fix/script/branch-absorb.py C:/Users/User/.claude/agent-framework` 為準（2%–94%，皆 <100%）。

已處理：agent-space-rumi 的 `backup/pre-sync-20261109-112000`（9d815604，吸收率 80%，內容為記憶快照加 PLAN 補註，與 master 後續編輯衝突）以 `git-delete-branches -Bundle` 關閉，bundle：`/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261109-112000-9d815604be0b.bundle`。另有兩條完全吸收的 rumi `-clone` 備份分支已刪除。

另兩項觀察：(1) 收尾時 NAS 的 agent-framework 落後上游一個 commit（f84483c，別處直接推到上游），以 `merge-ff -BranchName origin/master` 加 `git-sync-ff` 對齊；(2) NAS 遠端互斥鎖在另一個 publish 程序存活時回 `LOCK_TIMEOUT`，等該程序結束後重試即成功。
另外 `auto-project-run-command` 部署項 verify 為 MISMATCH，已用 `deploy-item.ps1 -Op create` 重新複製，復查 OK。

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261109-111500
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這些分支的 commit 是其他 session 的本機產出，是否仍需要、該 rebase 到哪條線，要由原作者或使用者依價值判斷；與 master 後續編輯衝突的行，機械式合併可能蓋掉較新的工作。git-fix 規則只允許對確定完全吸收者刪除，其餘需 bundle 封存或人工併入，收尾時沒有人可裁示且用量有限。

## 建議下一步

1. 對 6 條 `backup/pre-sync-*` 與 9 條 `keep/dangling-*` 逐條跑 `git merge-tree --write-tree master <branch>`；能乾淨套用且工作已完成者，用 wrapper `git-sync-upload-ahead` 併入 master 後以 `git-delete-branches` 刪除。
2. 與 master 衝突者用 `git-delete-branches -Bundle` 封存，並把 bundle 路徑、commit 與缺漏行數記在新 item。
3. `pr-range-evidence`、`wip/local-queue-max-minutes-20261102` 確認所屬 session 已結束後再處理。
4. 舊 item `...5a3e...`、`...e5f6...` 所列備份分支已不存在於本機（reverify 判 RESOLVED），但其內容是否還需要重做仍待裁示，故未封存，併入第 1、2 步一起判。
