# 三個分支以 bundle 封存（未併入 master）：wip/token-saving-cherry-20261207 與兩個 agent-space-rumi 備份分支

來源：/close-check-rumi 收尾（機器 10401-DT-010，2026-12-08）。歸屬：三層同步與 `backup/pre-sync-*`／bundle 待比對屬本專案（command 步驟 6 歸屬規則）；內容次要歸屬見 [[token-saving]] 與 [[permission-lifecycle]]。取代已封存的 `close-check-rumi-item-20261207-111000-3e5a`（其兩個分支已改成 bundle）。

## 現象

步驟 3 為讓四個 repo 只剩 master，用 `git-delete-branches -Bundle` 三層刪除下列三個分支；內容**沒有**併入 master，只存在 NAS 的 bundle：

- agent-workspace `wip/token-saving-cherry-20261207`（tip 4637a790，commit 9f9e05a2、18bdb3f0、4637a790，5 檔 132 行新增；branch-absorb 98%，58/59 行已在 master）。`merge-tree` 衝突：`asset-maintain/agent-workspace-maintain/STATE.md`、`asset-maintain/token-saving/STATE.md`，另有 9e4c item 的 add/add。bundle：`/home/jenkins/git-bundles/agent-workspace/wip__token-saving-cherry-20261207-4637a7903418.bundle`。
- agent-space-rumi `backup/pre-sync-20261207-024849-clone`（tip 79d79ba2，他人 dirty WIP 10 檔：permission-lifecycle merged-source 拆 6 個 item 等）。bundle：`/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261207-024849-clone-79d79ba24aa8.bundle`。
- agent-space-rumi `backup/pre-sync-20261207-104943-clone-commits`（tip 490d04c0，13 個本地獨有 commit，含 stray-jsonl 其他機器待辦的 Contract 與 gate round 1）。bundle：`/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261207-104943-clone-commits-490d04c002f5.bundle`。
- 後兩者與 master 吸收率 52%，gone-files=9。

另：agent-workspace 的 `backup/pre-sync-20261207-032352-clone`、`…-034627-clone`、`…-20261208-014124-clone` 三個備份分支 branch-absorb 100% 已吸收，已直接刪除（無 bundle）。

```reverify
manual: bundle files live on the NAS (/home/jenkins/git-bundles/); no local read-only check of whether the owning sessions have merged the content
```

## 為什麼 agent 不能直接處理

三者都是其他 session 尚未完成的內容（token-saving cherry-pick 與兩個 Contract／gate 流程）。前者與 master 的 STATE.md 有內容衝突，需要作者判斷保留哪一邊；後兩者併入會替原 session 做它還沒完成的決定。agent 無法確認原 session 是否已放棄。

## 建議下一步

原作者 session（或使用者指定者）需要時，從 bundle `git fetch <bundle> <branch>` 還原分支，比對後挑要的 commit 併入 master 並發布；確認不需要時，把三個 bundle 依 `archive-move` 規則封存，再封存本 item。
