# 2026-11-18 /close-check-rumi 收掉 agent-workspace 11 個未完全吸收的舊分支（已存 bundle），內容是否仍需要待確認

- 建立：2026-11-18（/close-check-rumi 步驟 3，10401-DT-010）

## 現象

- 步驟 3 用 `git-sync-branches -PruneStale` 收尾 agent-workspace 的舊分支，`branch-absorb.py` 先量吸收率。
- 13 個分支吸收率 100%：已用 `git-delete-branches` 刪除，結果 ok、deleted 13、failed 0。
- 11 個分支吸收率不到 100%：用 `git-delete-branches -Bundle` 先存成 bundle 再刪除，結果 ok、deleted 11、failed 0。
- bundle 存在 NAS `/home/jenkins/git-bundles/agent-workspace/`。檔名是分支名把 `/` 換成 `__`，再加 `-<sha12>.bundle`：

| 分支 | 吸收率 | sha12 |
|---|---|---|
| backup/pre-sync-20261028-062745 | 99% | 7bb4e58da698 |
| backup/pre-sync-20261028-075640 | 75% | 636131a8be8b |
| backup/pre-sync-20261028-100453 | 99% | b6cf8115f28b |
| backup/pre-sync-20261029-231500 | 98% | e38909f95349 |
| backup/pre-sync-20261029-apr | 94% | 41f465a088e6 |
| backup/pre-sync-20261102-110252 | 72% | 7a2ee34fa4d0 |
| backup/pre-sync-20261102-194152 | 90% | d12ee29fce34 |
| backup/pre-sync-20261102-close | 98% | 9c0099683f9b |
| backup/pre-sync-20261103-013500 | 37% | 168a92edae76 |
| backup/pre-sync-20261111-103750-clone | 99% | e998c4b930f5 |
| trash/20261102-ts-review-pub | 99% | b2e56ded02f0 |

- 本機證據 log：`C:\ClaudeCode\tmp\bundle-close-20261118\`（absorb-aw.log、del-aw.log、bundle-aw.log）。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-workspace
still-true-if: contains backup__pre-sync-20261103-013500-168a92edae76.bundle
```

## 為什麼 agent 不能直接處理

- 未吸收的部分是否仍有價值，要逐一比對內容。吸收率低的分支尤其需要：`backup/pre-sync-20261103-013500` 37%、`backup/pre-sync-20261102-110252` 72%、`backup/pre-sync-20261028-075640` 75%。
- 這些分支的作者 session 都已不在，收尾 session 無法判斷差異是被刻意捨棄，還是漏掉沒合進 master。
- bundle 可以還原，所以刪除分支不會遺失內容，但是否要把內容撿回 master 需要人工判斷。

## 建議下一步

1. 從吸收率最低的分支開始處理：
   - 在 NAS 用 `git bundle list-heads <bundle>` 與 `git fetch <bundle> <ref>:tmp/<name>` 取回分支。
   - 用 `branch-absorb.py` 的明細或 `git diff master...tmp/<name>` 看未吸收的檔案。
2. 仍需要的內容：取出放回對應路徑，依該 repo 規則提交發布。
3. 不需要的：bundle 可保留作歷史，或用 `archive-move` 搬到 NAS 分享。全部確認完後，把本 item 封存成已解決，並在 STATE 列註明逐分支的判定。
