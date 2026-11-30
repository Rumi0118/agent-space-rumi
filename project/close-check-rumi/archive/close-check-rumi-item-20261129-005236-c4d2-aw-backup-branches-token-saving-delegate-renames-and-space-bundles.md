# agent-workspace 三條 backup 分支（token-saving delegate 歸檔搬移）與 space 兩個 bundle 待後續處理

## 現象

2026-11-29 /close-check-rumi 步驟 3（`/git-fix` Part A）：

- NAS `/home/jenkins/agent-workspace` 主樹原有 30 個 dirty 檔，內容是 `asset-maintain/token-saving/delegate/*` → `.../archive/delegate/*` 的暫存區改名與刪除（token-saving 本地佇列 worker 持續寫入）。依 git-fix 步驟 2 以 `snapshot-backup -Align` 備份後對齊，產生：
  - `backup/pre-sync-20261128-163418`（a8e5ded，72 檔）
  - `backup/pre-sync-20261128-163606`（8e3c805，24 檔；對齊後又髒，二次備份）
  - 另有先前已存在的 `backup/pre-sync-20261128-113748`（0f46406）。
  - tar 副本：`/tmp/git-fix-20261128/agent-workspace-20261128-163418.tar`、`...-163606.tar`。
  - 三條分支 NAS 與上游 sha 一致；agent-workspace 沒有本機 clone，故無第三層，也無法在本機跑 `branch-absorb.py` 或 `-Bundle`。主樹 HEAD 44c1f2e 與上游相同、乾淨。
- agent-space-rumi 的 `backup/pre-sync-20261128-111728-clone`、`backup/pre-sync-20261128-191751` 與 master 衝突（STATE.md 等），已以 `git-delete-branches -Bundle` 封存後三層刪除：
  - `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261128-111728-clone-18c080e2538b.bundle`
  - `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261128-191751-076da6a83acf.bundle`
  - branch-absorb 吸收率各 14%（39/272 行），其中內容為 sgb other-deployment-copies item 的 Contract 與 NAS-unreachable 紀錄，後者已被 revert。

```reverify
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261128-163418
still-true-if: nonempty
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261128-163606
still-true-if: nonempty
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261128-113748
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 備份內容是 token-saving worker 進行中的 delegate 搬移，該 session 持續寫入，agent 無法判定「完整、已結束」，也不能自行把它發布到 master。
- agent-workspace 沒有本機 clone，`branch-absorb.py` 與 `git-delete-branches -Bundle` 都需要 clone，現有工具缺口；不得用原生 ssh 繞過。
- 判斷改名是否應保留（delegate/ 清空 vs 留在 archive/delegate/）屬 token-saving 專案的取捨。

## 建議下一步

1. token-saving 的佇列 worker 閒置後，在可建 clone 的環境對 agent-workspace 跑 `branch-absorb.py`；100% 吸收者用 `git-delete-branches`，其餘用 `merge-tree --write-tree master <branch>` 判斷：乾淨且為完整的 delegate→archive/delegate 搬移 → 發布後刪除，衝突 → `-Bundle`。
2. 評估是否為 `synology-agent-script` 的 `git-sync-branches`／`git-delete-branches` 補「無本機 clone 時以暫存 clone 運作」的能力，若要補，開在 synology-agent-script-maintain。
3. space 兩個 bundle 保留於 NAS，需要時以 `git fetch <bundle>` 取回；不需另外處理。
